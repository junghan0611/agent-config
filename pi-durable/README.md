# pi-durable — native env/hide, background-bash and review reference

**접점은 entwurf, 집의 정책은 agent-config.** `--native-module`과 native BG 배지를 소비하는 env-first 레퍼런스 구현이다. 현행 runtime/SDK 공급 계약은 [Entwurf의 native durable 설치 안내](https://github.com/junghan0611/entwurf/blob/v2026.10.27-herdr.0.45.0/README.md#native-durable-pi-durable)가 소유한다 — 2026-10-27 읽은 source는 **0.45.0 / Pi SDK 1.4.0**이다. 이 집은 버전을 pin하거나 runtime/SDK를 설치하지 않는다. durable을 한 번 만들고 같은 대화를 계속 다시 여는 사용을 위한 것으로, 두 번째 하네스나 Pi 확장 호환층이 아니다. 공급 계약·날짜 붙은 소비자 검사·이미 실행 중인 loaded runtime의 인증은 서로 다르다.

## Current conversation recall (default aggregate)

Entwurf 0.85.0 supplies `entwurf_recall` directly, with no recall flag. Keep using `index.mjs` for env, background Bash and review; the temporary consumer recall and `with-recall.mjs` are retired. On an older host that still needs the trial, keep its pre-handoff checkout and launch path until upgrading that host. [Historical trial](RECALL-TRIAL.md).

## Launch and lifetime

Prerequisite for the env + background aggregate `index.mjs`: an Entwurf durable installation meeting the supplier's [current native setup contract](https://github.com/junghan0611/entwurf/blob/v2026.10.27-herdr.0.45.0/docs/setup-clean-host.md#2b-optional-native-durable-pi-durable). The source read on 2026-10-27 supplies nine exact Pi **1.4.0** SDK members; version selection, coherence and installation belong to Entwurf, not a second pin in this consumer. The tools return native `ToolExecutionResult.output`, with no `content` fallback. Entwurf owns the emitted app carrier, native footer and loader; agent-config installs none of them. Upgrading ordinary Pi alone does not supply this durable app. The old fixed-XDG source-runtime route has no fallback.

**Historical checkpoint — 2026-10-14:** Entwurf **0.36.0** was the then-published release on the exact Pi **1.2.0** SDK set. The `output` model channel introduced in 1.2 required this consumer's 2026-10-13 repair, and API-0 **44/44, skip0** was measured against the 0.36.0 checkout on 10-14. The earlier 1.1 set read `content`; that old receipt is not a test of today's `output` consumer on 1.1. `env.mjs` alone returns no tool results and had a separate 0.32.0+ contract. These are dated observations, not today's supply requirement or retroactive 1.4 results.

From the repository that will own the conversation:

```bash
# Create once. Thinking effort is the :high model suffix, not a separate flag.
entwurf pi-durable --provider openai-codex --model gpt-6.1-sol:high \
	--width task-wide --native-module "$HOME/repos/gh/agent-config/pi-durable/index.mjs"

# Reopen the newest saved conversation for this cwd; reattach env + the background task definition.
entwurf pi-durable --continue \
	--native-module "$HOME/repos/gh/agent-config/pi-durable/index.mjs"
```

`--continue` is **not** a garden-id selector. Return to the same project directory; it selects that cwd's newest session and reopens the saved model. Provider, model, width, and bootstrap inputs are fresh-only and are rejected with `--continue`; `--native-module` is allowed on both paths. This module is not remembered in the session or auto-discovered. The [shell helpers](../docs/setup.md#shell-aliases-bashrclocal) (`pdt` medium / `pds` high / `pdc` reopen) keep the one path in the shell; `run.sh setup` does not install them or alter shell configuration. Native-module propagation through `entwurf_fresh_call` is out of scope (Entwurf's fresh launch attaches no module).

## Interface and initialization

| File/export | Contract |
|---|---|
| `index.mjs` default | The documented aggregate for `--native-module` and the GLG-authorized `pdc` reopen: imports `env.mjs` **first**, then merges env, background-bash and review into `{ name: "agent-config", tools, sections, hooks, wraps, tasks }`; no automatic runtime reload |
| `review.mjs` default | `{ name: "agent-config-review", tools: [review] }`; explicit review preparation in the current conversation, no import-time IO, model call or lifecycle action. Included in `index.mjs`; standalone use omits env/BG |
| `background-bash.mjs` default | `{ name: "agent-config-background-bash", tools: [bash_background, bash_background_check], tasks: [agent-config.bash-background] }`; plain objects, no SDK import, nothing done at import |
| `env.mjs` default | Native extension object `{ name: "agent-config-env" }`; no hooks or SDK imports. Still usable alone, env-only |
| `env.mjs` top level | Delete hidden inherited keys, read the home file, inject eligible absent keys |
| `env.mjs` named `summary` | File path, read boolean, key-name arrays `hidden`, `injected`, `kept`, `skipped`; never values; nothing printed |
| `dotenv.mjs` `parseDotenv(text, home)` | Assignment extractor returning `Map<string, string>`; does not execute shell code |

