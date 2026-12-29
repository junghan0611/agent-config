---
name: commit
description: "Read this skill before making git commits"
---

Create a git commit for the current changes using a concise Conventional Commits-style subject.

## Format

`<type>(<scope>): <summary>`

- `type` REQUIRED. Use `feat` for new features, `fix` for bug fixes. Other common types: `docs`, `refactor`, `chore`, `test`, `perf`.
- `scope` OPTIONAL. Short noun in parentheses for the affected area (e.g., `api`, `parser`, `ui`).
- `summary` REQUIRED. Short, imperative, <= 72 chars, no trailing period.

## Notes

- Body is OPTIONAL. If needed, add a blank line after the subject and write short paragraphs.
- Do NOT include breaking-change markers or footers.
- Do NOT add sign-offs (no `Signed-off-by`).
- Do NOT add AI attribution (no `Generated with Claude`, `Co-Authored-By: Claude`, etc.). Keep the log clean.
- Device/garden-id line — only if your operator's AGENTS.md asks for it; otherwise skip this bullet and the next two. Add a plain body sentence for the work device and known participating garden IDs: `Worked on <device> with <garden-id>, <garden-id>.` Read the device from `~/.current-device`; this names the current work environment, not every participant's machine. It is a trail back to the conversations and an expression of responsibility and thanks, not model attribution or a `Key: value` trailer.
- List your own garden ID when known, then the IDs of siblings already known to have taken part in this change (including discussion or review). IDs only: no model names. Never search sessions or records just to fill this list; omissions are fine and do not block a commit.
- If no IDs are known, write `Worked on <device>.` using the actual device value. If the device file is unavailable, omit the device rather than guess; write `Worked with <garden-id>, <garden-id>.` when IDs are known. If neither is known, omit the sentence. Do not rewrite old commits to backfill it.
- Commit only by default. Push only when the user explicitly requests `push` or `commit + push` in the
  current session. A commit request alone never implies push; commits may be batched before one
  push (so the agenda timeline, if installed, stays useful).
- If it is unclear whether a file should be included, ask the user which files to commit.
- Treat any caller-provided arguments as additional commit guidance. Common patterns:
  - Freeform instructions should influence scope, summary, and body.
  - File paths or globs should limit which files to commit. If files are specified, only stage/commit those unless the user explicitly asks otherwise.
  - If arguments combine files and instructions, honor both.

## Steps

1. Infer from the prompt if the user provided specific file paths/globs and/or additional instructions.
2. Review `git status` and `git diff` to understand the current changes (limit to argument-specified files if provided).
3. (Optional) Run `git log -n 50 --pretty=format:%s` to see commonly used scopes.
4. If there are ambiguous extra files, ask the user for clarification before committing.
5. Stage only the intended files (all changes if no files specified).
6. Run `git commit -m "<subject>"` (and `-m "<body>"` if needed).
7. If the user explicitly requested push in the current session:
   - verify the current branch, upstream and worktree state;
   - use an ordinary push only — never force, bypass hooks or set an unsafe override;
   - after push succeeds, stamp the agenda as described below (only if the `agenda` skill is installed; else skip).

## Post-push — agenda stamp (required when the `agenda` skill is installed)

Skip the stamp if `agenda-stamp.sh` is not found at either path in step 2; report the skip in one line. Do not look elsewhere or create the script.

The commit is the agent's job; **the user decides whether and when to push**. An explicit push request
authorizes the agent to execute it. Never infer push from a commit request alone. Once a requested
push succeeds, stamp it so the agenda link resolves. Do not stamp local-only commits — the link may
break.

```bash
# 1. Collect commit info
REMOTE=$(git remote get-url origin)
REPO_URL=$(echo "$REMOTE" | sed -E 's|git@github(-[a-z]+)?\.com:|https://github.com/|;s|\.git$||')
REPO_NAME=$(basename "$REMOTE" .git)
REPO_TAG=$(echo "$REPO_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[-.]//g')  # lowercase org tag
SHA=$(git rev-parse --short HEAD)
MSG=$(git log -1 --pretty=%s)

# 2. Agenda stamp (with commit link)
SCRIPT="$HOME/.pi/agent/skills/pi-skills/agenda/scripts/agenda-stamp.sh"
[ -x "$SCRIPT" ] || SCRIPT="$HOME/.claude/skills/agenda/scripts/agenda-stamp.sh"  # per-harness fallback
if [ "$(<"$HOME/.current-device")" = oracle ]; then
  export AGENDA_FILE="$HOME/org/botlog/agenda/20260227T160847--agent-agenda__agenda_oracle.org"
fi
"$SCRIPT" \
  "${REPO_NAME}: ${MSG} [[${REPO_URL}/commit/${SHA}][${SHA}]]" \
  "pi:commit:${REPO_TAG}"
```

Notes:
- Multiple sequential commits → stamp only the last one.
- If stamping reports `agenda-busy` (exit 75), no entry was written; retry only the stamp later. For another error or a missing receipt, check the intended agenda file first and stop if the outcome is unclear. Never repeat the successful push or write the agenda by another route.
- For **release tags** (not commits), the stamp uses `pi:release:` — see the `tag-release` skill.
