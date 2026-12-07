---
name: memory-sync
description: "기억 최신화·전체 임베딩: Cyborg의 최근 90일 세션과 전체 가든을 로컬 BGE-M3/1024d로 갱신하고 검증한다. OpenClaw는 포함하지 않는다. 트리거: /memory-sync, /memory-sync --global, 전체 임베딩, 세션 임베딩, 세션 증분, 가든 임베딩, 기억 최신화, Oracle까지."
user_invocable: true
---

# memory-sync — refresh local memory

| Request | Action |
|---|---|
| `세션 임베딩`, `/memory-sync` | On Cyborg, plan → build → measure a fresh rolling 90-day sessions candidate. |
| `가든 임베딩` | Refresh the complete Garden index from the stable export path. Reuse only a verified matching local generation; update changed files, verify the result. |
| `전체 임베딩 해줘` | Do sessions, then Garden, in one writer lane. The request to perform this routine local refresh is its start authorization. Do not ask for a redundant `yes`. |
| `Oracle까지`, `/memory-sync --global`, `DB 보내줘 <host>` | Refresh and verify first, install on Cyborg, then `scripts/deploy-db.sh <host>…` — the only delivery path (see **Deploy**). Never invoke the legacy `sync:sessions --global`; never copy the session archive. |
| OpenClaw, destructive rebuild, cleanup or changing default readers | Outside this routine. OpenClaw remains excluded; never harvest, embed, publish, or prune it here. Existing human cost/destructive rebuild gates remain in force. |

Run from `~/repos/gh/andenken`, using its current `run.sh --help` and `.claude/skills/andenken-embed/SKILL.md` as the execution authority. Use an audited revision with the managed candidate gate (`0b40bc6` or a verified successor). A single assigned executor owns the run; do not repeat a sync to poll it. Do not use old warm/legacy commands as fallback.

## Sessions — plan, build, measure

- Read the clean, verified Cyborg archive at `~/repos/gh/session`: Oracle and Cyborg records plus the existing ThinkPad archive. This is an indexing window, not retention. Do not pull a new device, checkpoint or alter the archive as part of a refresh. Include only verified closed durable snapshots already admitted by the owner; never touch live durable SQLite.
- Use the latest eligible SEND per file and a half-open KST window of the **last 90 completed days**. Set the upper bound to today's KST midnight and the lower bound to 90 calendar days before it. Use explicit values on the plan; print the window and selected/held counts in the receipt.
- With an audited process environment (`ANDENKEN_ENV_MODE=process-only` skips dotenv but does not scrub inherited environment or `BASH_ENV`), set `ANDENKEN_INDEX_AUTHORITY=cyborg`, `ANDENKEN_SESSION_CORPUS=$HOME/repos/gh/session`, and `ANDENKEN_SESSION_PROFILE=ollama-bge-m3-1024`. Set the authority in the run's process only: the default is `thinkpad`, and making Cyborg's authority permanent can enable the Pi warm writer before its target is decided. Configure neither automatic warm nor persistent profile/data roots as part of refresh. Confirm the intended loopback runtime/model digest, free space and a fresh absolute target directly within `$HOME/.local/state/andenken/candidates`. Plan and logs may contain private paths; keep them in a private directory outside Git.

```sh
# TARGET is a nonexistent candidate directory; PLAN is an unused private path.
# The subshell holds custody only for planning; it exits before the build.
(
  set -e
  . scripts/lib/corpus-custody.sh
  corpus_custody_acquire "$ANDENKEN_SESSION_CORPUS" candidate-plan
  corpus_archive_ready "$ANDENKEN_SESSION_CORPUS" candidate-plan
  ./run.sh candidate:sessions:plan --target "$TARGET" --out "$PLAN" \
    --since-kst "$SINCE_KST" --until-kst "$UNTIL_KST"
)
# Only with a complete, verified plan; bind the exact reviewed plan bytes.
PLAN_SHA=$(sha256sum "$PLAN" | cut -d' ' -f1)
./run.sh candidate:sessions:build --plan "$PLAN" --plan-sha "$PLAN_SHA" --target "$TARGET"
./run.sh candidate:sessions:measure --target "$TARGET"
```

Use the authority's managed-input readiness procedure for the plan. The build wrapper takes the sync flock, then real archive FD 8, runs owner preflight/form and verifies inherited custody before writing or embedding. Do not prelock FD 8 and then stack the build wrapper, invoke the builder directly, or bypass a refusal. Replan on input/code/policy drift. Resume only the same failed candidate with matching pins and the supported `--resume`; do not convert an append into a rolling refresh. Verify rows, dimension, stamps, FTS, duplicates, orphans and searches on the new candidate before claiming it works.

## Garden

- Pin the Garden revision and `ANDENKEN_MD_ROOT=$HOME/repos/gh/notes/content`, with `ANDENKEN_MD_PROFILE=ollama-bge-m3-1024` and the explicit Andenken data root for the verified generation. Use `./run.sh estimate:md` → `./run.sh sync:md` → `./run.sh verify md`. Stop if a trivial Git delta appears as a new corpus or if the root, manifest, model or revision differs. A separate fresh baseline is required when stable source provenance cannot be preserved; do not rewrite stored paths by hand.

## Deploy — one layout on every machine (GLG, 2026-12-07)

