---
name: m365-web
description: Teams 채팅, Outlook 메일, SharePoint 파일을 웹 세션 기반 CLI로 조회. Microsoft 365 협업, 일정, 로그인과 새 기기 설정에 사용. 회사 정보·토큰 보호와 명시적 쓰기 승인을 지킨다.
---

# Microsoft 365 web — Teams, Outlook, SharePoint

Three separate third-party CLIs, one workflow; this is **not Microsoft Graph OAuth**. They capture browser bearer tokens and use web endpoints, some private and subject to change. Follow applicable company policy; do not repeatedly ask for separate approval when GLG requests a read. Do not read, print, share, commit, or copy tokens/cookies; sessions and browser profiles contain credentials. Do not put workplace content in public repos, garden, external AI tools or logs without approval. Never send, delete, move, mark read or change meetings without the user's explicit instruction. Default to narrow read-only queries; ask before reading personal conversations or broad mailboxes.

## Current local installation

- Teams: `~/repos/3rd/teams-access`, commit `76d7bd57e42480dd55e779a83907152f927b9975`.
- Outlook: `~/repos/3rd/outlook-access`, commit `06679d920b558be6fd8edd6f6b969ad534b4a34e`.
- SharePoint: `~/repos/3rd/sharepoint-access`, commit `9aeeb1174a44e7c5e33af9b75a1f5dabf7a1dbdb`.
- Cyborg, 2026-11-30: all three matched upstream `origin/master` at the SHAs above. Outlook and SharePoint were rebuilt (`npm ci`, `npm run build`); all three passed `--help` and `npm test` (Teams 136 / Outlook 466 / SharePoint 300). Use Node >=22.12 and a supported Chromium browser. Edge was verified for Teams and Outlook with the local patch below.
- On NixOS the local checkouts carry an **uncommitted** modification to `src/auth/browser-capture.ts` (SharePoint: `src/auth/capture.ts`): choose `executablePath` from `TEAMS_CLI_BROWSER_PATH` / `OUTLOOK_CLI_BROWSER_PATH` / `SHAREPOINT_CLI_BROWSER_PATH` when set, otherwise retain `channel: opts.chromeChannel`. Build again after changing. This patch is not yet packaged; do not assume a fresh clone has it.
- Before updating, check `git status --short` and compare local changes with upstream. Use a fast-forward pull; if upstream changed the same file, preserve and review the browser patch after merging, then rebuild and test. Do not reset away local changes.
- Cyborg live checks, 2026-11-30: Teams initially returned `401 auth_required`, Outlook `AUTH_NO_REAUTH` (expired). After separate interactive Edge logins, chat list and mail ID reads passed. SharePoint `libraries` passed on its existing session; no SharePoint login was needed. This is not proof of write access, session lifetime, or another host’s authentication.

## Commands

```bash
T="$HOME/repos/3rd/teams-access/dist/cli.js"
O="$HOME/repos/3rd/outlook-access/dist/cli.js"
S="$HOME/repos/3rd/sharepoint-access/dist/cli.js"
node "$T" --no-auto-reauth list-chats --limit 1 >/dev/null
node "$O" --no-auto-reauth list-mail --top 1 --select Id >/dev/null
node "$S" --host <company-sharepoint-host> libraries >/dev/null
```

Output can include sensitive content and identifiers. Minimize scope; do not redirect to shared `/tmp`, repository files, or durable agent logs. Never publish raw output. CLI help documents current flags. Teams `auth-check` only probes Graph; it does not establish chat token health. Outlook auth status can report `expired` even with exit code zero, so check the status or use the minimal read above. SharePoint `auth-check` and `health-check` include write probes; use `libraries` for read-only checks.

## Login / new machine

Follow applicable company policy when using this third-party session capture. Do not copy session files between machines; sign in interactively on the target device. After installing the pinned checkouts and applying the local executable-path patch above:

```bash
TEAMS_CLI_BROWSER_PATH="$(command -v google-chrome)" node "$T" login
OUTLOOK_CLI_BROWSER_PATH="$(command -v google-chrome)" node "$O" login
SHAREPOINT_CLI_BROWSER_PATH="$(command -v google-chrome)" node "$S" --host <company-sharepoint-host> login
```

On Cyborg, use `command -v microsoft-edge` instead of `command -v google-chrome` for the verified Teams and Outlook login path. These commands open a separate browser profile, not the existing Teams-for-Linux session. The human enters credentials; never ask them to paste passwords, tokens, cookies or raw login logs. Teams may need extra audience capture; consult upstream README. Avoid diagnostic tracing: Teams diagnostic logs can contain workplace URLs and identifiers. `~/.teams-cli/`, `~/.outlook-cli/` and `~/.sharepoint-cli/` hold sensitive tokens, cookies and browser state; protect them. SharePoint company-site and personal OneDrive hosts differ; verify the destination and do not treat an empty listing as proof of no files. Authentication may expire and require re-login. Never assume browser login implies company approval for this use.

## Emacs

`teams4e` uses Graph by default and cannot use these private web endpoints directly. An adapter is not yet implemented; do not claim real Teams is connected in Emacs.