Entwurf imports and awaits this ordinary ESM **before importing the TUI/runtime**. Pi's durable runtime creates its provider runtime before installing extension objects, so env preparation must happen during ESM evaluation, not in a hook. Entwurf installs the default object after its own contact and guards cwd and identity across initialization. Its module ingress is trusted operator code, **not a sandbox**.

### Input provenance for shared memory (2026-10-15)

Consumer native modules must tag every non-TUI input they submit to a conversation/root with an explicit, namespaced `requestId`; reserve requestId-less input submissions for the TUI path. This module's reports use `bash-background-report:<taskId>`. When adding an input producer, document its prefix and coordinate its origin classification with Andenken's `REQUEST_ORIGINS`; an unknown prefix must remain unknown, not become GLG speech. This is a consumer rule, not a new Entwurf feature or an SDK-enforced authorship guarantee. Andenken's current human label is inferred from inspected input paths; a future untagged module would invalidate that inference.

### Optional explicit directory/filter ingress

Entwurf 0.34.0 also supports `--native-module-dir /absolute/directory`, exclusive with `--native-module`. It reads only that operator-named directory's top-level `*.extension.mjs`, byte-order sorted; helpers/nonmatching files and subdirectories are not discovered recursively. Duplicate extension/tool names and realpath targets are refused. This is not ambient/default/env/settings/watch loading, and trusted ESM initialization does not roll back earlier import side effects on failure.

Our existing `index.mjs`, `env.mjs`, `dotenv.mjs` and `background-bash.mjs` deliberately do not match that suffix. Do not replace the file flag with this repository directory and expect it to load. Directory adoption needs explicit opt-in exports, e.g. a `00-agent-config.extension.mjs` re-export of `index.mjs`; it is optional, not a workaround or an automatic setup step. The documented `pdc` uses the supported aggregate-file route.

## Native review — explicit preparation, then the current model reviews

The native `review` tool ports the rubric and target workflow of [`pi-extensions/review.ts`](../pi-extensions/review.ts), not its classic ExtensionAPI/UI/session machinery. It returns instructions through native `output`; **it has not inspected the diff or produced a verdict**. The calling model then uses existing read/bash tools and writes the review in the same conversation. It is not an independent reviewer, another model turn outside the ordinary tool loop, or a fix runner.

After an operator-chosen launch/reopen with `index.mjs`, ask in ordinary conversation, for example: **“review 도구로 mode=branch, ref=main을 검토해줘. 수정은 하지 마.”** Exact tool inputs:

| Input | Scope |
|---|---|
| `review {"mode":"uncommitted"}` | Staged, unstaged **and untracked** changes; an empty tracked diff is not a clean-review receipt |
| `review {"mode":"branch","ref":"main"}` | Resolve exactly the supplied local reference, then its merge base with HEAD; include local changes/untracked files. No upstream substitution, fetch or checkout |
| `review {"mode":"commit","ref":"HEAD~1"}` | Pin one commit; exclude subsequent working-tree changes; inspect parents explicitly for a merge commit |
| `review {"mode":"folder","paths":["src","space name/file.ts"]}` | Explicit snapshot paths, including spaces, not globs; no Git prerequisite. Existing defects in these paths may be reported, unlike diff review |
| Add `"extra":"focus on back pressure"` to any input | This invocation's user-requested focus; no shared/persisted instruction setting |

**Not a registered `/review` slash command.** Read on 2026-11-02 in Pi durable1.4 `dist/harness/types.d.ts:309–318`: native extensions expose tools/sections/hooks/wraps/tasks, not classic command registration. Entwurf's inspected `tui.ts:750–765` submits text other than its built-in commands to the conversation. `/review …` may therefore reach the model as ordinary text, but this module does not parse it or guarantee dispatch. Use the explicit tool request above. No classic shim or Entwurf command/router change is added.

Safety and retained principles:

