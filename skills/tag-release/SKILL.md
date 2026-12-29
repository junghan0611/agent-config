---
name: tag-release
description: "Cut an OpenClaw-style CalVer snapshot tag AND publish the matching GitHub Release. Tag loop = collect commits + closed NEXT.md items, move them to CHANGELOG.md, remove only those closed items from NEXT.md, then pre-flight/tag/push/gh-release/stamp when explicitly requested. The GitHub Release is REQUIRED — the user reads release notes on github.com, so a tag with no release is an unfinished cut. Attaching build artifacts is the optional part. Not SemVer/deploy; doc/ops repos tag too. ROADMAP.md is optional/manual. Triggers: 태그 박자, 릴리즈 컷, 릴리즈 노트, changelog 정리, NEXT 비우자/갈무리, cut a release/tag, publish release, vYYYY.M.D[-suffix]."
---

# tag-release — CalVer snapshot for NEXT → CHANGELOG

## API

| Phase | Do | Stop when |
|---|---|---|
| Prepare | choose `TAG`; update `CHANGELOG.md`; trim migrated closed items from `NEXT.md`; review `README.md`; gate; commit via `commit` skill | before Make |
| Make | only after an explicit tag-release request/approval: pre-flight, tag, push, **`gh release create`**, stamp | after the release is live on github.com + stamp |
| After | report optional follow-ups | `ROADMAP.md` is manual if present |

## Model

This is a **tag loop**, not a package release. Daily work accumulates through the
`commit` skill; occasionally closed work moves from volatile `NEXT.md` into durable
`CHANGELOG.md` and gets a CalVer bookmark.

```
commits + closed NEXT items -> CHANGELOG ## Unreleased
  -> promote to ## vYYYY.M.D[-suffix]
  -> remove only migrated closed items from NEXT.md
  -> pre-flight -> tag/push -> gh release create -> stamp
```

Rules:
- Tag format: if the repo already has a tag convention, follow it; otherwise `vYYYY.M.D[-suffix]`. Same-day follow-ups are normal: `v2026.6.12`, `v2026.6.12-fix.1`, `v2026.6.12-docs.2`.
- Suffix is free-form follow-up text, not SemVer prerelease pressure.
- `CHANGELOG.md` = past / what closed. `ROADMAP.md` = future / where to go, optional and manual.
- Do not create a `docs/archive` graveyard just to hide closed NEXT items. Detailed docs are fine if reachable from `AGENTS.md`, `README.md`, `NEXT.md`, or workspace SSOT pointers.
- **A tag without a GitHub Release is an unfinished cut, not a style choice.** The user reads release notes on github.com — that page, not `CHANGELOG.md`, is where a cut becomes visible. `git push origin "$TAG"` creates no release; `gh release create` does. If a previous tag has no release, backfill it in the same session and say so.
- Release notes contain the CHANGELOG section for that tag, without re-summarizing. Like `entwurf-release`, extraction joins wrapped continuation lines within paragraphs/list items: GitHub release bodies render source newlines as line breaks, unlike file views. Only whitespace may change; fenced code, blank-line boundaries, headings, quotes, tables and explicit Markdown hard breaks are preserved.
- Preserve the repository's CHANGELOG source style (hard-wrapped or unwrapped); do not reflow older sections. Soft-wrap only the extracted release notes, never the source file.
- **Attaching build artifacts is optional and off by default.** Source tarballs are auto-attached by GitHub. Add `--attach` only for a binary a user cannot produce themselves; never attach gitignored build output as if it were reviewed.
- Boundary truth is `git log <baseline>..HEAD`; date-based `gitcli log` is only a readable timeline aid.
- Update `CHANGELOG.md` and `NEXT.md`, and correct verified drift in `README.md` during Prepare. No automatic `ROADMAP.md` / `AGENTS.md` edits. No unsolicited tag-release; Make runs only on an explicit user request/approval. Never `--no-verify`.

## Prepare — no tag, no push

1. **Choose tag**
   - Base `TAG=vYYYY.M.D`; for “앗차”/same-day follow-up use `vYYYY.M.D-fix.1`, `vYYYY.M.D-cleanup.1`, etc.
2. **Find baseline**
   - `BASELINE=$(git describe --tags --abbrev=0 2>/dev/null || true)`.
   - If listing tags, use `git tag --sort=-version:refname` (never lexical `sort`) to avoid numeric-date misordering. With multiple free-form same-day suffixes, this is not publication order or stable release chronology; consumers needing a total order must carry an explicit ordered identifier.
3. **Collect changes**
   - Exact: `git log ${BASELINE:+$BASELINE..}HEAD --oneline`.
   - Optional: `gitcli log` from the baseline date for human timeline only.
4. **Update `## Unreleased`**
   - Sources: notable commits + closed `NEXT.md` items.
   - Past tense; breaking -> features -> fixes, or domain groups for meta repos.
   - Review the actual Markdown source before publishing; do not reflow older sections merely for style.
   - Append; do not rewrite old sections. Create `CHANGELOG.md` if absent.
