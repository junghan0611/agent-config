"""Offline quota regression tests: no real credentials, cache, or network.

Run: python3 -B -m unittest discover -s skills/quota/scripts -p 'test_*.py' -v
"""

import contextlib
import copy
import datetime
import io
import json
import tempfile
import unittest
import urllib.error
import urllib.request
import urllib.response
from pathlib import Path
from unittest.mock import Mock, patch

import collect
import quota
import render
import serve


ACTIVE = ["claude", "codex-cli", "antigravity", "opencode-go", "deepseek", "openrouter"]
RETIRED = ["zai", "grok", "pi-codex"]


class QuotaTransportTests(unittest.TestCase):
    def test_usage_redirect_never_reaches_the_next_origin(self):
        usage_url = "https://opencode.ai/inference/go/v1/usage"
        requests = []

        class RedirectResponse(urllib.request.HTTPSHandler):
            def https_open(self, request):
                requests.append(request.full_url)
                headers = {"location": "https://other.example/usage"}
                response = urllib.response.addinfourl(io.BytesIO(), headers, request.full_url, 302)
                response.msg = "Found"
                return response

        build_opener = urllib.request.build_opener
        def fixture_opener(*handlers):
            return build_opener(urllib.request.ProxyHandler({}), RedirectResponse(), *handlers)

        with patch.object(urllib.request, "build_opener", side_effect=fixture_opener):
            with self.assertRaises(urllib.error.HTTPError) as error:
                collect._q._get(usage_url, headers={"Authorization": "Bearer fixture"}, follow_redirects=False)
        self.assertEqual(error.exception.code, 302)
        self.assertEqual(requests, [usage_url])