- Only prepare a review when explicitly requested; ask for an unclear target instead of selecting one automatically. The tool description/rubric are instructions, **not a permission mechanism or sandbox**. Other enabled tools remain enabled.
- Keep provable, actionable introduced defects; codebase-appropriate rigor; diff-overlapping short locations; strict fail-fast error-handling scrutiny. Non-blocking human migration/dependency/auth/compatibility/destructive-action callouts stay at the end and do not alone worsen the verdict.
- [`review-rubric.mjs`](review-rubric.mjs) mirrors the complete original rubric. The parity test compares its evaluated string with the classic source; future changes must deliberately keep them aligned. The classic extension's source/installation is unchanged.
- Read `REVIEW_GUIDELINES.md` only beside the nearest ancestor `.pi` directory, as in the original. Missing guidelines there stop lookup. Read through the call's native environment, bounded to32KiB; permission/IO/invalid UTF-8/oversize failures propagate rather than silently omitting rules. No custom rule is promoted above system/developer instructions.
- Git metadata uses argv arrays in the conversation's native environment, not process cwd or shell interpolation. A failed ref/merge-base/read is a visible preparation failure, never a clean verdict. References are resolved, not frozen worktrees: later changes and incomplete inspection must be reported as coverage limitations.
- No PR mode/checkout, 10-pass fix loop, automatic reviewer/subagent, branch/fork/reset, session state/widget, summary/return, `/end-review`, shared settings, input submission or requestId producer. There is no active review session to end. Stop after the report; fixing needs a separate explicit request.
- `replay: "unsafe"`: do not silently rerun an interrupted preparation against potentially changed refs/files. It returns `details.prepared`, not “review complete”.

The existing aggregate path is unchanged and must be attached on every reopen. Editing this source **does not add the tool to an already-running citizen**. Runtime installation, SDK/profile/auth/settings/shell changes, lifecycle/restart and live-model qualification are separate operator decisions. See the dated verification receipt below; native low-level/faux dispatch is not autonomous model selection or review-quality evidence.

## Environment policy

- Read **only** `~/.env.local`, never a project's file. No Bash `source`, `eval`, command substitution, branch evaluation, or new shell parser.
- Existing process keys win, including deliberate empty strings. File duplicates resolve in file order, last assignment wins.
- Never inject `HOME`, `PI_SESSION_ID`, `PI_CODING_AGENT_DIR`, or any `ENTWURF_*` identity carrier. Do not change cwd.
- Remove inherited `OPENROUTER_API_KEY`, `HF_TOKEN`, `GROQ_API_KEY`, `GEMINI_API_KEY`; never re-inject them from the file. This suppresses their automatic model-provider discovery, not skill capability. Skills needing them continue reading the home file directly.
- Missing file (`ENOENT`) is a normal read no-op **after hiding inherited keys**. Other read failures propagate; Entwurf reports `native-module-import-failed`. File content itself is not a parse-failure surface.
- Children inheriting this process's environment inherit the hiding. A child that explicitly reads/sources the home file can obtain the keys again. This module does not set or remove `BASH_ENV`; it is not a credential sandbox.

### Pi-compatible reading, not shell interpretation

Values follow the live `pi-extensions/env-loader.ts` parser: trim lines; skip blanks/comments/nonassignments; strip literal leading `export `; split at the first `=`; trim key/value; remove matching outer quotes; replace literal `$HOME` globally and expand leading `~/`; keep everything else literal, including `$OTHER`, inline `#` text, and unmatched quotes. The one deliberate parser difference is skipping nonidentifier keys (`[A-Za-z_][A-Za-z0-9_]*`).

A `case` or `if` is **not evaluated**. Assignments inside all branches are extracted in file order; later duplicates win. This reproduces Pi's reading policy, not correct host-specific routing. Every individual operational injection and branch-selection result remains unverified.

## Background bash — start, keep working, be woken once

**Native supply landed in Entwurf 0.34.0.** `index.mjs` adds the tools below while retaining env initialization first; Entwurf supplies the mandatory persistent badge. GLG authorized the local `pdc` function to attach this aggregate on 2026-10-09. No automatic session restart, runtime installation or other live-helper rewrite is performed. To opt out of the background tools, explicitly name `env.mjs` instead.

Every reopen must attach the same aggregate/task definition. A session opened with `env.mjs` alone cannot execute this task's phases; previously created work can remain pending until its definition is installed again.

The stock durable app does not itself supply these consumer tool names; the Pi extension `pi-extensions/background-bash.ts` cannot load there (ExtensionAPI factory, `setStatus`, `sendMessage`). `background-bash.mjs` gives the model the same two tool names on native primitives only: a durable task, its commits, and the owning conversation's inbox. There is no manager, watcher, queue, or ExtensionAPI layer. Both tools return `{ output, details }`, using the native `output` model channel introduced in SDK 1.2. The report keeps the input draft's own `content` field.