Original sessions live only on Cyborg (`~/repos/gh/session`). Every machine — Cyborg included — reads the **same path**, `~/repos/gh/andenken/data` (Andenken's default root). Verification and remote readers still pin `ANDENKEN_DATA` explicitly. Other machines receive **only the DB set**.

| Step | Command | Result |
|---|---|---|
| Install a verified generation on Cyborg | `scripts/deploy-db.sh --from <assembled root> local` (the root holds all seven entries; copy `session-policy.json` in from the current `data/`) | Replaces the DB set in Cyborg `data/`; the old generation is **deleted, not kept**. Then delete the candidate/assembled copies. |
| Send to an authorized machine | `scripts/deploy-db.sh oracle` | DB-only receipt at the same path. Checks both DBs and runs provider-free recent; does not change the remote reader's environment. |
| Preview | `scripts/deploy-db.sh --dry-run <target>` | Prints the set, file count, size and set SHA; copies nothing. |

- **DB set (all seven required):** `sessions.lance`, `session-manifest.json`, `durable-manifest.json`, `s0-held.json`, `session-policy.json`, `md.lance`, `md-manifest.json`. `openclaw.lance`, `recalls.jsonl` and locks are never touched. The receiver half is `scripts/deploy-db-install.sh`, piped over ssh.
- **Per target:** check space and independently confirm that readers and writers are stopped. Stage in a private unique directory, verify SHA-256 and run the staged smoke. The receiver also refuses obvious activity or a held sync lock (exit 75). It moves old entries aside, installs the new set, verifies hashes and repeats the live smoke; a failed check restores the old set and removes newly introduced entries (18 checksum/move, 19 smoke/settings, 20 rollback failure). Local install atomically writes the two profile settings after successful search; DB-only install never edits remote `~/.env.local`. Old entries are removed only on success. **The multi-entry swap is not atomic:** a hard interruption may require manual recovery from `.old-*`; process/lock probes cannot prove quiescence.
- **Query policy:** Cyborg uses local Ollama. On a remote DB-only replica use Andenken [v2026.12.7](https://github.com/junghan0611/andenken/releases/tag/v2026.12.7) or a verified successor and follow `probes/hosted-query/README.md` in that checkout. `openrouter-bge-m3-1024` is a store identity, not a query runtime. Hosted queries use the separate `openrouter-bge-m3-query-1024` identity, an explicit compatibility attestation per axis, a query-only credential and the exact SHA-256 of operator-approved public query text. A human can approve a one-shot public query without reinstalling; agents must not self-approve, hash private queries, or route arbitrary input to the hosted service. Hosted authorization is query-only, not a fallback or permission to build or upload a corpus. Without it, `--mode recent` remains provider-free; it is not semantic search.
- A deployment request naming the hosts authorizes that DB replacement, not credential setup or compatibility attestation. Only an operator-approved exact public smoke on an already attested set may use `--hosted-query TEXT`. The attestation is a separate human TTY step of Andenken, not an enabler for general remote search. Remote consumers use the settings in the Andenken contract explicitly; a DB-only install alone does not make the default hosted query interface usable.

## Verify the interface on each destination

For a two-axis consumer, assemble a new isolated root containing the verified `sessions.lance` + `session-manifest.json` + matching `durable-manifest.json` state, and `md.lance` + `md-manifest.json`. A process has one `ANDENKEN_DATA` root, not one per axis. Copy the matched artifacts without merging Lance directories or rewriting manifest entries. Compare SHA-256 before/after and test from this common root before distribution. Do not point readers at just one of the two original candidate roots and call both axes active.

Record independent outcomes for **built → delivered → DB verified → query usable**. A clean checksum or `status:contract --json` with `ready` is not a live query. On a DB-only replica, run `./run.sh verify sessions --db-only` and `./run.sh verify md --db-only` against the explicit replica root with `ANDENKEN_ENV_MODE=process-only` and `ANDENKEN_DB_ONLY=1`. Check stored data, stamps, row count, dimension, duplicates, vector sample and native FTS without requiring every original file. Keep strict original-file verification on Cyborg. Do not run the strict orphan check on a DB-only receiver and report that it passed.

| Audience | Entry point and acceptance |
|---|---|
| Any harness with shell access (Pi, pi-durable, Claude Code, Codex) | Use the linked `semantic-memory` executable directly: `search-sessions` and `search-md`, against an explicit verified `ANDENKEN_DATA` root and the matching profiles. First confirm what source/dependencies the wrapper runs from `~/repos/gh/andenken`. |
| Pi with native tools | In a fresh, correctly configured process, use `session_search` and `knowledge_search` only if those tools are present and actually wired to the verified generation. Verify both tools; use the skill CLI on surfaces without these tools. |
| Replica without a verified query runtime | Do not claim semantic/hybrid search. Sessions `search-sessions --mode recent` can read stored signals without embedding; it is not a semantic match or BM25 query. Check actual invocation with a known project/date and current provider/stamp configuration. There is no general no-embedding Garden query CLI in the current contract. |

For consumer checks, start a clean process with `ANDENKEN_ENV_MODE=process-only`, explicit `ANDENKEN_DATA`, `ANDENKEN_SESSION_PROFILE` and `ANDENKEN_MD_PROFILE` as appropriate, and `ANDENKEN_DISABLE_RECALL_TRACKING=1`. Pin the correct code/dependencies (and built Pi extension when used). Probe the local BGE runtime/digest before a semantic query. Use one known safe anchor per axis (inside the declared KST window for sessions) to prove routing and actual output, not ranking quality. On Cyborg, confirm one selected session hit opens the expected original excerpt. On DB-only sessions replicas omit `--with-excerpt`; original context requires approved access to the Cyborg archive. Report which command actually worked, what is unavailable on the receiving machine, and whether the default reader was changed.
