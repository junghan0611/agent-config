# git-hooks — global commit/push safety rail

> **Why**: agents (and humans on a bad day) accidentally commit/push real
> names, company terms, or API keys to **public** repos under
> `~/repos/gh/`. Cleaning up via `git push --force` is costly and
> sometimes too late.
>
> **What**: a global `core.hooksPath` that scans staged/pushed diffs for
> identity terms (in public repos) and secrets (everywhere), and BLOCKS
> the operation. Same SSOT across all devices via nixos-config.

## Layout

| File | Role |
|------|------|
| `pre-commit` | Hook entry — staged diff scan |
| `pre-push` | Hook entry — push-range scan (final safety net) |
| `_scan.sh` | Shared scanner (added-lines parser + terms + secrets) |
| `_delegate.sh` | Chain to repo-local `.git/hooks/<name>` or `.husky/<name>` |
| `gitleaks.toml` | Secret detection rules (extends gitleaks defaults) |
| `sensitive-terms.txt` | Identity term regex list (one ERE per line) |
| `allowlist-paths.txt` | Paths to skip (build outputs, lockfiles, binaries) |

## Mode

The hook auto-detects mode per-repo:

| Mode | Trigger | Scans |
|------|---------|-------|
| `strict` | `origin` matches `github.com/junghan0611/*` or `github.com/junghanacs/*` | secrets **and** identity terms |
| `loose` | any other origin (work repos, third-party clones, local-only), plus known private repos listed below | secrets only |
| `off` | per-repo override file says so | nothing (with WARN) |

**Known private loose repos**: `_scan.sh` forces `loose` for PRIVATE repos
whose `origin` matches the strict namespace but whose content legitimately
carries identity terms. Identity-term scanning is skipped there; gitleaks/secret
scanning still runs. Add each name explicitly — do not wildcard. Bot-workspace
graduation checklist: nixos-config `ORACLE.md` "Bot workspace git".

| Repo | Why |
|------|-----|
| `junghan0611/session` | private session archive; SHA inventories retain original project paths (GLG-approved 2026-11-02); Git stores metadata and annex pointers, not session content |
| `junghan0611/openclaw-config` | private memory/config data |
| `junghan0611/apply` | private job-application workspace — résumés must name real employers and clients |
| `junghan0611/workspace-bbot` | graduated OpenClaw bot narrative git (folder name = repo name, always private) |
| `junghan0611/workspace-glg` | graduated OpenClaw bot narrative git (folder name = repo name, always private) |
| `junghan0611/workspace-gpt` | graduated OpenClaw bot narrative git (folder name = repo name, always private) |
| `junghan0611/workspace-mini` | graduated OpenClaw bot narrative git (folder name = repo name, always private) |

The match is on the full `origin` URL (`.git` suffix optional), not the
directory name. Unlisted repos in the strict namespace, such as
`junghan0611/session-extra` or `junghan0611/apply-extra`, stay `strict`.

Regression: `python3 git-hooks/test-private-modes.py` checks exact private origins,
lookalikes and continued secret blocking using synthetic, local-only repositories
and the installed gitleaks. It performs no commit, push or network request.

**Per-repo override**: write `strict` / `loose` / `off` (single word) to
`<repo>/.git-hooks-mode`. Only the first line is read (`head -1`), so anything
below it is free-form justification. Useful for:
- Forcing strict on a work repo that will later be open-sourced
- Forcing loose on a personal repo that legitimately discusses identity
  terms (rare — usually the right answer is to put that detail in a
  gitignored `PRIVATE.md`)

**Known `off` repos** — none right now, and the one case that asked for it is
worth keeping as precedent because of how it ended.

`~/repos/gh/session` (the GLG session corpus, 2.9 GB / 2,145 immutable `.jsonl`)
was put on `off` on 2026-09-02: its initial-commit diff took gitleaks **47m47s**
(measured), and the corpus is speech-of-record — `session/AGENTS.md` forbids
editing a `.jsonl`, so a finding had no "fix and re-stage" path. The gate could
only block, never resolve.

Hours later GLG deleted the corpus's `.git` entirely (verified: no
`~/repos/gh/session/.git`). The corpus is now a plain data folder, kept by
snapshot rather than by commit, and no hook runs there at all. The reason is the
one worth carrying: **the guard had started costing the work it exists to
protect** — embedding stalled while the session went round on git and secrets.
`.git-hooks-mode` is left in that folder as a standing default should anyone ever
`git init` it again.

Read that as the shape of a real `off` case: not "the scan is annoying" but
"this content cannot be edited to satisfy the scan, there is no remote to
protect, and the gate is now blocking the actual job." Two of those three no
longer needed a hook answer — they needed git to leave.

**Per-repo allowlist**: extra path regexes can go in
`<repo>/.git-hooks-allow` (same format as `allowlist-paths.txt`).

> ⚠ **The path allowlist does not reach gitleaks.** `allowlist-paths.txt` and
> `.git-hooks-allow` are consumed by `parse_added_lines`, which feeds the
> identity-term scan and the no-gitleaks fallback. Gitleaks receives added
> content from **all paths**, with diff metadata and removed lines excluded.
> In particular, `@@` function-context text is not an added line. Allowlisting
> a path never silences gitleaks on added content in that path.