| Tool | Contract |
|---|---|
| `bash_background { command, description?, cwd?, timeout? }` | Refuses a missing `cwd` and a `timeout` outside (0, 2147483] seconds (Node's timer range; past it a timer fires at once). In ONE commit: counts live tasks of this kind session-wide (cap **5**, refused with nothing created) and creates the task `{ ownership: conversation, background: true }`. Returns at once with `#id` and log path. `replay: "unsafe"` |
| `bash_background_check { id?, kill?, lines? }` | `lines` ≥ 1. No id: the 20 newest tasks. `id`: status + output tail (held in memory while running, from the result once ended). `kill`: terminates the process group **this app spawned and still holds** (SIGTERM, SIGKILL after 5 s; the report follows once the group is gone); an ended task, an interrupted one, or one this app holds no process for is named and nothing is signalled. A pgid recorded by an earlier run is never signalled |

The task `agent-config.bash-background` and its crash boundaries:

| Phase | Does | If the durable process dies here |
|---|---|---|
| `launch` | commits `{phase: "started"}` (the execution intent) **then** spawns `bash -c` detached; memo `pgid`; waits until the child has exited **and its stdout/stderr have closed** (timeout / kill / the invocation signal terminate the group first, joined); commits `{phase: "report", result}`; then writes the log's result mark | before the intent: nothing ran, it runs once on reopen. after it: `started` |
| `started` | reached only by recovery; **never spawns**; result `interrupted`, with the pgid if one was recorded | — |
| `report` | submits `[background task result] bash_background #id · status: … · automated report, not from the user` to the owning conversation, `whenBusy: "followUp"`, `requestId: bash-background-report:<id>`; then terminal | the same requestId returns the first submission: one report |
| `abort` | host abort mark only (`abort({ background: true })`): terminal aborted, **no report** | — |

- The Esc of an ordinary abort does not reach background work; the report then wakes the model. A report that arrives while the conversation is busy waits in its inbox as a follow-up. Esc while it waits there withdraws it with other queued input; the task's result stays readable through `bash_background_check`.
- A same-group descendant that still holds stdout/stderr keeps the task live (in the native graph) and its late output in the result. A descendant that detached its stdio is not followed once the leader has exited.
- Termination — stop, timeout, `abort({ background: true })`, closing the app — is one joined sequence per owned child: SIGTERM, SIGKILL after 5 s, then up to 2 s more for the group to be observed gone (`termination: terminated | killed | survived` in the result). Its timers are ref'ed, so a closing app waits for that bounded sequence instead of exiting before the SIGKILL (Harness close measured at ~5 s with a TERM-ignoring descendant). The bound is on the **wait**, not a guarantee of termination: a group still present after it is `survived` — the report header says `end unconfirmed`, a WARNING tells the model to check the system for that process group, and the log gets **no** result mark, so it is never pruned. Waiting for the child's stdio to close is a separate wait with no bound: a process that survives SIGKILL (uninterruptible sleep, for one) and holds the output keeps the task live, and nothing here can force it.
- Closing the app: the group is terminated, the closing Harness refuses the result commit, and the reopen reports `interrupted`. An orphan of a hard crash is reported, not killed: a pgid recorded by an earlier run is never signalled.
- `interrupted` is uncertainty, not failure: without a recorded pgid the command may never have started; with one it may have run partly, finished, or still be running. **An arbitrary shell command is not replay-safe**; this only guarantees recovery never runs it again.
- Bounds: report tail 120 lines and 12 000 UTF-8 bytes **including** the `<truncated>` marker, cut on a character boundary then at the next line start (a U+FFFD the command printed stays); ANSI stripped with the same expression as the Pi extension (compared by a test). The log `~/.pi/durable-background/<ms>-<rand>.log` — header line, output, and the two closing lines (dropped bytes, process end) — is at most 16 MiB as a whole file.
- Retention: `<log>.result` is written only **after** the result is durably committed, and not for a `survived` termination. A log is pruned after 7 days only by its result mark's age; a running command's log (in any session sharing the directory) and an interrupted one have no mark and stay. The log's closing `process ended` line is information, never retention authority — a command can print anything.
- The log is a disk boundary: a write failure (full disk, removed directory) stops the writing and is named in the result and the report — never thrown out of the child's event handler, never dropped silently.
- The environment is the process's own after `env.mjs` (spawned with `process.env`), the shell `/bin/bash` or `bash` on PATH.

### Persistent native BG badge — Entwurf owns the UI

Entwurf 0.34.0 observes the live task graph for the app's lifetime, independently of `/tasks` visibility. A protected dock status row displays `⏳ n tasks`; at small heights it wins over editor/details, and at widths too narrow for the glyph it uses an ASCII active marker. The count is kind-agnostic live native background tasks, including pending/waiting/completing/aborting — **not** a ledger or a promise that all OS processes ended successfully. Terminal `interrupted`/`survived` warnings remain in the consumer report rather than the count.

The installed consumer fixture measured hidden-panel visibility at 100×30, 28×6 and 12×2. Other tiny-layout receipts belong to the supplier, not this fixture. agent-config writes no terminal renderer and has no classic ExtensionAPI shim. A general extension-defined native footer-content API is outside this first bundle, not forbidden forever.

## Verification and the real-file incident

```bash
# Full API-0 suite: env units + bootstrap seams + offline real ModelRuntime + background-bash on the
# checkout's durable SDK (faux model, MemoryStorage / temp SQLite, SIGKILL crash windows).
./run.sh test:pi-durable          # old name test:pi-durable-env runs the same

# Unit-only, without an Entwurf checkout.
node --test pi-durable/tests/env.test.mjs

# Full suite against another already-built Entwurf checkout (no install/build here).
AGENT_CONFIG_ENTWURF_DIR=/absolute/path/to/entwurf ./run.sh test:pi-durable-env
```

The full suite requires a built Entwurf checkout (default `~/repos/gh/entwurf`); absence fails by name, `entwurf-checkout-missing`, with exit 1 — never a successful skip. It uses synthetic HOME/env values, an offline real `ModelRuntime`, and stubbed bootstrap storage/contact seams. It opens only test-owned conversations and uses no live operator bridge or vendor model call; the faux scenarios do run scripted SDK model rounds.

**Measured 2026-10-08:** 15/15 tests passed; intentionally missing checkout exited 1. A comparator extracts the current Pi parser from source and checks the same synthetic corpus rather than comparing two copied implementations. The first strict parser passed synthetic tests but refused the real home file's shell `case` line on restart. Returning to Pi-compatible reading repaired that launch; no shell interpreter was added.

**Measured 2026-10-08 (background-bash, oracle) — first bundle:** implementer runs of `./run.sh test:pi-durable` were 37/37 twice, then 38/38 once after the log-failure case was added (the reviewer's independent 38/38 is the reviewer's receipt, not this one). All against Entwurf checkout `fea9b3d` (package 0.33.0, durable SDK **1.1.0** — on oracle `entwurf` on PATH is that checkout; the released 0.32.0 / 1.0.4 set was not exercised). Cases: immediate start with the conversation idle and the task in the native graph; one report waking the faux model, idle and busy (queued follow-up) paths; exit 3, timeout escalating to SIGKILL past an ignored SIGTERM, refused spawn, missing cwd; stop and its refusals; cap 5; ordinary abort vs `abort({ background: true })`; close then two reopens (one `interrupted`, no re-run); pending-before-close runs once; 17 MB output capped; the log directory removed mid-run named in the report. SIGKILL of the durable process at four points — after the intent, after the spawn before the pgid memo, while running, after the report admission before the terminal commit — each gave exactly one report and no second execution (a marker file counts executions).

**Measured 2026-10-08 — amendment after review** (B1 settle at exit lost late output; B2 an unref'ed SIGKILL let a TERM-ignoring descendant outlive a closing app; D1 a genuine interrupted log was pruned on its pre-commit end line; D2 the UTF-8 tail cut mid-rune; the index-shape unit evaluated `env.mjs` against the real HOME): **43/43 three times** — twice under `env -i` with a synthetic outer HOME and an explicit `AGENT_CONFIG_ENTWURF_DIR` (the outer HOME stayed empty; the second run on the final file state), once through the normal entry. Without the explicit checkout a synthetic HOME fails both prerequisites by name. New regressions: late output of a same-group descendant (task still in the graph after the leader exited; tail and log carry it); stop of a TERM-ignoring `/dev/null` descendant reports only after SIGKILL took the group; a separate app process that closes and exits naturally leaves no descendant (close joined ~5 s); a real close → reopen `interrupted` log and a hard-crash log both survive aging while a real completed one is pruned; printed end-line text cannot authorize pruning; every UTF-8 cut position for 2/3/4-byte characters within the byte bound, marker included; whole log file ≤ 16 MiB; timeout and `lines` bounds. A missing checkout still fails `background.test.mjs` by name, with only its units passing (four then; five after the follow-up below).

**Follow-up in the same bundle (reviewer's contract gap):** `survived` was recorded but not reported. The report now carries `end unconfirmed` and a WARNING with the process group, and such a log gets no result mark — fixed by a synthetic-result unit (killed / timedOut × survived; terminated / killed / none) for the report text and `markEligible`; no group that survives SIGKILL was provoked. **At that API-0 checkpoint, not measured:** the durable TUI, vendor tool selection, live operator launch with `index.mjs`, or any SDK but 1.1.0. The later 0.34.0 installed fixture below adds scoped TUI/tool-dispatch evidence; it does not rewrite this earlier receipt.

A separate, value-free read-only import of the actual home file succeeded without changing identity, cwd, or file metadata. GLG then reopened garden `20261007T104525-12d0ca` with `--continue --native-module`: native argv, previous dialogue continuity, and all four hidden keys absent from the bash child were observed. **That is not proof of the bridge child's full environment, operational branch routing, crash survival, or exactly-once delivery.** Historical failures, repairs, mutation receipts, and exact evidence scopes: [PI-DURABLE.md](../PI-DURABLE.md).

### 2026-10-09 installed consumer and published bytes

- Supplier Opus measured one owned temporary 0.34.0 installation: hash-matched copies of the unchanged four consumer files; env first, then the installed SDK's **real ModelRuntime factory/public faux provider** test-only seam. No Harness/task graph/TUI/tool executor was replaced.
- Actual SDK `bash_background`/`bash_background_check`, native kind/background flag and parent idle; `/tasks` hidden while the badge remained visible, including 12×2. Completion produced one automated report and faux continuation. Normal close plus two same-id reopens produced `interrupted`, one stable report, marker unchanged — no arbitrary shell replay.
- There were **8 scripted faux rounds**, vendor model calls/billing0 by construction, not network sniffing or zero synthetic token counters. This is not vendor autonomous selection or GLG physical-TTY evidence; the latter was owner-deferred for this cut.
- This coordinator read the preserved screens, seam, allowlist and reports, checked all four original/copy hashes and marker counts. SQL report-id uniqueness and process cleanup are supplier measurements inherited through its coordinator, not a second probe here.
- Temporary candidate tgz `2a1cd9e1…` is **not** final M3. Final accepted/published tgz SHA256 is `e9d995ff3858ffca40fa12b4fce2a6db3802da3ee27c7b233142fc4c71f23450`, 13,576,954 bytes. This coordinator independently matched the preserved registry download to M3, and M3 runtime/TUI/bootstrap/resolver bytes to the actual P6 installation. Registry publication/latest0.34.0 and separate U3 installed smoke are supplier-coordinator receipts.
- The prior **14/14 focused + 2/2 missing-checkout** consumer review is separate evidence. No new whole consumer suite is implied by those numbers or this installed fixture. [Public supplier handoff](https://github.com/junghan0611/entwurf/issues/134#issuecomment-6071983472); full chronology: [PI-DURABLE.md](../PI-DURABLE.md).

Source contract: [Entwurf #130](https://github.com/junghan0611/entwurf/issues/130), [#134 published handoff](https://github.com/junghan0611/entwurf/issues/134#issuecomment-6071983472), [`docs/durable-native-support.md`](https://github.com/junghan0611/entwurf/blob/v0.34.0/docs/durable-native-support.md), and `pi/pi-durable/{bootstrap.mjs,overlay/upstream-pin.json,carrier/runtime.js,carrier/tui.js}` at `v0.34.0` (`ca1cded3554ba6e58a8991637a4d3c276e83288f`). Classic `pi-extensions/` remains unchanged and still belongs to ordinary Pi.

### 2026-10-12 — current 0.35.0 supply, not a new runtime implementation

- Read the [core0.35.0 publication checkpoint](https://github.com/junghan0611/entwurf/releases/tag/v0.35.0) at `48dcc9a` and the separate [Herdr plugin snapshot](https://github.com/junghan0611/entwurf/releases/tag/v2026.10.12-herdr.0.35.0) at `4c5455b`. Direct registry metadata reports latest0.35.0; its archive is 11,083,782 bytes, SHA256 `82ae9ab99b799c987fe0dac4bb76fc406afe42088a128a131af4d69a97592e71`. Recomputed sha512 matches both registry integrity and the plugin's npm lock.
- Direct archive comparison: runtime/TUI/bootstrap/resolver **4/4 byte-equal** to the 0.34.0 source tag and current supplier checkout; all nine declared SDK members remain exact1.1.0. Our four consumer sources retain the P6 hashes. This is source/supply binding, not another installed-0.35 TUI/vendor/recovery run; the dated API-0 and installed receipts above keep their original scope.
- Actual operator reopen on10-09: GLG reported restart; this durable session exposed both BG tools and `bash_background_check {}` returned `No background tasks.` Consumer code/docs were committed in `1db8b76`; the closing handoff is `16e323d`. This confirms loading/query, not a new physical badge or background-process test.
- The renewed Herdr GIF shows **ordinary Pi ↔ native Claude Code**, not this consumer. The plugin still activates only those two; it neither wires nor fresh-opens durable. Direct tmux fresh-call gets no consumer native-module propagation; `pdc` remains a local same-cwd reopen. Source-switch deactivate/reinstall is an explicit owner operation, not an automatic update here.
- [GLG's public use account](https://wikidocs.net/blog/@junghanacs/33151/): giving the screwdriver to durable feels more comfortable, but memory quality is not evaluated. Long-lived conversation continuity, shared semantic retrieval and useful judgment are separate claims; no recall/speed benchmark follows from that comfort.
- The core release's whole940 qualification BODY and native Codex LIVE were explicitly deferred for this cut. Four-floor CI/artifact evidence and the plugin's successful install journey/automatic BODY SKIP are supplier-publication receipts, not whole qualification PASS or a standing waiver. No new install, model experiment, live DB read or helper rewrite is performed in this documentation alignment.

### 2026-10-13 — SDK 1.2: background tool text rides `output`, 1.2-only

- Contract, read in pi-durable 1.2.0: `dist/harness/types.d.ts:106` defines `ToolExecutionResult.output` as the model channel. It is optional. `dist/harness/tool.js:395` `finalResult` falls back to the text retained through `api.output()`. These tools retain none, so a result carrying only `content` reached the model as `[]`.
- Change: `background-bash.mjs` `text()` returns `output`. The report submission keeps the `{ type: "input", content }` input draft unchanged. The test-only `hold` tool follows. The ingress stub gains `onFailed`, matching Entwurf's own native-module test after its uncommitted bootstrap began handing `onFailed` to the contact. That stub is test-seam alignment only, not evidence for the terminal path, which Entwurf owns. No dual ABI and no `content` fallback.
- Measured, API-0: synthetic HOME/TMPDIR under `env -i`, against Entwurf checkout `d8cfc21` **plus its uncommitted #141 working tree**, with the SDK at 9/9 1.2.0. The files are those of `./run.sh test:pi-durable`.
  - Before the change, on 1.2 with the old `content`: 29/44. 11 background scenarios saw an empty tool result, e.g. `background.test.mjs:191` got `''` for `/^Started background task #\d+\./`. 4 ingress cases failed with `the root admission handed to attach has no onFailed function`.
  - After the change: 44/44.
- Not measured: `output` under the 1.1.0 set, a vendor model turn, the TUI. Scoped post-restart BG text and garden dialogue were observed after GLG's manual restart; see [PI-DURABLE.md](../PI-DURABLE.md) 2026-10-13. This is not ordinary-Pi/native-Codex LIVE.

### 2026-10-14 — Entwurf 0.36.0 publishes the 1.2.0 set

- Read: tag `v0.36.0` = `daf8cab`, GitHub Release published 2026-10-13T21:22:35Z, the `ci` workflow on that commit `success`. npm latest is 0.36.0 (integrity `sha512-3aPk69Rm…244UwQ==`) and declares all nine `@earendil-works/*` members at exact 1.2.0. Its release notes state the same rule this module follows: `output` is the model channel and `content` is not read.
- Measured, API-0: the `./run.sh test:pi-durable` files under `env -i` with synthetic HOME/TMPDIR, against the clean Entwurf checkout `9f33dd1` (`v0.36.0-1`; that one later commit touches only Herdr files) — **44/44**, skip 0. The test stub's `onFailed` now matches released `pi/pi-durable/bootstrap.mjs:347`.
- Not done: an installed-npm 0.36.0 run (this host's `entwurf` still resolves to the checkout), a vendor model turn, the TUI, a restart. The release's own whole qualification and native-Codex scope are its receipts, not rerun here.

### 2026-10-27 — current supplier contract and a separate API-0 receipt

- Supplier source read: core `v0.45.0` (`191e425`) and the separate `v2026.10.27-herdr.0.45.0` snapshot (`c9b3c4b`) supply the Pi1.4 SDK set. The 0.45 milestone centralizes extracted agent guidance in `ENTWURF.json`; it does not introduce a new tool, permission or routing algorithm. Aligning this README's old current-supply wording is consumer documentation drift repair, not a new 0.45 capability or a runtime upgrade here.
- New scoped measurement: `./run.sh test:pi-durable` against that already-built checkout and its Pi1.4 SDK passed **44/44, skip0** with synthetic HOME, faux models, test-owned storage and child processes. This is a fresh source-checkout API-0 regression; the 0.36/1.2 and earlier 1.1 receipts above are unchanged history.
- Not measured here: every running host's acquisition source/loaded bytes, an installed-npm 0.45 consumer run, a live operator-TTY/vendor-model scenario, or the whole 1.4 runtime/SDK acceptance surface. This scoped regression does not certify those axes. No runtime/SDK install, configuration edit or operator restart was performed.

### 2026-11-02 — native review preparation and consumer regression

- Implemented `review.mjs`/`review-rubric.mjs` and included their one native tool in the env-first/BG aggregate. Classic `pi-extensions/review.ts` remains byte-unchanged (SHA256 `41667afb67685c8ec5a113825b7302be5702a33470e15e2048ac87da1eb0e3d7`); the new parity test compares the complete evaluated rubric, not selected phrases alone.
- Measured on oracle against the already-built Entwurf checkout `46c7c77` **plus its then-uncommitted #157 working tree**, installed durable/ai1.4.0: `./run.sh test:pi-durable` **74/74, fail0, skip0**, BG4059 exit0 (~35s). This is source-checkout API-0 evidence, not a clean/frozen supplier release certification. The review-only suite is30/30; its real native Harness/SQLite/faux scenario exercises eight preparation/error calls and same-conversation reopen, with unchanged fixture worktree. The model does not perform a substantive code review in that script.
- Preserved failures: initial BG3992 was67/71 with four ingress failures; BG4026, started before the repair, repeated the same four. Their stub `open` returned a nonexistent native directory; the current real contact correctly refused `native-directory-invalid`. The consumer fixture now creates its test-owned directory, without bypassing the contact. Focused ingress6/6 and final74/74 passed afterwards. Env/BG/crash tests retain their existing native behavior.
- Final source manifest matched after the suite; `review.mjs` SHA256 `dcc17217be5ea4a71b43ac8c53599c76e8af788f6c68a95d24a7510a61ee1f0f`. Local ignored receipts: `.agent-reports/20261102-durable-review/{full-suite,final-suite,repaired-suite}.log` and `repaired-source.sha256`.
- At the API-0 checkpoint, not measured: live operator loading, vendor autonomous tool selection, review quality/independence, TUI review UX or end-to-end operational lifecycle. No vendor model call, SDK/runtime install, auth/profile/PATH/shell change, Entwurf source edit or operator restart was performed by this agent.
- Subsequent operator check in this conversation: GLG reported a restart; the active tool schema then exposed native `review`. GLG entered `/review`, the assistant asked for an explicit target, and GLG accepted that test and requested commit/push. This confirms post-restart tool exposure and the clarification exchange, **not an executed review tool call, findings quality or native slash-command registration**. No additional test model/sibling was launched.

### 2026-12-23 — test driver moved to the SDK watch API, against installed npm 0.81.0

- The SDK removed `Harness.taskGraph()` and `Conversation.viewState()`; `tests/driver.mjs` still called them, so 19 of 74 tests failed identically on Entwurf 0.80.0 (SDK 1.10.0) and 0.81.0 (SDK 1.11.0). The driver now reads `watchTaskGraph()` / `watch()` once and stops the watch. Two assertions follow the current SDK output: a graph node exposes `phase`, and argument errors say `expected` instead of `must be`. The shipped modules are unchanged.
- Measured on cyborg against the installed npm package: `AGENT_CONFIG_ENTWURF_DIR=~/.local/lib/node_modules/@junghanacs/entwurf ./run.sh test:pi-durable` — **74/74, skip 0**, faux model and synthetic HOME. The updated driver was not run on 1.10.0 or older SDKs.
- Not measured: an operating durable session reopened on 1.11.0, a vendor model turn, the TUI.

### 2027-01-01 — installed npm 0.85.0 on cyborg, after the recall handoff

- Cyborg moved from npm 0.82.0 to 0.85.0. The Pi SDK set stays at 1.12.0, so no session data moves to a newer SDK. `entwurf setup` against an empty scratch directory was green (Copilot absent, skipped), and the meta-bridge, Pi, agy and Codex doctors exited 0.
- Measured with the aggregate at `9bd3ee0`: `AGENT_CONFIG_ENTWURF_DIR=~/.local/lib/node_modules/@junghanacs/entwurf ./run.sh test:pi-durable` — **74/74, skip 0**, faux model and synthetic HOME. The ingress cases see one `entwurf_recall` and no `durable_recall`.
- Measured after the Cyborg coordinator reopened on 0.85.0 with `index.mjs`: the live tool list exposed `entwurf_recall` and `codemode`, not `durable_recall`. A literal search and entry read recovered an earlier user message from the same conversation. A read-only Code Mode shell probe returned separate `output` and numeric `exitCode` fields on a nonzero exit.
- Not measured by these probes: recall initiation without prompting, performance, or TUI interaction.
