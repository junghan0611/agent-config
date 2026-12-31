# Harness surfaces

Moved from the root README at `f05f103` (2026-10-30) without rewriting; only links and positional words were adjusted for the new location. The front door is [README.md](../README.md).

## Harness Support

| Harness | Memory | Skills | Notes |
|---------|--------|--------|-------|
| **pi + entwurf** | `semantic-memory` skill; Pi-native shortcuts only where Andenken is separately registered | full skill set on the host; the Claude ACP overlay gets this repo's explicit skill-plugin farm | SDK isolation (`settingSources: []`); skills injected via `entwurfProvider.skillPlugins`, not ambient host-global links |
| **pi + direct Anthropic provider** | same `semantic-memory` skill; optional existing Andenken package supplies `session_search` / `knowledge_search` | full skill set | Direct provider — available, not the current default |
| **Claude Code** | andenken skill (CLI wrapper) | full skill set | CLAUDE.md + hooks; `entwurf-bridge` MCP available; settings tuned to mirror entwurf overlay (`autoMemoryEnabled: false`, binary/external tools deny-listed); `permissions.defaultMode: bypassPermissions` — agent-config owns the native key, entwurf owns the ACP overlay's |
| **Codex CLI** | skill surface; entwurf-owned MCP wiring | full skill set with `full`; only `m365` with `work` | `~/.codex/skills/` from SSOT. `work` links the skill only; `full` also supplies initial non-Entwurf config defaults, while entwurf owns MCP/env and the `thread-title` atom in the regular live file. Verified as a garden citizen from a direct session |
| **Antigravity CLI (`agy`)** | skills here; settings/MCP owned by entwurf | full skill set | `~/.gemini/antigravity-cli/skills` from SSOT; `settings.json` + `mcp_config.json` are entwurf-owned. Legacy native-push citizen, **paused in Entwurf 0.45.0 (#152)**: dispatch and registration refuse before probing; no mailbox, no fresh launch, and no receive claim from this cut |
| **Copilot CLI** | skill surface only from this repo | full skill set | `~/.copilot/skills` → `skills/` (directory symlink). `settings.json` / birth plugin / statusLine are entwurf-owned (`install-copilot-bridge`, `install-copilot-statusline`). Entwurf's first-party receiver rings an announce-only doorbell; the citizen drains its mailbox with `entwurf_inbox_read`. This cut does not re-certify its native rail |
| **Kiro CLI** (optional) | skill surface only from this repo | full skill set when installed | `~/.kiro/skills` → `skills/` when `kiro-cli` is on `PATH`. Kiro is intentionally not an entwurf citizen; its settings, agents, and sessions remain Kiro-owned. |
| **pi-durable** (separate native harness) | its own SQLite conversation store; **explicitly admitted closed snapshots** are now searchable as `source: pi-durable` ([andenken#15](https://github.com/junghan0611/andenken/issues/15), completed 2026-10-15), not automatic live collection | **full skill set, with no new link** — the durable app calls the same `loadSkills({cwd, agentDir, skillPaths, includeDefaults:true})` pi does (read at `experimental/durable/prompt.ts:34` @v1.0.4), so `~/.pi/agent/skills` reaches it | Entwurf **0.55.1** supplies its emitted app/TUI carrier and ten exact **Pi 1.5.2** SDK members (supplier source `afc87762` `package.json` read 2026-11-20; was 0.45.0 / nine Pi 1.4.0 members on 2026-10-27); no operator runtime source checkout or old fixed-XDG runtime is required. Classic Pi extensions still do not load. This repo supplies an explicit native env/hide + background-bash aggregate, not an ExtensionAPI shim. `semantic-memory` remains the skill door; its Pi-only registerTool shortcuts are absent. Same-id `--continue --native-module` restart measured on 2026-10-08; [reference](../pi-durable/README.md), [matrix and receipts](../PI-DURABLE.md). |
| **OpenClaw** | andenken skill (same SSOT via symlink) | full skill set | settings / Nix store mount |

[andenken](https://github.com/junghan0611/andenken)'s session index now distinguishes `source: pi | claude | pi-durable`. The durable source requires a separately authorized closed snapshot; initial coverage is one admitted conversation, not all live durable sessions. Shared excerpts dispatch by source, and durable entry IDs are not JSONL line numbers. `session-recap` remains JSONL-only. [semantic-memory](../skills/semantic-memory/SKILL.md), [session-recap](../skills/session-recap/SKILL.md) and [memory-sync](../skills/memory-sync/SKILL.md) preserve those different contracts. Other harnesses can share skill access without their native transcripts having a first-class indexed source tag.

## Claude Code as Native Pi Surface

When entwurf isn't the path (operator chooses native Claude Code, or the 2026-06-15 Anthropic billing shift puts more sessions on direct Claude Code), `claude/settings.fragment.json` (workstation) and `claude/settings.server.json` (server) keep the native session as close to entwurf's ACP overlay as possible.

`~/.claude/settings.json` is **co-owned** with entwurf's meta-bridge installer (keysets *intended* to be disjoint — see the warning below). On workstations `setup` therefore **merges** the agent-config keyset (`settings.fragment.json`) into the live file instead of symlinking it — a symlink is whole-file ownership and the next writer's atomic rename would silently clobber the other side. agent-config owns hooks / language / personal-preference toggles / `enabledPlugins.*@claude-plugins-official` / **`permissions.defaultMode`**; entwurf owns `permissions.allow/deny` / `statusLine` / B-lite single-driver scalars / meta wiring (`enabledPlugins.entwurf-meta-receive`, `extraKnownMarketplaces`). The `permissions` object is split down the middle and stays disjoint: the fragment carries `defaultMode` alone and jq's recursive object merge leaves entwurf's `allow`/`deny` arrays untouched. The SSOT for entwurf's side is `entwurf.install-state.json`, and entwurf ships the preventive check: `./run.sh check-keyset-overlap <fragment>` from the entwurf repo names every colliding key. Server devices take the same keyset-merge path (`run.sh` merges `settings.server.json` into the live file — it is **not** a symlink), and they do carry a meta-bridge: oracle's install-state owns 17 settings keys plus `mcpServers.entwurf-bridge` in `~/.claude.json` (measured 2026-09-01 — `python3 scripts/meta-bridge-state.py check` from the entwurf repo).

**The keyset is disjoint again (2026-09-01).** `check-keyset-overlap` went 2 → 0 for `settings.fragment.json` and 18 → 2 for `settings.server.json`. The server file had carried entwurf's whole keyset from the pre-merge single-owner era — `statusLine`, `extraKnownMarketplaces.meta-bridge-local`, `enabledPlugins.entwurf-meta-receive`, `cleanupPeriodDays` and the B-lite scalars — and two of those copies had gone stale: the `statusLine.command` still named `~/.claude/statusline.sh` and the marketplace `.assembled` path still named `~/repos/gh/entwurf/pi/meta-bridge/`, both locations entwurf has since moved from (live values: `entwurf/scripts/meta-bridge-statusline.sh`, `~/.local/share/entwurf/meta-bridge/`). EXISTING-WINS meant the stale copies never reached the live file, which is exactly the silent shape [`5b9c75c`](https://github.com/junghan0611/agent-config/commit/5b9c75c) called a drift bomb. The remaining 2 collisions are `permissions.allow`/`deny`, **kept on purpose**: entwurf's ledger records one added item there (`allow: ["mcp__entwurf-bridge__*"]`, `deny: []`), so the arrays are substantially ours, and under `permissions.defaultMode: "bypassPermissions"` they are inert anyway. `permissions.defaultMode` is **not** among the collisions — the pin below is clean. Run the guard before adding any key to either file.

| Axis | entwurf overlay | agent-config Claude Code |
|---|---|---|
| `permissions.defaultMode` | `"bypassPermissions"` (read at `pi-extensions/lib/acp/overlay.ts:122` @`48dcc9a`, 2026-10-12) | `"bypassPermissions"` |
| auto-memory | `autoMemoryEnabled: false` + empty `projects/` tree | same — per-cwd `memory/` kept empty |
| binary tools (PlanMode / Worktree) | not exposed | deny-listed |
| external surface tools (Agent / AskUserQuestion / Task list / Cron*) | not exposed | deny-listed |
| background-command tools (Monitor / TaskOutput / TaskStop) | not exposed | open since 2026-12-27; entwurf stopped denying them too, and its setup removes the ones its install record says it added. One left over from an older agent-config setup is not in that record: delete it from the live file by hand |
| plugin farm | none | `enabledPlugins` false for all |
| MCP entwurf bridge | `entwurf-bridge` mounted | `mcp__entwurf-bridge__*` allowed |
| operator hooks | empty (`hooks: {}`) | `peon-ping` retained (deliberate) |

**`permissions.defaultMode: "bypassPermissions"` — two surfaces that must carry the same value.** Both `settings.fragment.json` (workstation) and `settings.server.json` (server) pin the key here as of 2026-08-08. **This is the operator-owned native authority choice, paired with an isolated ACP-owned setting** — see the settled boundary below. The older `default` mismatch is historical; the current overlay is paired.

Two surfaces, because there are two config reads. Native Claude Code reads `~/.claude/settings.json`. An ACP peer does **not**: `claude-agent-acp` reads through `CLAUDE_CONFIG_DIR`, which entwurf's overlay redirects at a pi-owned directory whose `settings.json` the overlay authors itself ([`pi-extensions/lib/acp/overlay.ts`](https://github.com/junghan0611/entwurf), `overlaySettingsJson()`). A peer session therefore never sees this repo's value at all. **If the two surfaces disagree, the failure is silent and asymmetric** — the operator's own sessions run bypass while every peer still stalls on a skill edit, which reads as "entwurf is broken" rather than "one config key is unpaired."

**Historical failure, not the current overlay setting:** an allow-list alone did not substitute for bypass. The earlier overlay premise — "`default` auto-passes every exposed tool" — missed Claude Code's **hardcoded `.claude/` write guard** (reported from v2.1.79 at [claude-code#36497](https://github.com/anthropics/claude-code/issues/36497); upstream issue status was not rechecked in this cut). The retained v2.1.226 measurement: under `default` + full allow-list an edit to `~/.claude/skills/…/SKILL.md` prompts (`Yes, and allow Claude to edit its own settings for this session`) and the session **blocks until a human answers** — and the prompt's only escape hatch is scoped `for this session`, so there is no durable opt-out. Under `bypassPermissions` the same edit passes silently, as does a write to `~/.claude/` itself. That was the skill-edit stall; today's overlay pins bypassPermissions and no new vendor measurement was run here.

`merge_settings` is EXISTING-WINS, so this pin only **fills** the key on a device that lacks it. A device already carrying `"default"` keeps it and `setup` emits a divergence warning instead — clear the key from the live file to let the new default land.

**Code Mode is on by default (2026-12-31).** Both files set `env.CLAUDE_CODE_EXPERIMENTAL_CODE_MODE: "1"`. The feature is experimental and off upstream; with it, Claude writes JavaScript that makes the tool calls ([docs](https://code.claude.com/docs/en/code-mode)). Measured on one workstation with Claude Code 2.1.358: `entwurf_self`, `entwurf_v2` and `entwurf_inbox_read` work from a script, a mailbox doorbell wakes an idle session, `entwurf_resume_call` reopens the session under the same garden id still in Code Mode, and a shell-based skill runs. Mail to and from Pi or Codex was not tested in Code Mode. A session started without Code Mode resumes without it; a Code Mode session is refused on resume while the variable is off. Claude in Chrome and Remote Control are unavailable in Code Mode, so start those sessions with `CLAUDE_CODE_EXPERIMENTAL_CODE_MODE=0`: a `0` in any one place wins.

**The split is deliberate and settled (2026-08-08, with entwurf's steward) — this key stays here.** The dividing line is blast radius, not key tidiness:

| Layer | Owner | Why |
|---|---|---|
| Native Claude Code, operator-wide | **agent-config / operator** | `~/.claude/settings.json` governs *every* native session. `bypassPermissions` is the same authority as `--dangerously-skip-permissions`, so a public package must not switch it on as a side effect of installing a plugin and a mailbox. Turning global YOLO on is the operator's own act. |
| ACP child runtime, isolated | **entwurf overlay** | The child is sealed off by `CLAUDE_CONFIG_DIR` and never reads the file above, so the value has to be pinned again in `overlay.ts`. entwurf also constrains the callable-tool surface and owns the unattended turn, so the risk stays inside its own sandbox. |

entwurf's meta-bridge deliberately does **not** claim `permissions.defaultMode`: its `smoke-meta-keyset-guard.sh` fixture lists the key as a legitimate consumer-owned field ("`permissions.defaultMode` … must NOT trip the guard"). Reading its ownership of `permissions.allow/deny` as an argument that it should own `defaultMode` too gets the boundary backwards — those constrain which tools exist, this one decides how much authority the operator hands the whole machine.

Entwurf claiming the native key later would be a policy change, not a one-line addition: managed-scalar entry, install/uninstall snapshot and restore, keyset-guard update, removal from this repo in the same beat, explicit opt-in for public installs, and clean-host docs carrying the warning. Not scheduled.

**The warning-key asymmetry is also retired in source (read 2026-10-12 @`48dcc9a`).** The earlier package pinned `skipDangerousModePermissionPrompt: true` while declining to own global YOLO; thinkpad/oracle then entered bypass without a warning. Current `scripts/meta-bridge-state.py:90–128` puts that key in `RETIRED_SETTINGS_SCALARS`, not `MANAGED_SETTINGS_SCALARS`: an old owned ledger entry permits one-shot relinquishment, while a bare matching live value is not provenance. The warning and authority now belong to the operator. This resolves the old source-level ‘unresolved’ claim; neither host's live setting nor retirement journey was rechecked or modified here.

Aside from the hook channel, the two surfaces are interchangeable. This is the resident-side counterpart to **Asymmetric Mitsein** (asymmetric coexistence) — pi can spawn or message native Claude Code without the native surface drifting from pi conventions. Both halves of the harness pair stay aligned regardless of which one the operator is sitting in.

### Code Mode: Pi and native Claude Code

Code Mode changes how a model calls tools; it is not a separate chat turn or citizen. This repo enables Pi's built-in tool with `defaultTools: ["+codemode"]` and leaves `codemode.mode` at its default, `on`. This keeps directly exposed tools alongside the script tool. We keep that choice rather than switching to `only`: direct calls suit a single source read, and scripts can gather, filter or combine results before returning them. Exposure still depends on the tool. Native Claude Code's Code Mode takes a different approach: the model calls `REPL` and `Poll`, and the script calls the tools.

On 2026-12-31, Pi 1.12.0 with `pi-claude-code` and native Claude Code 2.1.358 used Claude Opus 5.6 for the same read-only probe: two reads and an intentionally failing Git command, called in parallel by one script. This was a comparison of the tool surfaces, not the models or ACP.

| | Pi `codemode` (`on`) | Native Claude Code Code Mode |
|---|---|---|
| Result | Returned directly by the script tool | `REPL` acknowledged dispatch; the script result appeared in `Poll` |
| Observed Bash failure | Fulfilled promise, numeric `exit_code: 128` | Fulfilled promise, `{ error: "Exit code 128\n…" }` from `tools.Bash` |
| Other calls in the script | Both successful results remained | Both successful results remained |

A fulfilled call is not proof the command succeeded; dispatch is not completion. No token or speed comparison was made. This Pi result does not certify Code Mode in pi-durable. In a separate post-reopen probe on Entwurf 0.85.0, pi-durable's Code Mode `bash` result exposed a numeric `exitCode` (camelCase), not Pi's `exit_code`; see the [consumer receipt](../pi-durable/README.md#2027-01-01--installed-npm-0850-on-cyborg-after-the-recall-handoff).

### Pi with Claude Code as a model provider — opt-in trial

[`pi-claude-code`](https://github.com/earendil-works/pi-claude-code) routes inference through `claude -p` using the existing Claude Code login. **Pi still owns the conversation, tools, and Pi `codemode`.** This is neither a native Claude Code session nor Entwurf's Claude ACP backend. It is a separate route to observe alongside ACP, not a setup default or a replacement for either route.

```sh
entwurf pi -e git:github.com/earendil-works/pi-claude-code@53f46bb5f05ac97c01f077b5bc7b6bb765ce415f \
  --model claude-code/claude-opus-5-6 --thinking medium
```

The `-e` load is for this launch; `entwurf pi` adds `--entwurf-control` (pass it explicitly with a direct `pi` launch). A fresh start with this selector and one addressed send to pi-durable were observed. [Entwurf #190](https://github.com/junghan0611/entwurf/issues/190) records the stale sender label after a live model switch and a separately reported resume failure; a fresh start does not prove same-ID resume. Access and billing depend on the active Claude Code connection and vendor policy; a `(sub)` display or an overage error is not a no-charge guarantee. Entwurf owns the separate ACP adapter version and release.

## Pi Config ([`pi/`](../pi/))

| File | Purpose |
|------|---------|
| `settings.json` | The single pi settings **reference**: `_common` plus `_workstation` / `_server` overlays, with `_`-prefixed keys carrying the prose. `setup` resolves one overlay and **merges** the result — never symlinks, because the pi runtime co-owns the live file |
| `keybindings.json` | Custom keybindings |
| `claude-plugin.json` | Manifest used by this repo's local entwurf Claude plugin root |

This repo is a place to **look a setting up**, not a live config store. The merge is EXISTING-WINS, so editing `pi/settings.json` provisions a fresh machine and only *warns* on a running one — to change a running one, edit `~/.pi/agent/settings.json`. `pi/settings.server.json` was folded in on 2026-08-06: with entwurf's `packages[]` entry and the runtime's `lastChangelogVersion` both removed as not-ours, its only remaining divergence was `defaultThinkingLevel`, and a whole second copy of a file for one scalar is a file that drifts.

## entwurf Skill Plugin (agent-config local layout)

entwurf runs Claude with `settingSources: []` (SDK isolation), so `~/.claude/skills/` is **not** auto-discovered. The bridge's install contract — plugin shape, `skillPlugins`, fail-fast validation — is documented upstream in entwurf's README §Custom Skills.

What this repo does is narrower: `run.sh setup` builds **one local consumer layout** under `~/.pi/agent/claude-plugin/` (manifest + per-skill symlinks back to `agent-config/skills/`) and points this repo's pi settings at that path. That path is an agent-config convention, not a entwurf contract.

Adding a new skill here still works the same way: drop it into `agent-config/skills/<name>/SKILL.md` add its tier to `skill-tiers.tsv`, and re-run `./run.sh setup --profile full`. The same SSOT fans out to pi, Claude Code, the entwurf Claude plugin, Codex, Antigravity, and Copilot when its runtime/home is present. When `kiro-cli` is installed, it also links Kiro's personal root at `~/.kiro/skills/`.

> `~/.gemini/` is Antigravity's home, not Gemini CLI's. The standalone `gemini` binary is gone from this machine and its legacy surface (`~/.gemini/settings.json`, `~/.gemini/skills/`) was retired 2026-08-06 — but `~/.gemini/antigravity-cli/` and `~/.gemini/config/` are live and must survive any cleanup of that directory.

Codex's `config.toml` is materialized as a **regular file**, never linked. `agent-config` supplies only its initial non-Entwurf defaults and preserves an existing regular file byte-for-byte; entwurf's `run.sh setup` subsequently owns the MCP/env boundary and the `thread-title` status atom (and their inverse). Do not add either Entwurf atom to `codex/config.toml` here.

For Antigravity direct mode, `run.sh setup` wires only the skills path. Both `settings.json` and `mcp_config.json` are **not** wired from here — `entwurf`'s `install-agy-bridge` / `install-agy-statusline` adapters own them: they adopt or create a regular file and record the bare `entwurf-bridge` / `entwurf-agy-statusline` stable bins. A symlink from this repo makes those adapters REFUSE.

The same split now covers Claude Code's own status line. `claude/statusline.sh` and its `~/.claude/statusline.sh` symlink were removed 2026-09-01: `statusLine` is an entwurf-owned key (`meta-bridge-statusline.sh`), the repo copy was unreferenced once that key left the fragments, and a stale script sitting on the path entwurf had moved off is how the last drift bomb was built. Do not re-add it — open the entwurf repo to change how the status line renders.

The same ownership split applies to Copilot CLI: `run.sh setup` links only `~/.copilot/skills` (directory symlink to SSOT). `~/.copilot/settings.json`, the birth plugin marketplace unit, and statusLine stay with entwurf (`install-copilot-bridge` / `install-copilot-statusline`). Do not symlink Copilot settings from this repo.

`settings.json` was linked from here until 2026-08-13. It caused a silent regression loop: every `setup:links` pushed the live file — carrying entwurf's exact permission grants and statusLine — aside as `.bak.YYYYMMDD` and replaced it with the repo copy, so agy lost its entwurf wiring until the next `install-agy-*` run (observed twice each on thinkpad and oracle). agy also replaces the file rather than following a symlink when it saves settings, so the link never survived anyway. Skills stay ours; settings and MCP do not.

Because Antigravity and Codex do not expose the same repo-managed custom command-file surface as pi / Claude Code, selected high-value commands can also be translated into thin wrapper skills (current prototypes: `skills/command-recall/`, `skills/command-glgimage/`). `command-glgimage` uses Codex's built-in `image_gen` via an existing ChatGPT login, independent of the calling harness. There is no Gemini REST helper, Pi-native image generation tool, or metered fallback. GLGMAN world anchoring is an explicit mode, not a restriction on general image generation.