5. **Promote**
   - Rename filled `## Unreleased` to `## $TAG`; create a fresh empty `## Unreleased` above.
   - Title suffix allowed: `## v2026.6.12 — 문서 구조 재정렬`.
6. **Trim `NEXT.md`** (skip if the repo has no `NEXT.md`)
   - Remove only closed items just migrated to `CHANGELOG.md`.
   - Keep active blockers / next moves / unstarted work. Refresh top pointer so it is not stale.
7. **Review `README.md` against the release candidate**
   - Check the entry points a new reader would use: quickstart commands, supported runtimes, links, and inventory claims. Cross-check with the tracked tree and the current CLI/docs contract; do not turn a source check into a live setup.
   - Fix concrete stale claims or broken pointers. If a correction requires a policy decision or a broader rewrite, raise it with the operator before tagging. If the README is current or absent, say so and move on; do not add release notes to it just to create a diff.
8. **Gate + commit**
   - Run repo check (`nix flake check` for nix repos; otherwise normal check if present).
   - Commit release-prep files via `commit` skill, e.g. `chore(release): prepare v2026.6.12-fix.1`.
   - Continue to Make only if the current request/approval explicitly includes tagging/release execution; otherwise stop here.

## Make — after user approval

Pre-flight; abort on first failure:

```bash
TAG="v2026.6.12-fix.1"
git diff-index --quiet HEAD --
test -z "$(git tag -l "$TAG")"
test -z "$(git ls-remote --tags origin "$TAG")"
grep -qE "^## $TAG([[:space:]]|$)" CHANGELOG.md  # exact tag heading at line start, optional title suffix. (grep, not awk positional fields — bare \$N positionals get stripped when this skill is injected into an agent context)
git push --dry-run origin HEAD
```

Publish after pre-flight:

```bash
git tag "$TAG" && git push origin HEAD && git push origin "$TAG"
```

Release — **required, same breath as the push.** Extract and soft-wrap the section (whitespace-only guard); the title is that heading's own text. Missing/empty section or extractor failure aborts before publication:

```bash
NOTES=$(mktemp)
SCRIPT="$HOME/.pi/agent/skills/pi-skills/tag-release/scripts/release_notes.py"
[ -f "$SCRIPT" ] || SCRIPT="$HOME/.claude/skills/tag-release/scripts/release_notes.py"
[ -f "$SCRIPT" ] || SCRIPT="{baseDir}/scripts/release_notes.py"  # last resort for other harness installs
TITLE=$(python3 "$SCRIPT" CHANGELOG.md "$TAG" "$NOTES") || exit 1
test -s "$NOTES" || exit 1
gh release create "$TAG" --title "$TITLE" --notes-file "$NOTES"
gh release view "$TAG" --json url -q .url          # receipt: paste this to the user
```

Offline regression: `python3 "$(dirname "$SCRIPT")/test_release_notes.py"`.

Optional, only when asked: `--attach <file>` for a binary a user cannot build, `--latest=false` for a backfill, `--draft` when the user wants to read before it is public.

Backfill a tag that was pushed without a release (same extraction, no new tag):

```bash
gh release create "$OLDTAG" --title "$TITLE" --notes-file "$NOTES" --latest=false
```

Stamp after successful remote push — only if the `agenda` skill is installed (`agenda-stamp.sh` exists at one of the two paths below); otherwise skip and say so in one line:

```bash
SCRIPT="$HOME/.pi/agent/skills/pi-skills/agenda/scripts/agenda-stamp.sh"; [ -x "$SCRIPT" ] || SCRIPT="$HOME/.claude/skills/agenda/scripts/agenda-stamp.sh"
REPO=$(basename "$(git remote get-url origin)" .git); RTAG=$(echo "$REPO" | sed 's/[-.]//g')
URL=$(git remote get-url origin | sed -E 's|git@github(-[a-z]+)?\.com:|https://github.com/|;s|\.git$||')
if [ "$(<"$HOME/.current-device")" = oracle ]; then
  export AGENDA_FILE="$HOME/org/botlog/agenda/20260227T160847--agent-agenda__agenda_oracle.org"
fi
"$SCRIPT" "${REPO}: tag ${TAG} [[${URL}/releases/tag/${TAG}][${TAG}]]" "pi:release:${RTAG}"
```


## Failure

- Hook block: fix the diff; no bypass. A stamp error does not undo a published release. For `agenda-busy` (exit 75), retry only the stamp later. For other errors or a missing receipt, inspect the intended agenda file first and stop if the outcome is unclear.
- Wrong local unpushed tag: `git tag -d "$TAG"`, fix HEAD, redo. Wrong pushed tag: report to the user.
- `gh release create` fails after the tag is pushed: the tag is live and the cut is **not** done. Fix and re-run the release step alone — do not delete or move the tag. Wrong notes on a live release: `gh release edit "$TAG" --notes-file <fixed>`.
