#!/usr/bin/env python3
"""Collect subscription quota rails into one normalized snapshot.

This is the single source of truth: quota.py (text), --watch (TUI) and
serve.py (web) all render *this* dict and never call a vendor endpoint
themselves. See SKILL.md for endpoint contracts and
~/repos/gh/agent-config/.agent-reports/quota-checks-20260820.md.

Normalized shape:

    {"ts": ISO8601, "rails": [
        {"rail": "claude", "status": "ok"|"unavailable", "reason": str|None,
         "plan": str|None, "gauges": [gauge, ...]}]}

    gauge = {"key", "label", "used_pct", "used", "limit", "unit",
             "resets_at" (ISO|None), "period_start" (ISO|None),
             "window_seconds" (int|None), "window", "basis", "active", "note"}

`period_start` + `resets_at` let a renderer say how far into the window
we are, which is the number that actually matters: 48% burned is calm at
day 6 of 7 and alarming at day 1. Where the vendor does not send a start
we derive it as resets_at - window_seconds.

`basis` records what the endpoint actually tells us about the window, so
the display never overstates it:
    rolling  -- vendor returns a relative countdown (codex)
    period   -- vendor returns explicit start/end
    anchor   -- absolute reset instant only; period length inferred (claude)

Never prints a raw token. Credentials are read from local files straight
into request headers and discarded.
"""

import datetime
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import railauth as _q  # shared credential loading and HTTP

KST = datetime.timezone(datetime.timedelta(hours=9))


def _iso(dt):
    return dt.astimezone(datetime.timezone.utc).isoformat()


def _from_s(s):
    return _iso(datetime.datetime.fromtimestamp(s, tz=datetime.timezone.utc))


H, D = 3600, 86400
WINDOW_SECONDS = {"5h": 5 * H, "7d": 7 * D}


def gauge(key, label, used_pct, resets_at=None, used=None, limit=None,
          unit=None, window=None, basis="anchor", active=False, note=None,
          period_start=None, window_seconds=None):
    if window_seconds is None:
        window_seconds = WINDOW_SECONDS.get(window)
    # Derive the start where the vendor only sends the end instant.
    if period_start is None and resets_at and window_seconds:
        period_start = _iso(datetime.datetime.fromisoformat(resets_at)
                            - datetime.timedelta(seconds=window_seconds))
    if window_seconds is None and period_start and resets_at:
        window_seconds = int((datetime.datetime.fromisoformat(resets_at)
                              - datetime.datetime.fromisoformat(period_start)).total_seconds())
    return {
        "key": key, "label": label,
        "used_pct": None if used_pct is None else round(float(used_pct), 1),
        "used": used, "limit": limit, "unit": unit,
        "resets_at": resets_at, "period_start": period_start,
        "window_seconds": window_seconds, "window": window, "basis": basis,
        "active": active, "note": note,
    }


CODEX_PLAN_LABELS = {
    # WHAM's plan_type is an internal identifier, not the product name shown to GLG.
    "prolite": "ChatGPT Pro (prolite)",
    "plus": "ChatGPT Plus",
}


def collect_work_codex_cli():
    auth = _q._load_json(_q.CODEX_AUTH)
    if auth.get("auth_mode") != "chatgpt":
        raise ValueError("Work quota requires a ChatGPT login in CODEX_HOME")
    tokens = auth["tokens"]
    return _collect_wham(tokens["access_token"], tokens["account_id"])


