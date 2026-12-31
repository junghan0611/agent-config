# agent-config

**A shared skills source and a proving ground for one operator's AI working environment.** agent-config keeps GLG's 1 KB profile and everyday workflows portable across Pi, Claude Code, Codex and other harnesses.

## How to Read This

| You came for | Read |
|---|---|
| Set up portable skills | [One-Command Setup](#one-command-setup) |
| Choose a model or check quota | [MODELS.md](MODELS.md) · [Quota](#quota) |
| Return to a previous session | [Session Management](docs/memory-and-sessions.md#session-management--new--recall) |
| Inspect how a harness was evaluated | [Runtime Bench](docs/runtime-bench.md#agent-runtime-bench) · [Bench dashboard](harness-dashboard/README.md) |
| Work on this repository | [AGENTS.md](AGENTS.md) |

## What This Is

Pi and the native harnesses execute sessions. [Entwurf](https://github.com/junghan0611/entwurf) owns garden-id addressing, visible session lifecycle, delivery and the runtime adapters it supports. This repository owns the shared skill definitions and tests configuration, hooks and wiring on a daily-use installation before passing proven changes to their owners. [Entwurf consumer reference](docs/entwurf-consumer.md) · [Resident's note](https://notes.junghanacs.com/botlog/20260312T174622)

## Working Environment Map

![Where agents live and what connects them: shared skills for Pi, pi-durable, Claude Code and Codex, separate Pi extension surfaces, Herdr and tmux terminal access, and OpenClaw bots on a remote server. Cloudflare Pi Durable is a past trial; Roam and the proposed cross-host routes are not live connections.](docs/diagrams/agent-config-map.svg)

**agent-config equips the harnesses; Herdr and tmux reach their terminals; Entwurf addresses and delivers messages to supported agents.** The diagram separates workflows in use, a past Cloudflare trial, and possible connections. It is not a live inventory.

[Harness support](docs/harness-surfaces.md#harness-support) · [Herdr and tmux](herdr/app/README.md) · [Entwurf](docs/entwurf-consumer.md) · [Cloudflare example](https://github.com/earendil-works/pi-durable-cloudflare) · [Roam](ROAM.md) · [OpenRig observation](OPENRIG.md#2026-12-31-studio와-내-에이전트-현황판--같은-화면-다른-소유권) · [Diagram source](docs/diagrams/agent-config-map.py)

## Why This Exists

The same profile gives different models a common way to work with GLG. Shared skills make familiar tools available across supported harnesses. Session recap and semantic recall let agents revisit the evidence and conditions behind earlier decisions after a session or device changes. Andenken owns the memory engine and indexing. This repository owns the consumer tools and evaluates how well they recover useful context. [Profile Harness](https://notes.junghanacs.com/botlog/20260228T075300/) · [Memory and sessions](docs/memory-and-sessions.md)

## Where the Detail Lives

Operating notes, ownership boundaries and dated observations live under [`docs/`](docs/).

| Document | What it holds |
|---|---|
| [docs/entwurf-consumer.md](docs/entwurf-consumer.md) | The consumer-side reference for `entwurf`: who owns which surface, the durable native module, the bridge verbs this repo consumes, and dated supplier checkpoints (0.45.0, 0.35.0) |
| [docs/harness-surfaces.md](docs/harness-surfaces.md) | Per-harness memory/skill/ownership table, Claude Code as a native Pi surface (settings co-ownership, `bypassPermissions` boundary), the local entwurf skill-plugin layout, Codex/Antigravity/Copilot splits, and `pi/` settings |
| [docs/pi-extensions.md](docs/pi-extensions.md) | Every Pi extension, the skill-vs-extension boundary, third-party Pi packages, and the reasoning behind `heartbeat`, `autopilot` and `background-bash` |
| [docs/skills.md](docs/skills.md) | Linked skills, binary skills and their provenance gate, web-search and code-surface notes, and the LSP-style skill doc principle |
| [docs/memory-and-sessions.md](docs/memory-and-sessions.md) | The andenken memory axes, `/new` + `/recall` session continuity, compaction surfaces, session-original versioning with git-annex, and the public-verification policy for session evidence |
| [docs/runtime-bench.md](docs/runtime-bench.md) | Why the bench is self-sufficient and which subjects it tracks, with links to the root observation files |
| [docs/setup.md](docs/setup.md) | What `./run.sh setup` does and deliberately does not do, and the shell helper examples (`pia`, `pit`, `pdt`, `pdc`, …) |

Former README sections keep their anchor names here, so an old `README.md#…` link still lands on a pointer:

| Former README section | Now in |
|---|---|
| <a id="official-reference-surface-for-entwurf"></a>Official Reference Surface for entwurf | [docs/entwurf-consumer.md](docs/entwurf-consumer.md#official-reference-surface-for-entwurf) |
| <a id="durable-native-module--env-first-background-tools-and-native-badge-entwurf-0340"></a>Durable Native Module — env first, background tools and native badge (Entwurf 0.34.0+) | [docs/entwurf-consumer.md](docs/entwurf-consumer.md#durable-native-module--env-first-background-tools-and-native-badge-entwurf-0340) |
| <a id="entwurf-surface-reference"></a>entwurf Surface Reference | [docs/entwurf-consumer.md](docs/entwurf-consumer.md#entwurf-surface-reference) |
| <a id="supplier-source-checkpoint--0450-read-2026-10-27"></a>Supplier source checkpoint — 0.45.0 (read 2026-10-27) | [docs/entwurf-consumer.md](docs/entwurf-consumer.md#supplier-source-checkpoint--0450-read-2026-10-27) |
| <a id="dated-supplier-observation--0350-a-visible-screwdriver-not-a-new-hierarchy"></a>Dated supplier observation — 0.35.0, a visible screwdriver, not a new hierarchy | [docs/entwurf-consumer.md](docs/entwurf-consumer.md#dated-supplier-observation--0350-a-visible-screwdriver-not-a-new-hierarchy) |
| <a id="harness-support"></a>Harness Support | [docs/harness-surfaces.md](docs/harness-surfaces.md#harness-support) |
| <a id="claude-code-as-native-pi-surface"></a>Claude Code as Native Pi Surface | [docs/harness-surfaces.md](docs/harness-surfaces.md#claude-code-as-native-pi-surface) |
| <a id="pi-config-pi"></a>Pi Config (`pi/`) | [docs/harness-surfaces.md](docs/harness-surfaces.md#pi-config-pi) |
| <a id="entwurf-skill-plugin-agent-config-local-layout"></a>entwurf Skill Plugin (agent-config local layout) | [docs/harness-surfaces.md](docs/harness-surfaces.md#entwurf-skill-plugin-agent-config-local-layout) |
| <a id="heartbeat--the-clock-is-the-cheap-half"></a>`heartbeat` — the clock is the cheap half | [docs/pi-extensions.md](docs/pi-extensions.md#heartbeat--the-clock-is-the-cheap-half) |
| <a id="autopilot--silence-is-a-trigger-never-a-grant"></a>`autopilot` — silence is a trigger, never a grant | [docs/pi-extensions.md](docs/pi-extensions.md#autopilot--silence-is-a-trigger-never-a-grant) |
| <a id="background-bash--why-it-exists"></a>`background-bash` — why it exists | [docs/pi-extensions.md](docs/pi-extensions.md#background-bash--why-it-exists) |
| <a id="session-management--new--recall"></a>Session Management — `/new` + recall | [docs/memory-and-sessions.md](docs/memory-and-sessions.md#session-management--new--recall) |
| <a id="public-verification--sessions-as-evidence"></a>Public Verification — Sessions as Evidence | [docs/memory-and-sessions.md](docs/memory-and-sessions.md#public-verification--sessions-as-evidence) |
| <a id="the-bench-is-self-sufficient"></a>The bench is self-sufficient | [docs/runtime-bench.md](docs/runtime-bench.md#the-bench-is-self-sufficient) |
| <a id="agent-runtime-bench"></a>Agent Runtime Bench | [docs/runtime-bench.md](docs/runtime-bench.md#agent-runtime-bench) |
| <a id="the-third-subject-is-one-glg-is-building"></a>The third subject is one GLG is building | [docs/runtime-bench.md](docs/runtime-bench.md#the-third-subject-is-one-glg-is-building) |
| <a id="shell-aliases-bashrclocal"></a>Shell Aliases (`~/.bashrc.local`) | [docs/setup.md](docs/setup.md#shell-aliases-bashrclocal) |

Root `NAME.md` bench files ([OMP.md](OMP.md), [PI-DURABLE.md](PI-DURABLE.md), [HERDR.md](HERDR.md), …), [MODELS.md](MODELS.md) and [pi-durable/README.md](pi-durable/README.md) stay where they are.

[Herdr App key bindings](herdr/app/README.md) are an explicit copy-in setup: `./run.sh setup:herdr-app` installs the prefix-free baseline, and `--prefix` opts in to the vendored Ctrl+B mod. App installation and tmux settings are separate.

## What's Here

### Harnesses

The same `skills/` SSOT reaches pi (+ entwurf), Claude Code, Codex CLI, Antigravity CLI, Copilot CLI, Kiro CLI (optional) and OpenClaw; pi-durable reads it through Pi's own skill loader. Memory, skills and ownership per harness: [docs/harness-surfaces.md § Harness Support](docs/harness-surfaces.md#harness-support).

Use the backend and model selector in [MODELS.md](MODELS.md) for sibling launches. Pi ACP uses exact model IDs; native Claude Code uses the model-specific aliases in the roster (`opus`, `sonnet`, `fable`). The Entwurf callback and owner records confirm the identity of a fresh sibling. [Entwurf consumer reference](docs/entwurf-consumer.md)

### Quota

`./run.sh quota` shows usage and reset times for Codex, Claude and OpenCode Go alongside DeepSeek and OpenRouter API balances. The current snapshot is also available through `quota:json`, `quota:watch` and `quota:web`. OpenCode Go reads its shared 5-hour, weekly and monthly meters using `OPENCODE_API_KEY`. [Quota commands and credentials](skills/quota/SKILL.md)

### Semantic Memory → [andenken](https://github.com/junghan0611/andenken)

Sessions, the public garden export and private OpenClaw bot memory are three separately labeled axes owned by andenken; agent-config owns the consumer doors (`semantic-memory`, `session-recap`, `memory-sync`). Details: [docs/memory-and-sessions.md](docs/memory-and-sessions.md#semantic-memory--andenken).

**Measure the whole backlog before spending.** A parser or policy change can make the next incremental run, including automatic warm, more than a small refresh. `memory-sync` directs first use and unknown backlogs to Andenken's authority workbench for an API-0 estimate and scope/cost acceptance. Historical re-extraction is a separate candidate build: a successful build is not production adoption. OpenClaw vector harvest makes no embedding calls; rebuilding the bots' upstream indexes is a different, potentially paid operation. See [memory operations](docs/memory-and-sessions.md#sessions-sync-operations).

#### Session Originals

Session originals preserve GLG's conversations with fellow agents—the reasons and conditions behind earlier decisions. Andenken makes these memory assets lighter to search; the originals remain available to revisit beyond a search hit. git-annex was chosen to separate session contents from ordinary Git history while versioning their references and SHA inventory, so retrieved files can be checked against a chosen commit's inventory. Operational admission and selected-version readback are complete; see [memory operations](docs/memory-and-sessions.md) for the contract and [the storage ledger](docs/storage.md) for current placement, external relocation, verification and retirement records.

### Pi Extensions ([`pi-extensions/`](pi-extensions/))

Local Pi lifecycle, provider and TUI hands — `background-bash`, `review`, `goal`, `decision-gate`, `heartbeat`, `autopilot`, `raw-paste` and others. A skill is the cross-harness door; a Pi extension is the local lifecycle/provider/TUI hand. Table and reasoning: [docs/pi-extensions.md](docs/pi-extensions.md).

### Skills ([`skills/`](skills/))

50 skills (the list below names all 50). Machine-local untracked symlinks such as `butlercli` are not part of that count; the `*/` glob is not a repository inventory. Categories: data access (denotecli, bibcli, gitcli, lifetract, gogcli, ghcli, day-query, timeline), agent memory (session-recap, dictcli, semantic-memory, memory-sync, improve-agent), writing (botlog, botment, agenda, punchout, autholog-mend), communication (dm, slack-latest, m365, jiracli, telegram), work workbench (plane, monova — full-only link to a locally supplied private skill), web/media (brave-search, exa-search, browser-tools, youtube-transcript, medium-extractor, summarize, transcribe), release hygiene (commit, tag-release, next-handoff), reasoning (logickocli, subtract, evidence-closure), diagrams and markup (system-diagram — coordinate-free local authoring, draw — local image annotation), entwurf (entwurf-peek), cross-repo care (sorge — linked, owned by its own repo), harness wrappers (command-recall, command-glgimage — for harnesses with no custom-command surface), harness bench (harness-bench), tools (emacs, tmux, diskspace, cloudflare — drives the installed official `cf` and `wrangler`, keeps only `cf-doctor` for token coverage, quota).

For Microsoft 365, see the [approved PnP CLI rollout and machine setup](docs/microsoft-365.md).

Linked skills (`sorge`, `monova`), binary skills and their provenance gate, and the skill doc principle: [docs/skills.md](docs/skills.md).

### Themes ([`pi-themes/`](pi-themes/))

`glg-dark` (custom, Ghostty Dracula compatible).

### Commands ([`commands/`](commands/))

| Command | Purpose |
|---------|---------|
| `/recall` | Multi-axis context hydration without compact — daily memory-axis ritual |
| `/discuss` | Planning interviewer — turns a rough idea into a plan by asking at most three questions a round, each with a recommended default. Does not implement |
| `/boom` | Capture a crashed entwurf session into `.agent-reports/` for later triage |
| `/pandoc-html` | Markdown/Org → Google Docs HTML/DOCX |
| `/glg-image` | [Raster image generation](skills/command-glgimage/SKILL.md) via Codex with ChatGPT login, without an API-key fallback |
| `/metaplay` | Meta agent play |
| `/docplay` | Random document polish play (front matter/title/tags/links/rename) |
| `/authologplay` | Mend one raw autholog piece into garden core text + links + a GLGMAN Universe image |
| `/scaleplay` | Take a scene whose scale won't sit still: commit the first intuition, measure it, accumulate in `studies/` |

## One-Command Setup

```bash
git clone https://github.com/junghan0611/agent-config.git
cd agent-config
./run.sh setup    # default profile core: link only the portable skills into Pi / Entwurf Claude / Claude Code
# ./run.sh setup --profile work            # core + company tools (jiracli, slack-latest, m365, plane)
# ./run.sh setup --profile core --with net,memory   # + web-search keys / andenken memory skills
# ./run.sh setup --profile full            # the operator's own machines: CLIs + links + settings merges + dependencies
./run.sh env      # verify: system, API keys, links, binaries, memory index
```

`--profile full` provisions **one operator's working environment**, including user-wide links, settings and hooks; the default `core` touches only skill links and preserves anything already there. Which skill sits in which profile is [`skill-tiers.tsv`](skill-tiers.tsv). Read [AGENTS.md](AGENTS.md) and the ownership notes first; it is not a sandboxed generic installer, a credential bundle or a way to install entwurf implicitly.

What `setup` performs step by step, what it deliberately leaves to entwurf and the bench, and the shell helper examples: [docs/setup.md](docs/setup.md).

## The -config Ecosystem

| Repo | Layer | Description |
|------|-------|-------------|
| [nixos-config](https://github.com/junghan0611/nixos-config) | OS | NixOS flakes, hardware, services |
| [doomemacs-config](https://github.com/junghan0611/doomemacs-config) | Editor | Doom Emacs, org-mode, denote |
| [zotero-config](https://github.com/junghan0611/zotero-config) | Bibliography | 8,000+ references, bibcli |
| **[agent-config](https://github.com/junghan0611/agent-config)** | **Agent infra** | **Extensions, skills, themes, settings — this repo** |
| **[entwurf](https://github.com/junghan0611/entwurf)** | **Garden-citizen dispatch** | **Addressing, native contacts, visible lifecycle, ACP provider, and the packaged durable carrier — not a second harness** |
| **[andenken](https://github.com/junghan0611/andenken)** | **Memory** | **Semantic memory — sessions + md public garden knowledge** |
| [memex-kb](https://github.com/junghan0611/memex-kb) | Knowledge | Legacy document conversion pipeline |
| [GLG-Mono](https://github.com/junghan0611/GLG-Mono) | Font | Custom monospace programming font |
| [geworfen](https://github.com/junghan0611/geworfen) | Being | Existence data viewer — WebTUI agenda |
| [prime-agent](https://github.com/junghan0611/prime-agent) | Runtime (fork) | RLM harness fork whose persistent workspace is Clojure/SCI on GraalVM instead of Python — the bench subject GLG builds rather than installs |
| **[sorge](https://github.com/junghan0611/sorge)** | **Care** | **Sorge — the cross-repo view no single repository can hold. Owns the `sorge` skill this repo only links to** |

### Skill Source Repos

| CLI | Repo | Language | Purpose |
|-----|------|----------|---------|
| denotecli | [junghan0611/denotecli](https://github.com/junghan0611/denotecli) | Go | Denote knowledge base search (3,000+ notes) |
| gitcli | [junghan0611/gitcli](https://github.com/junghan0611/gitcli) | Go | Local git commit timeline (50+ repos) |
| lifetract | [junghan0611/lifetract](https://github.com/junghan0611/lifetract) | Go | Samsung Health + aTimeLogger tracking |
| dictcli | [junghan0611/dictcli](https://github.com/junghan0611/dictcli) | Clojure/GraalVM | Personal vocabulary graph (3,971 triples) |
| bibcli | [junghan0611/zotero-config](https://github.com/junghan0611/zotero-config) | Go | BibTeX search (8,000+ entries) |

## Planning Files

- [NEXT.md](NEXT.md) — volatile next-step anchor for the next session
- [ROADMAP.md](ROADMAP.md) — medium-horizon tracks and direction
- [CHANGELOG.md](CHANGELOG.md) — closed history
- [docs/storage.md](docs/storage.md) — current memory-storage layout and dated relocation/recovery/retirement evidence; updated and committed after explicit operations
- [MODELS.md](MODELS.md) — the curated sibling-launch roster, model selectors and local launcher settings. Use `./run.sh models` to inspect Pi's catalog.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

MIT