class QuotaTests(unittest.TestCase):
    def setUp(self):
        # Fail closed if any test accidentally reaches real auth, cache or HTTP.
        self.load = self.enterContext(patch.object(
            collect._q, "_load_json", side_effect=AssertionError("real auth read")))
        self.api_key = self.enterContext(patch.object(
            collect._q, "_api_key", side_effect=lambda _: self.load("fixture-env")))
        self.http = self.enterContext(patch.object(
            collect._q, "_get", side_effect=AssertionError("real vendor request")))
        self.enterContext(patch("urllib.request.urlopen", side_effect=AssertionError("network")))
        cache_dir = self.enterContext(tempfile.TemporaryDirectory())
        self.enterContext(patch.object(collect, "CACHE_DIR", cache_dir))
        self.cache_load = self.enterContext(patch.object(collect, "_cache_load", return_value={}))
        self.cache_save = self.enterContext(patch.object(collect, "_cache_save"))
        self.now = datetime.datetime.now(collect.KST)
        reset = (self.now + datetime.timedelta(days=2)).isoformat()
        self.gauges = [collect.gauge("weekly", "weekly", 25, resets_at=reset, window="7d")]

    def legacy_cache(self):
        entry = {"ts": self.now.isoformat(), "plan": "fixture", "gauges": self.gauges}
        cache = {name: copy.deepcopy(entry) for name in ACTIVE}
        for name in RETIRED:
            cache[name] = {**copy.deepcopy(entry), "plan": f"retired-marker-{name}"}
        self.cache_load.return_value = cache
        return cache

    def cached_snapshot(self):
        self.legacy_cache()
        # Existing Claude interval guard plus failed Codex polling exercises
        # both the fresh-cache and stale-fallback paths without real IO.
        return collect.snapshot()

    def assert_retired_absent(self, body):
        if isinstance(body, bytes):
            body = body.decode()
        for name in RETIRED:
            self.assertNotIn(name, body)
        self.assertNotIn("retired-marker", body)

    def assert_active(self, snap):
        self.assertEqual([r["rail"] for r in snap["rails"]], ACTIVE)
        self.assert_retired_absent(json.dumps(snap))

    def fake_vendors(self):
        auth = {
            collect._q.CODEX_AUTH: {"auth_mode": "chatgpt", "tokens": {"access_token": "fake-codex", "account_id": "fixture"}},
            collect._q.CLAUDE_CREDS: {"claudeAiOauth": {"accessToken": "fake-claude"}},
            collect._q.AGY_TOKEN: {"token": {
                "access_token": "fake-agy",
                "expiry": (self.now + datetime.timedelta(minutes=30)).isoformat()[:19]
                + ".123456789+09:00"}},
        }
        self.load.side_effect = lambda path: auth[path]
        self.api_key.side_effect = lambda name: "fake-" + name
        end = (self.now + datetime.timedelta(days=2)).isoformat()
        responses = {
            "https://opencode.ai/inference/go/v1/usage": {"usage": {
                "rolling": {"status": "ok", "percent": 0, "resetsAt": "2026-11-29T10:15:00.000Z"},
                "weekly": {"status": "rate-limited", "percent": 100, "resetsAt": "2026-11-30T00:00:00.000Z"},
                "monthly": {"status": "ok", "percent": 48, "resetsAt": "2026-12-01T00:00:00.000Z"},
            }},
            "https://api.deepseek.com/user/balance": {"balance_infos": [{"currency": "USD", "total_balance": "4.80"}]},
            "https://openrouter.ai/api/v1/credits": {"data": {"total_credits": 10, "total_usage": 3.85}},
            "https://api.anthropic.com/api/oauth/usage": {"limits": [
                {"kind": "weekly_all", "percent": 20, "resets_at": end, "is_active": True}]},
            "https://chatgpt.com/backend-api/wham/usage": {
                "plan_type": "prolite", "rate_limit": {"primary_window": {
                    "limit_window_seconds": 604800, "used_percent": 30,
                    "reset_at": int((self.now + datetime.timedelta(days=2)).timestamp())}}},
            collect.AGY_BASE + "loadCodeAssist": {
                "currentTier": {"name": "Antigravity"}, "paidTier": {"name": "Google AI Pro"}},
            collect.AGY_BASE + "retrieveUserQuota": {"buckets": [
                {"modelId": "gemini-3-flash", "resetTime": end, "remainingFraction": 0.9},
                {"modelId": "gemini-2.5-pro", "resetTime": end, "remainingFraction": 0.8},
                {"modelId": "claude-opus-5-5-high", "resetTime": end, "remainingFraction": 0.1}]},
        }

        def get(url, headers, data=None, method=None, *, follow_redirects=True):
            self.assertIn(url, responses)
            return None, json.dumps(responses[url]).encode()

        self.http.side_effect = get
        return responses

    def test_active_registry_matches_the_dashboard_rails(self):
        self.assertEqual([name for name, _ in collect.RAILS], ACTIVE)
        for name in RETIRED:
            self.assertFalse(hasattr(collect, f"collect_{name}"))
        self.assertFalse(hasattr(collect._q, "GROK_AUTH"))
        self.assertFalse(hasattr(collect._q, "_grok_access_token"))

    def test_all_collectors_use_only_active_auth_and_endpoints(self):
        responses = self.fake_vendors()
        self.legacy_cache()
        snap = collect.snapshot(force=True)
        self.assert_active(snap)
        self.assertEqual([r["status"] for r in snap["rails"]], ["ok"] * len(ACTIVE))
        self.assertEqual([r["gauges"][0]["used_pct"] for r in snap["rails"]], [20, 30, 20, 0, None, None])
        self.assertEqual([r["gauges"][0]["used"] for r in snap["rails"][-2:]], [4.8, 6.15])
        go = snap["rails"][3]
        self.assertIsNone(go["plan"])
        self.assertEqual([(g["key"], g["used_pct"], g["active"], g["window_seconds"]) for g in go["gauges"]],
                         [("rolling", 0, False, 18000), ("weekly", 100, True, 604800),
                          ("monthly", 48, False, None)])
        self.assertEqual(go["gauges"][1]["resets_at"], "2026-11-30T00:00:00+00:00")
        self.assertIsNone(go["gauges"][2]["period_start"])
        go_request = next(c for c in self.http.call_args_list if "/inference/go/" in c.args[0])
        self.assertEqual(go_request.kwargs["headers"]["Authorization"], "Bearer fake-OPENCODE_API_KEY")
        self.assertEqual(go_request.kwargs["headers"]["User-Agent"], "agent-config-quota/1.0")
        self.assertFalse(go_request.kwargs["follow_redirects"])
        agy = snap["rails"][2]
        self.assertEqual(agy["plan"], "Google AI Pro")
        self.assertEqual([(g["label"], g["used_pct"]) for g in agy["gauges"]],
                         [("5h Gemini", 20)])
        self.assertEqual(snap["rails"][1]["plan"], "ChatGPT Pro (prolite)")
        self.assertEqual(snap["rails"][1]["gauges"][0]["window"], "7d")
        self.assertTrue(snap["rails"][0]["gauges"][0]["active"])
        self.assertEqual({c.args[0] for c in self.http.call_args_list}, set(responses))
        self.assertEqual([c.args[0] for c in self.load.call_args_list],
                         [collect._q.CLAUDE_CREDS, collect._q.CODEX_AUTH, collect._q.AGY_TOKEN])
        self.assertEqual(self.http.call_count, 7)
        wham_headers = [c.kwargs["headers"] for c in self.http.call_args_list
                        if c.args[0].endswith("/wham/usage")]
        self.assertEqual([(h["Authorization"], h["chatgpt-account-id"]) for h in wham_headers],
                         [("Bearer fake-codex", "fixture")])

    def test_missing_go_meter_preserves_cached_usage_as_stale(self):
        responses = self.fake_vendors()
        self.legacy_cache()
        del responses["https://opencode.ai/inference/go/v1/usage"]["usage"]["monthly"]
        rail = collect.snapshot(only={"opencode-go"}, force=True)["rails"][0]
        self.assertEqual(rail["status"], "stale")
        self.assertEqual(rail["gauges"], self.gauges)

    def test_automatic_polls_one_due_rail_and_spaces_attempts(self):
        self.fake_vendors()
        cache = self.cache_load.return_value
        collect._snapshot(automatic=True)
        self.assertEqual(set(cache["_automatic_attempts"]), {"antigravity"})
        self.assertEqual(self.http.call_count, 2)  # two requests within this one rail
        collect._snapshot(automatic=True)
        self.assertEqual(self.http.call_count, 2)
        cache["_automatic_attempts"]["antigravity"] = (self.now - datetime.timedelta(seconds=61)).isoformat()
        collect._snapshot(automatic=True)
        self.assertEqual(set(cache["_automatic_attempts"]), {"antigravity", "claude"})
        self.assertEqual(self.http.call_count, 3)

    def test_automatic_cache_write_failure_does_not_poll(self):
        self.cache_save.side_effect = OSError("read-only cache")
        with self.assertRaises(OSError):
            collect.snapshot(automatic=True)
        self.http.assert_not_called()
        self.load.assert_not_called()

    def test_retry_after_supports_http_date(self):
        import urllib.error
        from email.utils import format_datetime
        now = self.now.replace(microsecond=0)
        until = now + datetime.timedelta(seconds=165)
        error = urllib.error.HTTPError("fixture", 429, "limited", {"Retry-After": format_datetime(until)}, None)
        self.assertEqual(collect._retry_after(error, now), 165)

    def test_retired_pi_codex_never_reads_auth_or_uses_cached_quota(self):
        self.legacy_cache()
        snap = collect.snapshot(only={"pi-codex"})
        self.assertEqual(snap["rails"], [])
        self.load.assert_not_called()
        self.http.assert_not_called()

    def test_expired_agy_token_triggers_refresh_and_fails_closed_if_still_expired(self):
        self.fake_vendors()
        self.load.side_effect = lambda path: {"token": {
            "access_token": "fake-agy", "expiry": "2020-01-01T00:00:00.123456789+09:00"}}
        with patch.object(collect, "_refresh_agy_token") as refresh:
            snap = collect.snapshot(only={"antigravity"}, force=True)
        refresh.assert_called_once_with()
        rail = snap["rails"][0]
        self.assertEqual(rail["status"], "unavailable")
        self.assertIn("open agy", rail["reason"])
        self.http.assert_not_called()

    def test_expired_agy_token_succeeds_after_refresh(self):
        self.fake_vendors()
        expired = {"token": {
            "access_token": "stale-agy", "expiry": "2020-01-01T00:00:00.123456789+09:00"}}
        fresh = {"token": {
            "access_token": "fresh-agy",
            "expiry": (self.now + datetime.timedelta(minutes=59)).isoformat()[:19]
            + ".123456789+09:00"}}
        self.load.side_effect = [expired, fresh]
        with patch.object(collect, "_refresh_agy_token") as refresh:
            snap = collect.snapshot(only={"antigravity"}, force=True)
        refresh.assert_called_once_with()
        rail = snap["rails"][0]
        self.assertEqual(rail["status"], "ok")
        self.assertEqual(rail["plan"], "Google AI Pro")
        self.assertEqual(self.http.call_count, 2)

    def test_legacy_cache_is_not_an_active_rail(self):
        snap = self.cached_snapshot()
        self.assert_active(snap)
        self.assertEqual([r["status"] for r in snap["rails"]], ["ok", "stale", "ok", "ok", "ok", "ok"])
        self.assertEqual([r["gauges"] for r in snap["rails"]], [self.gauges] * len(ACTIVE))
        self.cache_save.assert_called_once()
        self.assertIn("real auth read", self.cache_load.return_value["codex-cli"]["error"])

    def test_retired_only_selector_does_not_load_auth_or_poll(self):
        self.legacy_cache()
        for name in RETIRED:
            self.assertEqual(collect.snapshot(only={name}, force=True)["rails"], [])
        self.load.assert_not_called()
        self.http.assert_not_called()
        self.cache_save.assert_not_called()

    def test_missing_credentials_isolated_to_active_rails(self):
        self.load.side_effect = FileNotFoundError(2, "missing", "fixture-auth.json")
        snap = collect.snapshot()
        self.assert_active(snap)
        self.assertEqual([r["status"] for r in snap["rails"]], ["unavailable"] * len(ACTIVE))
        self.assertTrue(all("credential file missing" in r["reason"] for r in snap["rails"]))
        self.http.assert_not_called()

    def test_rate_limit_backoff_keeps_active_cached_numbers(self):
        import urllib.error
        self.legacy_cache()
        error = urllib.error.HTTPError("fixture", 429, "limited", {"Retry-After": "165"}, None)
        self.load.side_effect = error
        snap = collect.snapshot(force=True)
        self.assert_active(snap)
        self.assertEqual([r["status"] for r in snap["rails"]], ["stale"] * len(ACTIVE))
        self.cache_save.assert_called_once()
        self.load.reset_mock()
        snap = collect.snapshot(force=True)
        self.assert_active(snap)
        self.assertTrue(all("not re-polled" in r["reason"] for r in snap["rails"]))
        self.load.assert_not_called()

    def test_plain_and_color_renderers_do_not_revive_cached_rail(self):
        snap = self.cached_snapshot()
        for color in (False, True):
            body = render.render_text(snap, color=color)
            for name in ACTIVE:
                self.assertIn(name, body)
            self.assert_retired_absent(body)
            self.assertIn("25%", body)
            self.assertIn("stale", body)

    def test_cli_json_and_text_use_active_snapshot(self):
        snap = self.cached_snapshot()
        for args in (["quota.py"], ["quota.py", "--json"]):
            out = io.StringIO()
            with patch.object(collect, "snapshot", return_value=snap), contextlib.redirect_stdout(out):
                self.assertEqual(quota.main(args), 0)
            if "--json" in args:
                self.assert_active(json.loads(out.getvalue()))
            self.assert_retired_absent(out.getvalue())
            for name in ACTIVE:
                self.assertIn(name, out.getvalue())

    def test_watch_uses_active_snapshot(self):
        snap = self.cached_snapshot()
        out = io.StringIO()
        with patch.object(collect, "snapshot", return_value=snap), \
                patch.object(quota.time, "sleep", side_effect=KeyboardInterrupt), \
                contextlib.redirect_stdout(out):
            quota.watch(120)
        for name in ACTIVE:
            self.assertIn(name, out.getvalue())
        self.assert_retired_absent(out.getvalue())
        self.assertIn("\033[?25h", out.getvalue())  # cursor restored

    def test_web_snapshot_and_ttl_ignore_legacy_rail_cache(self):
        self.legacy_cache()
        with tempfile.TemporaryDirectory() as directory, \
                patch.object(serve, "STATE_DIR", directory), \
                patch.object(serve, "LAST", str(Path(directory) / "last.json")), \
                patch.object(serve, "_cache", {"snap": None, "at": 0.0}):
            snap = serve.get_snapshot(300)
            self.assert_active(snap)
            self.assert_active(json.loads((Path(directory) / "last.json").read_text()))
            with patch.object(collect, "snapshot", side_effect=AssertionError("TTL re-poll")):
                self.assertIs(serve.get_snapshot(300), snap)
            handler = object.__new__(serve.Handler)
            handler._send = Mock()
            for path in ("/api/snapshot.json", "/api/text"):
                handler.path = path
                handler.do_GET()
                status, _, body = handler._send.call_args.args
                self.assertEqual(status, 200)
                self.assert_retired_absent(body)
                for name in ACTIVE:
                    self.assertIn(name.encode(), body)
            # The browser draws precisely the JSON snapshot's rail array.
            self.assertIn("rails.innerHTML=snap.rails.map", serve.PAGE)


if __name__ == "__main__":
    unittest.main()