def _collect_wham(access_token, account_id):
    _, body = _q._get(
        "https://chatgpt.com/backend-api/wham/usage",
        headers={"Authorization": f"Bearer {access_token}",
                 "chatgpt-account-id": account_id,
                 "Accept": "application/json",
                 "User-Agent": "codex_cli_rs/0.1",
                 "originator": "codex_cli_rs"},
    )
    d = json.loads(body)
    gauges = []
    for key, label in (("primary_window", "primary"), ("secondary_window", "secondary")):
        w = (d.get("rate_limit") or {}).get(key)
        if not w:
            continue
        secs = w.get("limit_window_seconds") or 0
        window = f"{secs // 86400}d" if secs >= 86400 else f"{secs // 3600}h"
        reset = w.get("reset_at")
        gauges.append(gauge(
            key, f"{window} {label}", w.get("used_percent"),
            resets_at=_from_s(reset) if reset else None,
            window=window, window_seconds=secs or None, basis="rolling",
            active=(key == "primary_window"),
        ))
    plan_type = d.get("plan_type")
    return {"plan": CODEX_PLAN_LABELS.get(plan_type, plan_type), "gauges": gauges}


def collect_claude():
    tok = _q._load_json(_q.CLAUDE_CREDS)["claudeAiOauth"]["accessToken"]
    _, body = _q._get(
        "https://api.anthropic.com/api/oauth/usage",
        headers={"Authorization": f"Bearer {tok}",
                 "anthropic-beta": "oauth-2025-04-20",
                 "User-Agent": "claude-code/2.1.0",
                 "Accept": "application/json"},
    )
    d = json.loads(body)
    gauges = []
    # limits[] is richer than five_hour/seven_day: it carries per-model
    # scoped windows and which one is currently binding (is_active).
    for l in d.get("limits") or []:
        kind = l.get("kind")
        scope = ((l.get("scope") or {}).get("model") or {}).get("display_name")
        if kind == "session":
            label, window = "5h session", "5h"
        elif kind == "weekly_all":
            label, window = "7d all models", "7d"
        elif kind == "weekly_scoped":
            label, window = f"7d {scope or 'scoped'}", "7d"
        else:
            label, window = kind or "?", None
        reset = l.get("resets_at")
        gauges.append(gauge(
            kind, label, l.get("percent"),
            resets_at=_iso(datetime.datetime.fromisoformat(reset)) if reset else None,
            window=window, basis="anchor", active=bool(l.get("is_active")),
            note=None if l.get("severity") == "normal" else l.get("severity"),
        ))
    if not gauges:  # older shape without limits[]
        for k, label, window in (("five_hour", "5h session", "5h"),
                                 ("seven_day", "7d all models", "7d")):
            w = d.get(k)
            if w:
                gauges.append(gauge(k, label, w.get("utilization"),
                                    resets_at=_iso(datetime.datetime.fromisoformat(
                                        w["resets_at"])) if w.get("resets_at") else None,
                                    window=window, basis="anchor"))
    return {"plan": None, "gauges": gauges}


AGY_BASE = "https://daily-cloudcode-pa.googleapis.com/v1internal:"


class AgyTokenExpired(Exception):
    """agy refreshes its own token; we trigger agy only when expired."""


def _agy_expiry(s):
    # agy writes Go RFC3339Nano (9 fractional digits); trim to microseconds.
    return datetime.datetime.fromisoformat(re.sub(r"(\.\d{6})\d+", r"\1", s))


def _agy_is_expired(tok):
    return _agy_expiry(tok["expiry"]) <= datetime.datetime.now(datetime.timezone.utc)


