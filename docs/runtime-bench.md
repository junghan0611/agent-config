# Agent runtime bench

Moved from the root README at `f05f103` (2026-10-30) without rewriting; only links and positional words were adjusted for the new location. The front door is [README.md](../README.md).

## The bench is self-sufficient

A proving ground that can only install what it already believes in is not a proving ground. This repo's `run.sh` stands up, pins, and tears down the things it evaluates **on its own** — including whole agent runtimes that compete with the stack it currently runs. Nothing about that path routes through entwurf, pi, or any harness under test.

That self-sufficiency is what lets the subject matter widen. The bench started at "does this skill load in five harnesses"; it now asks whether a runtime that writes its own skills beats a human-authored set, whether one sibling with an internal team costs the operator fewer inspection points than three visible ones, and — on the arm being built here rather than installed — whether a Lisp workspace can stand up an RLM loop that a Python REPL currently carries. See [§ Agent Runtime Bench](#agent-runtime-bench). The rule that makes those answers worth anything is boring and strict: **the subject is version-pinned and installed small**, so a re-run means the same thing twice.

## Oracle workbench: separate houses on a native OpenClaw gateway

**Working question:** Can Dot, Grokbot, and Muse keep distinct behavior and state on one gateway without a runtime fork? Hermes is a comparison runtime, not a migration target. Keep the Oracle deployment baseline and rollback procedure with the gateway owner; this workbench records comparison evidence and acceptance checks, not live configuration.

1. **Pin the upgrade boundary.** Record the running gateway version, service entrypoint and state root separately from the package on disk. Identify the last known-good code/config/state combination before testing the next release. Treat a Docker-to-native migration and a routine version upgrade as distinct changes.
2. **Test two houses before generalizing.** For the same harmless input, verify the resolved agent and session, workspace-local instructions and skills, and return channel independently. Check a scheduled turn as well as a chat turn. Include a negative case: a house cannot read another house's private state through tools or reply on its route. Routing separation alone is not a filesystem or tool permission boundary.
3. **Compare memory and learned procedures.** On Hermes, trace what is written after a turn and what is loaded on a later turn. On OpenClaw, separate house-local notes and memory from deliberately shared skills; treat cross-house sharing as an explicit change, not a byproduct of a shared gateway.
4. **Promote evidence, not templates.** Workspace packs and dashboards can suggest configuration and observability patterns. Do not install them into Oracle to judge them. Add a dashboard observation only when the pinned source or a scoped runtime receipt supports it; keep unrun checks as open questions.

### Oracle baseline — 2026-12-13

The OpenClaw operator reported a native 12.10 gateway (`0f68edc`) live via authenticated RPC and version/status checks (03:49 KST, ops `edd7b34`; not independently remeasured here). The upgrade unit is exact core plus official plugins; rollback pairs the launcher and binaries with matching quiesced state, authentication, and external references. Keep the operational procedure and receipts in the OpenClaw ops `VALIDATION.md` and `AUTOMATIONS.md`, not here.

The operator observed seven existing agent IDs on one gateway and host UID, with separate workspaces and per-agent databases but a shared state root. Dot (`glgdot`) already has a pinned Home and no Telegram binding; `grok` and `muse` were not registered agent IDs. An active xAI plugin does not verify a Grok route.

**First observation:** one naturally initiated turn in Dot's existing Web Home: capture resolved model and auth route, the Home/Entwurf pin, visible tools, and whether a write lands in its own workspace. Do not trigger production delivery or activate cron for the test. Follow with a synthetic cross-house denial check before making any isolation claim. Workspace repositories own identity, memory and skill sources; agent-config owns the comparison and shared skill contract.

### Three house styles, one gateway — design proposal

Compare three experiences before adding another runtime. These styles are local hypotheses, not claims about products with similar names. Dot already has an Oracle Home; Grokbot and Muse are proposed styles, not existing Oracle agent IDs.

| Style | First experience | First boundary check |
|---|---|---|
| Dot — selective wake | A relevant event wakes the right Home; unrelated or repeated events stay quiet. Session continuity is a consequence of the target, not the wake policy itself. | Verify event admission, deduplication, Home routing, and stop conditions separately. |
| Grokbot — teach once, repeat | Demonstrate a harmless routine, inspect the Skill Workshop result, then verify it loads and replay it once. | Distinguish local Apply and Undo from promotion to the shared Git skill source; no automatic sharing. |
| Muse — personal everyday agent | Start with one daily-life routine: turn the user's notes and commitments into a useful private briefing and ask only about unresolved decisions. | Scope personal inputs and private delivery; do not send messages or alter commitments without permission. No coding CLI integration is required. |

Product references are not equivalence claims: [Dot](https://new.computer/dot) was a personal companion; [Grok Bot](https://docs.grok.com/grok-bot/overview) describes proactive teammates and teachable routines. The Muse-style house here means the personal everyday experience GLG wants to explore, not Muse Code. Treat the vendor's broader product strategy as a separate claim requiring its own source. The upstream `skills/skill-creator` is a bundled authoring workflow, but **Skill Workshop is the relevant Oracle runtime surface** for learning and replay.

Keep one shared contract: **trigger → house and session → allowed tools and writes → result and delivery → stop**. The reviewed [OpenClaw 12.10 automation docs](https://github.com/openclaw/openclaw/tree/0f68edcaed4a/docs/automation/cron-jobs) ground it in `sessionTarget`, `toolsAllow`, job scratch and `record_result`, `delivery.mode`, and the run timeout. Keep standing instructions in the job message and mutable state in scratch; scratch enters model context and must not contain secrets. For a silent run, `delivery.mode=none` is not enough: also exclude the `message` tool and check for no outbound delivery. Use Home or an explicit persistent session for continuity, and `isolated` for a fresh one-shot transcript, not as an access-control boundary. First compare manually initiated turns. Exercise only one automatic trigger after those boundaries are visible; do not enable a recurring loop per house by default. On each Oracle upgrade, recheck the trigger, session target, auth, stop condition, and any repeat delivery on restart. Heartbeat migration to ordinary automations already predates the 12.10 tag (`docs/releases/2026.8.1/automations-and-scheduling.md`); this does not establish Oracle's actual migrated state. Inspect the job inventory including disabled jobs before assuming legacy heartbeat deduplication or no-route behavior survives. This bench does not run Doctor or change jobs.

### Oracle 12.10: what is available and what still needs a test

Reported by the OpenClaw operator on 2026-12-13 from authenticated `plugins.list`, `skills.workshop.list`, the existing route/job inventory, and installed 12.10 documentation. This is an operator receipt, not a playback test in this workbench.

- **Grokbot / Skill Workshop:** bundled `skill-workshop` is active; Dot reports `auto` with no live or draft learned skills. Other houses have live entries, which do not prove how they were written. Foreground `skill_workshop` can create or patch in the same turn when permitted, and `/learn` is an explicit entry point. `auto` may apply background learning for the next turn; `propose` stages background changes, but does not turn off foreground writes. Inspect load, replay and Undo in a separately approved harmless trial. Workshop state belongs to the agent, outside workspace Git and the shared skill source; learned skills can bypass the ordinary skill allowlist, so confirm visibility and archive behavior separately. See installed `tools/skill-workshop.md` and `tools/self-learning.md`.
- **Dot / wake policy:** its pinned Home exists, with no Telegram binding or active Dot-owned schedule in the reported inventory. An explicit wake, a quiet event that does not start a turn, and quiet hours that suppress delivery are three different contracts. Test duplicate events, quiet/no-turn, a single exact-Home wake and stopping without a late reply using a synthetic Home. A queue receipt is not a completed turn; stopping a run is not undoing an external effect. See installed `cli/system.md`, `gateway/protocol/rpc-session-control.md`, and ops `AUTOMATIONS.md`.
- **Muse / personal everyday agent:** a personal Home, its own memory, scoped reminders and private notification delivery are documented OpenClaw primitives. Start with one private routine using approved personal inputs; do not assume live Calendar/Gmail/Drive delegation or permission to edit commitments. Separate personal and work scopes, and verify no delivery to family or another Home. See installed `concepts/memory.md`, `web/notifications.md`, and `automation/cron-jobs/`.

### OpenClaw tuning references — source review, 2026-12-13

These are references for different layers, not deployment candidates. The sibling review inspected pinned code and workflow wiring; it did not execute the projects or their tests.

| Reference | What to borrow | Where to stop |
|---|---|---|
| [openclaw-team `0f2f1cb`](https://github.com/armstrys/openclaw-team/tree/0f2f1cb751d22c38052a01f5a5195fb36feb7977) | House-local identity, heartbeat and working notes as separate files | `openclaw.json` uses legacy roster/config fields and enables recurring agent work. No repository test suite was found in the reviewed tree. Do not copy its config or bootstrap into the production home. |
| [Mission Control `60e80e1`](https://github.com/builderz-labs/mission-control/tree/60e80e1e8efa55bf08dadf43504d1074dfae6b58) | Run visibility and distinct local/gateway end-to-end suites; see `.github/workflows/quality-gate.yml` | `src/lib/agent-sync.ts` and the security-scan fix route write OpenClaw configuration. Evaluate observability separately, without giving a second tool write access to the gateway config. |
| [ClawHub `cff8c50`](https://github.com/openclaw/clawhub/tree/cff8c50d5dd057d2736c6161ce473c304576f041) | External skill provenance with a local lock and per-skill origin record (`docs/cli.md`) | Local pinning and scan signals are not source verification. Review external skills in a separate tree; keep the shared Git skill source authoritative. |

## Agent Runtime Bench

Some questions cannot be answered by reading a project's README. *Does a runtime that generates its own skills from experience beat a human-authored skill set?* You only find out by standing both up on the same machine, giving them the same repeated task, and looking at what each wrote down afterwards.

The bench keeps separate subjects with different questions:

| Subject | Question | Standing |
|---|---|---|
| [Hermes Agent](https://github.com/NousResearch/hermes-agent) | Does a self-learning runtime out-write a hand-authored skill set? | candidate, pinned, not adopted |
| [oh-my-pi](https://github.com/can1357/oh-my-pi) (`omp`) | Can one visible parent call an in-process team while reducing GLG's inspection hops? | **Retired (2026-11-29)** — prior addressed round trip and operator visibility concerns preserved as research ([OMP.md](../OMP.md)) |
| [prime-agent](https://github.com/junghan0611/prime-agent) (fork) | Can a Lisp workspace stand up the RLM loop a Python REPL carries today? | **built here**, not installed — matrix in [PRIME.md](../PRIME.md) |
| [Ouroboros](https://github.com/Q00/ouroboros) | Besides entwurf, how does a popular Agent OS carry task-memory across harnesses, and how does it run long? | candidate, **not pinned, not installed** — matrix in [OUROBOROS.md](../OUROBOROS.md) |
| [Herdr](../HERDR.md) | What survives detach, and what changes when the terminal owner and desktop client are separate products? | **2026-12-30 source and release observation:** Herdr 1 TUI is separate from Herdr 2 App/Core; App 0.1.21 and Core 0.1.23 are public, their later `master` changes are not. Prior local TUI and Entwurf supplier receipts remain separate from this read-only comparison. |
| [Orca](../ORCA.md) | What keeps a conversation and its execution host distinct when desktop, mobile and a paired server share a workbench? Can already-running agents exchange messages outside a supervised run? | **2026-12-30 observation only:** public desktop v1.4.327, separately pinned `main`, and open remote-identity and delivery reports; no installation or live exercise. |
| [Pi Roam](../ROAM.md) | Can a person and an agent keep editing the same artifact, and is there a reason to return to it from another device? | **2026-12-31 reading only:** official stable build and browser/workspace model reviewed. Not installed, configured, or exercised. |
| [Xirp](https://backstage.spotify.com/docs/xirp) (Spotify) | When one product owns the whole factory — sessions, worktrees, workflow status, institutional memory — what does it get that a three-part workshop does not? | **cannot be installed: macOS-only** — observation in [XIRP.md](../XIRP.md) |
| [pi 1.0](https://github.com/earendil-works/pi) | Our own floor reached 1.0. Where does it meet our compaction switch, autopilot/goal/decision-gate, codemode, and the extensions this repo loads? | **v1.0.0 source plus 2026-10-02 isolated API-0 checks**: ordinary Pi house tests 319 passed; durable library 851 passed / 2 host-assumption failures. Entwurf 0.45.0 supplies a separate Pi 1.4.0 durable SDK set; the older house-test counts are not a 1.4 re-test, and this documentation cut performs no live install — matrix in [PI.md](../PI.md) |
| [pi-durable](https://github.com/earendil-works/pi/tree/main/packages/durable) | A sibling whose garden id can hold one conversation for a month: what does a *resident* harness change about addressing, skill surface, supply, and what we can honestly observe? | **a separate harness, not a pi feature** — Entwurf 0.45.0 carrier + Pi 1.4.0 SDK source contract; static capability-map D2, with dated delivery evidence kept separate; env-first BG tools/native badge and same-id resident use. Installed integration measured 2026-10-09 on 1.1; the 1.2 `output` consumer passed API-0 44/44 on the 0.36.0 checkout 2026-10-14 — [reference](../pi-durable/README.md), [matrix](../PI-DURABLE.md) |
| [OpenRig](https://github.com/mvschwarz/openrig) | A rig that wraps Claude Code, Codex, Pi and OMP above Herdr — addressing a *position* (`<seat>@<rig>`) rather than an occupant, and carrying Pi headless over RPC: what does a total solution teach a narrow screwdriver? | **2026-12-31 reading only:** v0.8.6 Studio collects agents, terminals, work and questions; position-based addressing and the Pi RPC runner remain distinct from the native-citizen model here. No install or daemon run; [OPENRIG.md](../OPENRIG.md) |
| [Letta Code](https://github.com/letta-ai/letta-code) + [FrontierMemory](https://github.com/letta-ai/frontiermemory) | From MemGPT to persistent agents: does experience change later behavior, and how does that differ from source retrieval, native durability and one citizen's session lineage? | **source observation only (2026-10-24)** — product and benchmark kept distinct; publication experiment vs current public protocol tracked separately; no installation or benchmark run — [LETTA.md](../LETTA.md), connected to [entwurf#151](https://github.com/junghan0611/entwurf/issues/151) |


This comparison belongs here, not in entwurf. **entwurf guarantees its own garden-id,
delivery, and visible-lifecycle logic and compares today's code with yesterday's; it does
not rank other harnesses.** agent-config is the operator-side proving ground, so it asks
whether an external runtime actually reduces GLG's inspection points without weakening
identity, memory, or alignment. This is not a tournament and it is not a reason to grow
entwurf into a planner.

The fifth subject is [herdr](https://github.com/herdrdev/herdr) — "the runtime your coding agents live on." It does not wrap agents; it owns their terminals. The bench asks how pane working/blocked/idle and detach-without-dying compare with entwurf liveness and tmux, not whether to replace tmux. **The isolation premise broke on 2026-09-14**: herdr is installed at `~/.local/bin/herdr` with a running server (0.9.1 as of 2026-09-21), it is absent from `nixos-config`, and its agent-state integrations are already installed into the pi, omp, claude, codex, copilot, antigravity-cli, and grok trees that entwurf co-owns. Replacing tmux remains **out of scope**. Matrix and the measured delta: [HERDR.md](../HERDR.md). DHH-uses-it is inherited from GLG and unverified here.

The fourth subject is [Ouroboros](https://github.com/Q00/ouroboros) — a popular Agent OS
(Seed · Ledger · multi-runtime adapters). entwurf stays the floor; this bench asks how
they carry a *task* ledger across harnesses and how they run long, against our *life*
memory axis and `/goal`·`/heartbeat`. It is **not adopted and not installed**: no
`setup:ouroboros`, no skill link, no live `ouroboros setup` (that command writes MCP into
host settings this repo co-owns with entwurf). The matrix is [OUROBOROS.md](../OUROBOROS.md).

The first subject is [Hermes Agent](https://github.com/NousResearch/hermes-agent) — an independent runtime with its own gateway, state tree, cron, memory and skill generation. It is a **candidate under evaluation, not adopted infrastructure**: nothing about it is declared in `nixos-config`, and `setup:hermes` is not part of `setup`.

```bash
./run.sh setup:hermes    # pinned tag, minimal closure, explicit call only
```

Two constraints carry the whole thing, and both are one careless edit from being lost:

**Pinned, never fast-forwarded.** `THIRD_PARTY_PACKAGE_REPOS` is the obvious home for the clone, but every entry there is pulled to latest on `setup` and `update`. A subject that moves between runs cannot be re-measured, so hermes is kept out of that map on purpose and `HERMES_TAG` selects the version.

**Installed small, not merely configured small.** Upstream's default build adds 18 optional groups — messaging (Telegram/Discord/Slack), voice, web-search backends. Built that way, "integrations stay off" is a promise about configuration. Built from `.#minimal` they are absent from the closure and cannot be switched on by mistake. The single group added back is `anthropic`, without which `hermes auth add anthropic --type oauth` logs in successfully and only fails later at inference — the auth layer and the SDK are separate, so a successful login proves nothing about reachability.

What that leaves is a runtime that reaches Claude, GPT (`openai-codex` OAuth) and Solar (auto-discovered `UPSTAGE_API_KEY`) while being structurally unable to talk to a messaging platform. State lives in `~/.hermes`; deleting it resets the baseline, and the first run after that is t=0 for anything the runtime claims to have learned.

The comparison target is not another product. It is this repo's own loop — `AGENTS.md` + `skills/` + semantic memory + `botlog`/`NEXT` — and the honest question is whether a machine-written skill trail is more transparent and reproducible than the hand-written one.

The second runtime is [oh-my-pi](https://github.com/can1357/oh-my-pi) (`omp`) — a fork of the harness this repo already runs, tuned as a coding-first surface and evaluated as a **working-submarine candidate**, not an established operating role (2026-10-14). In that experiment one visible OMP parent received one garden ID and called its internal agents in process. The parent, not the agent profiles, chose models based on the task and available quota. Each profile bound a name to its model and said “Assist the GLG-requested sibling”; it does not assign rank, speed, cost, context, or a fixed role. The question is **whether the operator can follow and steer the work with less burden**. Fewer inspection boundaries alone do not establish that; GLG's 2026-10-14 experience also raises token-use concerns, without a quantitative comparison.

**Historical observation — OMP support was retired on 2026-11-29.** entwurf 0.16.0 (2026-08-31) admitted OMP as the **fifth garden backend**: birth hook, an OMP-native MCP hand, an addressed-receive extension, and `entwurf_fresh_call` on all three public surfaces. It was observed on Oracle with `entwurf-meta-omp` and `entwurf-receive-omp` under `~/.omp/agent/extensions/` plus a native `entwurf-bridge` entry in `~/.omp/agent/mcp.json` (measured on oracle, 2026-09-04).

The two responsibility boundaries remain distinct:

| | Owner | Standing |
|---|---|---|
| *Is omp addressable as one garden citizen?* | `entwurf` | **Historically, yes** — one process had one garden ID. Entwurf retains old records for reading, not for delivery or launch. |
| *Does the working submarine reduce GLG's inspection hops?* | `agent-config` | **Not established** — GLG reports opaque, verbose delegation and token burden (2026-10-14, subjective); the D-axis is not a measured benefit. |

This repo no longer ships or links its former OMP task-agent catalog. [OMP.md](../OMP.md) preserves the historical observations and setup notes; they are not current installation guidance.

### The third subject is one GLG is building

[prime-agent](https://github.com/junghan0611/prime-agent) is a fork of [PrimeIntellect-ai/prime-agent](https://github.com/PrimeIntellect-ai/prime-agent), and it is where the bench stops measuring other people's runtimes and grows an arm of its own.

Upstream's core abstraction is the **Recursive Language Model** — context as variables, subagents as function calls, all of it inside a *persistent Python REPL* that survives across turns. This fork replaces that language. `prime-agent-runtime-clj/` stands a **Clojure/SCI workspace on a GraalVM native image** beside the Python one, and since checkpoint `edc3a3e8` (H8) **Clojure is the default kernel with no fallback** — a missing binary raises a teaching error instead of quietly reverting to Python (`PRIME_AGENT_KERNEL_RUNTIME`, branch `feat/clojure-runtime`).

The reason is not language preference. It is what a Lisp workspace makes *legible*:

> Natural language is exploration; Lisp is the public state, the contract, and the form. What the model did has to survive as a form in the workspace, not as a paragraph claiming it did. — the fork's `AGENTS.md`

Which makes the success condition unusual for an agent project: not a benchmark score, but **whether GLG can read the workspace forms and decide the next design from them.** Three rules keep that honest, and they are the same rules this repo's bench runs on:

- **The Python oracle is never deleted.** Two arms have to stand side by side or there is no comparison — only an assertion.
- **Coverage is standing, not procedure.** *"When coverage is there and the possibility is real, the possibility becomes real. Get it wrong and it is just fraud."* (GLG) No claim of performance or advantage is made before the contract coverage exists to back it.
- **A failure is an observation to classify, not a verdict.** A red on the Clojure arm is recorded as `semantics-gap`, `model-fumble`, or `harness-gap` — whichever the receipt supports. A prose-only pass or a Python fallback is not a Lisp success.

Scope boundary, stated once so it is not re-derived: this is an experiment in **computation inside one citizen**. It does not touch entwurf's address, delivery, or receipt layer, and it never promotes a message between siblings into an executable form. Coordination and computation stay apart ([entwurf#88](https://github.com/junghan0611/entwurf/issues/88)). Current position and the open board live in the fork's `NEXT.md` and [issue #1](https://github.com/junghan0611/prime-agent/issues/1).

[YEGGE.md](../YEGGE.md) is the lighter observation log. Wheelhouse is neither installed nor a
candidate: it is an occasional external sighting used to separate durable runtime facts
from cockpit fashion. Its current entry records one useful confirmation only — tmux can
own session lifetime while Emacs remains a replaceable projection — and explicitly opens
no implementation lane.

[XIRP.md](../XIRP.md) is the sixth subject and the only one this machine **cannot** run: Xirp is
macOS-only, so the question is never whether to adopt it but how far a product that owns the
*whole* factory has actually gone. Spotify calls it a **vendor-neutral agentic development
environment** and states that as an architectural requirement — *context is decoupled from any
single agent or harness; switch tools mid-project, and the full working state carries over* —
built to coordinate 50+ parallel sessions, each in its own worktree. That last phrase names the
same problem garden-id solves, with the opposite answer: **Xirp holds the context and swaps the
harness; entwurf holds only the address and leaves context with each citizen.** The memory axis
diverges further — Portal accumulates institutional memory as a substrate it owns, while
`/recall` deliberately refuses to become a memory emperor. One caution is written large in that
file: the claim that **Pi became a first-class Xirp harness is inherited from a ChatGPT analysis
and could not be confirmed here** — Spotify's own docs still list Claude Code, Codex and Gemini,
and the changelog names Cursor but not Pi. Verifying or retiring that one sentence is the file's
first open item.

[PI-DURABLE.md](../PI-DURABLE.md) is the eighth subject and the only one that is **our own floor
wearing a different lifetime.** `pi-durable` shares pi's upstream source, and that shared source
merges none of their runtime, storage, authentication or admission contracts — entwurf states that
boundary in its own words (*"Treat `pi-durable` as a separate native harness, not an enhancement to
ordinary Pi"*) and registers it as a separate backend. What makes it a bench subject rather than a
version note is **time**: one garden id can hold one conversation for a month, a core durable is
meant to be resident per main repository, and dormancy is not its normal state. That single change
breaks assumptions written for session-shaped citizens — it already produced a measured defect in
this repo, where `entwurf-peek` dropped every durable record as schema-invalid and would then have
reported a month-old resident as *"before its first turn"* (fixed 2026-10-06, 81 checks green).
The 2026-10-06 D0/source-only snapshot remains history in that document; current Entwurf 0.45.0 supplies the app carrier, while its static capability map still records **D2** and its delivery matrix preserves separately scoped live evidence. The 10-08 env restart and 10-09 aggregate reload/actual BG query are dated observations, not crash recovery, exactly-once delivery or a memory-quality benchmark. Skills share Pi's `loadSkills` door; classic Pi extensions still do not load. This repo's separate native module is the measured alternative, not a claim to reproduce the Pi extension ecosystem. The memory-axis implementation [andenken#15](https://github.com/junghan0611/andenken/issues/15) is now completed for explicitly admitted closed snapshots; this does not collect every live conversation or turn the JSONL recap into a SQLite reader. Runtime supply, addressing and native-module ingress belong to entwurf. Consumer policy and its reference implementation belong here.

[OPENRIG.md](../OPENRIG.md) is the ninth subject, an observation log like XIRP.md. OpenRig calls itself the layer above harnesses — *"A harness wraps a model. A rig wraps your harnesses"* — and sits on Herdr. It is the clearest outside contrast to this repo's floor on two axes: its address names the seat **position**, never the occupant, where a garden id names the citizen; and it runs Pi through its own runner over `pi --mode rpc`, with TUI-native Pi deferred to a separate future contract, where GLG's rule is that Pi stays visible as its own TUI. It does not carry pi-durable. GLG's 2026-10-14 reason for adding it is learning, not adoption: resume honesty as a named layer, re-derivation `grep`s inside its as-built docs, `compaction_strategy` as a declared seat property, and gate scripts paired with tests. Nothing is installed; its setup writes into files entwurf co-owns.

[LETTA.md](../LETTA.md) is the tenth subject: a memory-centered product paired with an evaluation surface, not a single memory engine. Letta grew from UC Berkeley's MemGPT research into a persistent-agent platform; FrontierMemory asks whether memory learned from earlier trajectories improves later task performance. The inquiry keeps retrieval, memory refinement, native runtime durability, and [one garden birthday across native generations](https://github.com/junghan0611/entwurf/issues/151) distinct. The initial 2026-10-24 observation reads pinned Letta Code and FrontierMemory sources and the launch post; it does not reproduce the rankings or install anything. Existing LoCoMo/LongMemEval questions and publisher-favorable evaluation choices remain part of the review, not reasons to adopt or dismiss the product. This is material for GLG and Andenken to discuss, not permission to add a memory engine to Entwurf.

[UNCLEBOB.md](../UNCLEBOB.md) sits beside it but looks at a different surface: **what a harness
uses to prove itself.** Robert C. Martin spent 2026 building SwarmForge — 331 commits, git
worktrees, a babashka handoff daemon, a constitution, nine pack/forge branches — and then on
2026-09-12 wrote that the need for it was obviated. What he *kept* is the finding: CRAP,
mutation, coverage, DRY, all as external deterministic tools, with a 6-line `AGENTS.md` whose
only rule is *do not pin prompt prose with automated tests*. Constraint by prose went down;
judgement by measurement did not. Measured the same day, `pi-mono` (TS, tests at 77% of
source, per-package `test/`) and `herdr` (Rust, `#[cfg(test)]` in 186 of 378 files, plus
python `maintenance-test` modules that gate CHANGELOG, config-reference and docs-translation
parity) reach the same shape in different languages — and **none of the three gates on a
coverage percentage.** That convergence is now lens 5 of `harness-bench`.

This file is the one bench document that **deliberately crosses the no-verdict line**, at
GLG's explicit request, because entwurf 0.23.0 and the herdr plugin 0.2.0 were shipping and
the standard had to exist before the user base widened. Its §D is material prepared for
the entwurf resident — coordinates and precedent, never an instruction — and it opens by naming the
line it crosses. No other `NAME.md` inherits that license.