Regression: `python3 git-hooks/test-added-secrets.py` checks staged and push-range
scans against synthetic commit objects: unchanged keys in hunk context and removed
secrets pass; actual added tokens (including allowlisted paths) remain blocked.
It performs no commit or push to a real repository and no network request.

### Verified public checksum exception

`generic-api-key` can mistake a filename containing `session-key` followed by a
SHA-256 pin for a credential. The config inherits that default rule and adds one
**match-scoped** exception per OpenClaw release whose `session-key` chunk changed:
the exact filename plus its verified checksum — `session-key-CSDERtm3.mjs`
(2026.11.3, unchanged in 11.4) and `session-key-CqAyZeVk.mjs` (2026.11.7). The
sources are the public distribution artifacts
([11.3](https://unpkg.com/openclaw@2026.11.3/dist/session-key-CSDERtm3.mjs),
[11.7](https://unpkg.com/openclaw@2026.11.7/dist/session-key-CqAyZeVk.mjs)), each
matching the live Docker dist; the SHA-256 values are recorded in the config. This
is not a blanket hash, line, or file exception. A new OpenClaw release that
renames the chunk adds one more verified pair here, with its test row. Other digests, filenames, key assignments and secrets on the same line
or elsewhere in the same file remain subject to scanning. `.git-hooks-allow`
cannot resolve this kind of gitleaks finding.

For a verified private compiler revision reported as `generic-api-key` on `API_REV = '<sha>'`, first confirm the exact value against the source repository's commit. Then, in the consumer checkout, set `git config --local agent-config.apiRevisionPin <verified-lowercase-sha1>`. The hook reads one pin from that clone only and exempts only the exact single-quoted assignment match; another SHA, a credential field or an adjacent finding still blocks. An invalid or multi-valued setting does not grant an exception. Do not add the private revision to the tracked TOML. Remove the local entry with `git config --local --unset agent-config.apiRevisionPin` when it is no longer needed.

`test-added-secrets.py` covers the exact pin and those negative controls through
both staged and push-range scans, at both patch paths used by nixos-config and
openclaw-config. The regressions are offline; they do not fetch the public asset.

### Exact, repository-local snapshot symbols

For a confirmed `generic-api-key` false positive in a generated JSON snapshot, an operator may set one `agent-config.snapshotSymbolPath` to the exact repository-relative JSON path (or the single supported layout literal, `'projects/*/snapshot/project.json'`) and add each reviewed `agent-config.snapshotSymbol` with `git config --local --add`. Only `CMD_` and `RSP_` uppercase symbols in a standalone JSON `"key": "…"` field qualify. The filter checks the original diff path and the scanner's exact match; it does not bypass the scanner or allowlist a file. Other values, other paths, adjacent findings and all other rules still block. Keep private paths and values in local Git config, not in tracked files. Both staged and push-range scans use this check. With no Python, invalid settings or a scanner failure, no exception applies.

## What gets scanned

Only **added lines** in the diff (lines starting with `+` excluding
`+++` headers). Pre-existing content is grandfathered — touch a line
that contains an identity term and the hook will block; leave it alone
and it remains.

This matches `gitleaks protect --staged` semantics.

## Bypass — GLG only

```bash
AGENT_ALLOW_UNSAFE_COMMIT=1 git commit -m "..."
AGENT_ALLOW_UNSAFE_COMMIT=1 git push
```

Use only for genuine false positives (meta references, documentation
about the patterns themselves, audit trails). **Agents must never set
this env var themselves.** See `~/AGENTS.md § Bypass policy`.

`git commit --no-verify` and `git push --no-verify` also bypass — but
since both pre-commit and pre-push run, `--no-verify` on commit alone
is still caught at push. Treat `--no-verify` as a "GLG-typed manually"
gesture, not an agent move.

## Adding patterns

Edit `sensitive-terms.txt`:

```
# One ERE pattern per line. Matched case-insensitively.
# Korean characters and ASCII both supported.
\bnewterm\b
\bnewhandle[0-9]*\b
```

Test before committing:

```bash
# Try a fake commit to confirm the pattern catches what you expect
echo "this contains newterm somewhere" >> /tmp/test.txt
git add /tmp/test.txt
git diff --cached -U0 | ~/repos/gh/agent-config/git-hooks/_scan.sh staged
```

## OPEN — the prefix rules have no left boundary (2026-09-02)

**Measured, not fixed.** Nothing in this directory was changed for it. Recorded
here so the next person starts from the receipts instead of re-deriving them.

**The defect.** 15 rules in `gitleaks.toml` match a literal prefix with no left
token boundary — lines 44, 50, 56, 62, 68, 74, 80, 86, 102, 108, 114, 120, 146,
152, 158 (anthropic, OpenAI legacy/project, OpenRouter, Google AI, Groq,
HuggingFace, Replicate, GitHub PAT/fine-grained/OAuth/App, Telegram, Slack,
Discord). Since urlsafe-base64 uses `[A-Za-z0-9_-]`, a `r8_` or `hf_` sitting
mid-blob matches. Real case: GPT reasoning signatures inside session
transcripts.

**What it does NOT do:** it does not miss real tokens. Measured on gitleaks
8.30.1 with a two-line sample (blob-internal `r8_`, then a realistic
`REPLICATE_API_TOKEN=r8_…`), the current config reports **both**. The cost is a
false positive added, not a detection lost — which matters, because a rail that
cries wolf trains people to reach for the bypass.

**Do not fix it with lookbehind.** `(?<![A-Za-z0-9_-])` makes gitleaks **panic**
(`invalid named capture`) — it compiles rules with Go `regexp`/RE2, which has no
lookbehind. The working form is a non-capturing alternation plus an explicit
secret group:

```toml
regex = '''(?:^|[^A-Za-z0-9_-])(r8_[a-zA-Z0-9]{20,})'''
secretGroup = 1
```

`Match` then keeps the leading delimiter while `Secret` holds the token alone,
which is what `_scan.sh` prints (`.Secret[0:80]`). No `(?m)` is needed: gitleaks
scans the stdin stream whole, so `^` covers the first line and every later line
is preceded by a newline, which already satisfies `[^A-Za-z0-9_-]`. (A rule
anchored on a bare `^` *would* need `(?m)`.)

**Four traps, each one measured:**

1. **Not a `sed` sweep.** `openrouter` (62) and `github-app` (120) already
   contain capture groups, so wrapping them shifts what `secretGroup = 1` points
   at. The boundary alternation must stay non-capturing, and those two need
   their group numbers re-checked by hand.
2. **`useDefault = true` does not rescue this.** The default ruleset has no
   Anthropic / OpenRouter / Groq / HuggingFace / Replicate / Slack / Discord
   rule at all, so deleting our customs would delete the detection. And the
   default GitHub PAT/OAuth rules match blob-internal `Xghp_…` / `Xgho_…`
   themselves — "drop the duplicate custom rule" fixes nothing there. Only
   Google is a genuine duplicate, and our custom one is the *worse* of the two
   (it re-introduces a false positive the default does not have).
3. **The fallback is boundary-less too.** `_scan.sh:248-250` runs a bare ERE
   when gitleaks is absent. Fixing only the toml silently splits the two paths.
4. **A left boundary is not zero-FP.** A blob that *begins* with `r8_` right
   after a delimiter still matches. Anyone promising "fixed" is overselling.

**Trap for whoever writes the test matrix:** do not build fixtures out of
sequential alphabets. `r8_abcdefghijklmnopqrstuvwxyz0123456789ABCD` is silently
dropped by the inherited global allowlist — `--log-level=trace` shows
`skipping finding: global allowlist allowed-stopword=abcdefghijklmnopqrstuvwxyz`.
A fixture that never fires reads exactly like a rule that works. Use random
strings.

**Status:** open. The prescription, if it is ever taken up, is per-service and
not global — fix the customs worth keeping with a start/delimiter/blob-internal/
UTF-8 matrix each, compare Google and GitHub against default-only before
deleting anything, and decide the fallback's parity in the same pass.
Independently reviewed 2026-09-02 (`openai-codex/gpt-5.6-terra`); receipts are
that review plus the commands above.

## Installation

### Local overrides and Husky (checked 2026-10-12)

Git's repository-local `core.hooksPath` takes precedence over the global setting.
A local `.husky/_` therefore skips this directory's safety scanner, even though
Husky's own lint/typecheck hook still runs. Diagnose with
`git config --show-origin --show-scope --get-all core.hooksPath`.

The global `pre-commit`/`pre-push` already scan first and invoke `_delegate.sh`
after success; that resolves executable classic `.git/hooks/<name>` first, then
`.husky/<name>`. Do not disable Husky checks or bypass the scanner to compose them.
Removing a local override requires GLG's explicit authorization, and its installer
must not immediately recreate it. Entwurf0.35's source `prepare` now builds the
bridge without invoking Husky, and its observed checkout inherits this global
path. This is source/config evidence, not a claim that every clone was repaired.

### Global provisioning

Set globally (via nixos-config home-manager):

```nix
programs.git.settings.core.hooksPath = "${vars.homeDirectory}/repos/gh/agent-config/git-hooks";
```

This applies on every `home-manager switch`. The hook files are
already executable and on the SSOT path — no per-repo install needed.

`gitleaks` itself is added to `users/junghan/modules/development/default.nix`.
Without it, the hook falls back to a small built-in pattern set (still
catches the most dangerous keys: anthropic/openai/google/groq/github/PEM).

## Failure mode

If the hook script itself crashes (bug), the commit is **blocked** with
a clear error (exit 2). That's the "let it crash" posture — better than
silently letting an unsafe commit through.

If you need to commit while debugging the hook, set
`AGENT_ALLOW_UNSAFE_COMMIT=1` and fix the hook in a follow-up.