def _refresh_agy_token():
    try:
        subprocess.run(
            ["agy", "models"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=15,
            check=False,
        )
    except (OSError, subprocess.SubprocessError):
        pass


def collect_antigravity():
    tok = _q._load_json(_q.AGY_TOKEN)["token"]
    if _agy_is_expired(tok):
        _refresh_agy_token()
        tok = _q._load_json(_q.AGY_TOKEN)["token"]
        if _agy_is_expired(tok):
            raise AgyTokenExpired("agy token expired — open agy once to refresh it")
    headers = {"Authorization": f"Bearer {tok['access_token']}",
               "Content-Type": "application/json",
               "User-Agent": "antigravity",
               "Accept": "application/json"}

    def post(method, body):
        _, raw = _q._get(AGY_BASE + method, headers=headers,
                         data=json.dumps(body).encode(), method="POST")
        return json.loads(raw)

    tier = post("loadCodeAssist", {"metadata": {"ideType": "ANTIGRAVITY"}})
    plan = (tier.get("paidTier") or tier.get("currentTier") or {}).get("name")
    # Only Gemini is routed through agy (GLG, 2026-11-15); the grouped
    # Claude/GPT weekly/5h limits from retrieveUserQuotaSummary are not shown.
    # Gemini has no grouped summary; its per-model buckets share one fraction,
    # so show the tightest one.
    gauges = []
    gem = [b for b in post("retrieveUserQuota", {}).get("buckets") or []
           if (b.get("modelId") or "").startswith("gemini-")
           and b.get("remainingFraction") is not None]
    if gem:
        b = min(gem, key=lambda b: b["remainingFraction"])
        gauges.append(gauge(
            "gemini", "5h Gemini", (1 - b["remainingFraction"]) * 100,
            resets_at=_iso(datetime.datetime.fromisoformat(b["resetTime"]))
            if b.get("resetTime") else None,
            # Not reported; inferred: resetTime held still across polls and
            # sat exactly 5h after the first use (2026-11-15).
            window="5h", basis="anchor"))
    return {"plan": plan, "gauges": gauges}


# --- per-rail cache -------------------------------------------------------
#
# Two jobs. (1) Do not re-poll a rail that answered moments ago -- claude's
# api/oauth/usage 429s with Retry-After ~165s, so polling it faster than
# MIN_INTERVAL manufactures the very failure we are trying to report.
# (2) When a poll does fail, keep showing the last good numbers marked
# stale instead of blanking the rail: a 4-minute-old 18% is far more useful
# than UNAVAILABLE.

CACHE_DIR = os.path.expanduser("~/.local/share/quota")
CACHE = os.path.join(CACHE_DIR, "rails.json")

MIN_INTERVAL = {"claude": 180,       # seconds; measured Retry-After was 165
                "antigravity": 180,  # undocumented; poll no harder than claude
                "opencode-go": 180,
                "deepseek": 300, "openrouter": 300}
STALE_MAX = 6 * 3600            # older than this and the numbers are noise


def _cache_load():
    try:
        with open(CACHE) as f:
            data = json.load(f)
        return {k: v for k, v in data.items() if isinstance(v, dict)} if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


def _cache_save(cache):
    tmp = CACHE + ".tmp"
    with open(tmp, "w") as f:
        json.dump(cache, f, ensure_ascii=False)
    os.replace(tmp, CACHE)


def _timestamp(value):
    try:
        stamp = datetime.datetime.fromisoformat(value)
        return stamp if stamp.tzinfo is not None else None
    except (ValueError, TypeError):
        return None


def _age(entry, now):
    stamp = _timestamp(entry.get("ts"))
    return (now - stamp).total_seconds() if stamp else None


def _api_json(key_name, url, *, user_agent=None, follow_redirects=True):
    key = _q._api_key(key_name)
    if not key:
        raise ValueError(f"{key_name} is not configured")
    headers = {"Authorization": f"Bearer {key}", "Accept": "application/json"}
    if user_agent:
        headers["User-Agent"] = user_agent
    _, body = _q._get(url, headers=headers, follow_redirects=follow_redirects)
    return json.loads(body)


def collect_opencode_go():
    data = _api_json("OPENCODE_API_KEY", "https://opencode.ai/inference/go/v1/usage",
                     user_agent="agent-config-quota/1.0", follow_redirects=False)["usage"]
    gauges = []
    for key, label, window in (("rolling", "5h shared", "5h"),
                               ("weekly", "7d shared", "7d"),
                               ("monthly", "Monthly shared", "monthly")):
        meter = data[key]
        percent = meter["percent"]
        status = meter["status"]
        reset = _timestamp(meter["resetsAt"])
        if type(percent) is not int or not 0 <= percent <= 100 or reset is None:
            raise ValueError(f"Invalid OpenCode Go {key} usage meter")
        if status not in ("ok", "rate-limited"):
            raise ValueError(f"Unknown OpenCode Go {key} usage status")
        gauges.append(gauge(key, label, percent, resets_at=_iso(reset), window=window,
                            active=status == "rate-limited"))
    return {"plan": None, "gauges": gauges}


def collect_deepseek():
    data = _api_json("DEEPSEEK_API_KEY", "https://api.deepseek.com/user/balance")
    gauges = [gauge(row["currency"], "Remaining balance", None,
                    used=float(row["total_balance"]), unit=row["currency"])
              for row in data["balance_infos"]]
    if not gauges:
        raise ValueError("DeepSeek returned no balance")
    return {"plan": "API wallet", "gauges": gauges}


def collect_openrouter():
    data = _api_json("OPENROUTER_API_KEY", "https://openrouter.ai/api/v1/credits")["data"]
    remaining = round(float(data["total_credits"]) - float(data["total_usage"]), 6)
    return {"plan": "API wallet", "gauges": [gauge("credits", "Remaining account credits", None,
                                                     used=remaining, unit="USD")]}


RAILS = [
    ("claude", collect_claude),
    ("codex-cli", collect_work_codex_cli),
    ("antigravity", collect_antigravity),
    ("opencode-go", collect_opencode_go),
    ("deepseek", collect_deepseek),
    ("openrouter", collect_openrouter),
]


def _retry_after(e, now):
    """Seconds the vendor asked us to wait, if it said."""
    if not isinstance(e, urllib.error.HTTPError) or e.code != 429 or not e.headers:
        return None
    try:
        return max(0, int(e.headers.get("Retry-After") or 0)) or None
    except ValueError:
        from email.utils import parsedate_to_datetime
        try:
            stamp = parsedate_to_datetime(e.headers["Retry-After"])
            return max(0, (stamp - now).total_seconds()) or None
        except (ValueError, TypeError):
            return None


def _reason(e):
    if isinstance(e, urllib.error.HTTPError):
        if e.code == 429:
            # Not "you are out of quota" -- the endpoint itself is rate
            # limited. Anthropic sends Retry-After; say it out loud so the
            # number is never mistaken for a spent budget.
            ra = e.headers.get("Retry-After") if e.headers else None
            return f"HTTP 429 rate-limited by the endpoint" + (f" — retry in {ra}s" if ra else "")
        return f"HTTP {e.code} from vendor endpoint"
    if isinstance(e, FileNotFoundError):
        return f"credential file missing: {e.filename}"
    if isinstance(e, AgyTokenExpired):
        return str(e)
    if isinstance(e, KeyError):
        return f"expected field/credential missing: {e}"
    return f"{type(e).__name__}: {e}"


def snapshot(only=None, force=False, automatic=False):
    # Manual, web and watch share one cache; never overwrite a concurrent update.
    import fcntl
    os.makedirs(CACHE_DIR, exist_ok=True)
    with open(os.path.join(CACHE_DIR, "automatic.lock"), "a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        return _snapshot(only, force and not automatic, automatic=automatic)


def _snapshot(only=None, force=False, automatic=False):
    """Collect every rail. Failures are isolated per rail, never fatal.

    A rail polled within its MIN_INTERVAL is served from cache; a rail that
    fails falls back to its last good numbers marked `stale`. `force=True`
    skips the interval guard (it does not skip the fallback).
    """
    now = datetime.datetime.now(KST)
    cache = _cache_load()
    rails, dirty = [], False
    selected = None
    if automatic:
        attempted = cache.get("_automatic_attempts", {})
        floor = datetime.datetime.min.replace(tzinfo=datetime.timezone.utc)
        last = max((_timestamp(v) or floor for v in attempted.values()), default=floor)
        spacing_ok = (now - last).total_seconds() >= 60
        due = []
        for name, _ in RAILS:
            row = cache.get(name, {})
            previous = max(_timestamp(attempted.get(name)) or floor, _timestamp(row.get("ts")) or floor)
            until = _timestamp(row.get("blocked_until"))
            if (only and name not in only) or (until and until > now):
                continue
            if (now - previous).total_seconds() >= MIN_INTERVAL.get(name, 180):
                due.append((previous, name))
        if spacing_ok and due:
            selected = min(due)[1]
            cache["_automatic_attempts"] = {**attempted, selected: now.isoformat()}
            _cache_save(cache)  # Persist the start before the request; failure stops polling.
    for name, fn in RAILS:
        if only and name not in only:
            continue
        cached = cache.get(name)
        age = _age(cached, now) if cached else None

        # Honor a Retry-After we were already given: retrying inside the
        # window just burns another request against the same bucket.
        blocked = cached.get("blocked_until") if cached else None
        if blocked:
            until = _timestamp(blocked)
            if until and now < until:
                wait = int((until - now).total_seconds())
                reason = f"HTTP 429 rate-limited by the endpoint — retry in {wait}s (not re-polled)"
                if cached.get("gauges") and age is not None and age < STALE_MAX:
                    rails.append({"rail": name, "status": "stale", "reason": reason,
                                  "plan": cached.get("plan"), "gauges": cached["gauges"],
                                  "fetched_at": cached.get("ts"), "age_seconds": int(age)})
                else:
                    rails.append({"rail": name, "status": "unavailable", "reason": reason,
                                  "plan": None, "gauges": [], "fetched_at": None,
                                  "age_seconds": None})
                continue

        if not force and cached and not cached.get("error") and age is not None and age < MIN_INTERVAL.get(name, 0):
            rails.append({"rail": name, "status": "ok", "reason": None,
                          "plan": cached.get("plan"), "gauges": cached["gauges"],
                          "fetched_at": cached["ts"], "age_seconds": int(age)})
            continue
        if automatic and name != selected:
            have_cache = bool(cached and cached.get("gauges") and age is not None and age < STALE_MAX)
            rails.append({"rail": name, "status": "stale" if have_cache else "unavailable",
                          "reason": (cached or {}).get("error") or "Waiting for an automatic polling turn",
                          "plan": cached.get("plan") if have_cache else None,
                          "gauges": cached["gauges"] if have_cache else [],
                          "fetched_at": cached.get("ts") if have_cache else None,
                          "age_seconds": int(age) if have_cache else None})
            continue
        try:
            r = fn()
            fetched = datetime.datetime.now(KST).isoformat()
            cache[name] = {"ts": fetched, "plan": r.get("plan"),
                           "gauges": r["gauges"]}  # success clears blocked_until
            dirty = True
            rails.append({"rail": name, "status": "ok", "reason": None,
                          "plan": r.get("plan"), "gauges": r["gauges"],
                          "fetched_at": fetched, "age_seconds": 0})
        except Exception as e:  # noqa: BLE001 -- one dead vendor must not stop the rest
            reason = _reason(e)
            received = datetime.datetime.now(KST)
            wait = _retry_after(e, received)
            entry = {**(cached or {}), "error": reason}
            if wait:
                entry["blocked_until"] = (received + datetime.timedelta(seconds=wait)).isoformat()
            cache[name] = entry
            dirty = True
            if cached and cached.get("gauges") and age is not None and age < STALE_MAX:
                rails.append({"rail": name, "status": "stale", "reason": reason,
                              "plan": cached.get("plan"), "gauges": cached["gauges"],
                              "fetched_at": cached["ts"], "age_seconds": int(age)})
            else:
                rails.append({"rail": name, "status": "unavailable", "reason": reason,
                              "plan": None, "gauges": [], "fetched_at": None,
                              "age_seconds": None})
    if dirty:
        _cache_save(cache)
    return {"ts": now.isoformat(), "rails": rails}


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if a != "--force"]
    print(json.dumps(snapshot(set(args) or None, force="--force" in sys.argv[1:]),
                     ensure_ascii=False, indent=1))
