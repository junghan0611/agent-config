# gog auth — first login and renewal

Use the explicit personal profile for a new machine. Renew an existing grant without widening it. The first-login profile below was used on 2027-01-02; the older renewal procedure was measured on v0.45.0. Scripts are in `scripts/` beside this file.

## First login on a new machine — personal profile

Reuse the operator's existing **Desktop OAuth client**, not another host's account refresh token. Import the original client JSON with `gog auth credentials set '<desktop-client.json>' --client personal`. If the approved source is the existing Oracle client setting, transfer **only** the client JSON in a private temporary file (mode `0600`); a flat stored JSON must be wrapped as `{"installed": {...}}` for import. The import puts the client secret in the destination keyring. Delete the temporary copy; do not use `--insecure`. Oracle's own grant stays unchanged.

On the target machine, with `GOG_ACCOUNT` set to the operator's personal Google account, run this and have the operator approve it in the browser:

```sh
gog auth add "$GOG_ACCOUNT" --client personal \
  --services gmail,calendar,drive,searchconsole,youtube,analytics \
  --drive-scope readonly \
  --extra-scopes https://www.googleapis.com/auth/blogger \
  --force-consent
```

This is the working personal profile: Gmail (`gmail.modify` in the verified grant), Calendar, Drive read-only, Search Console, YouTube read-only, Analytics read-only, and Blogger. Do not replace it with a Gmail-only recipe or the `user` preset. Oracle's older stored service list was `calendar,drive,gmail,searchconsole`; its accumulated grant was wider. Use the explicit profile above for a new host rather than reproducing the accumulated scopes. Drive read-only avoids depending on the old `drive.file` grant that conflicted with `youtube.readonly`.

On Cyborg, Gmail, Calendar, Drive, Search Console, YouTube and Blogger read probes succeeded. Analytics consent was present, but `gog analytics accounts` reported that the OAuth project's Analytics Admin API was disabled. That is a project API setting, not a reason to start OAuth again. On v0.52.0, `gog auth list --check --json --no-input` reported the personal grant valid with the intended scopes. If `auto` uses `pass` and listing is empty while named Gmail reads work, check whether `PASSWORD_STORE_DIR` is a symlink: try its physical path for that command before reauthorizing. Oracle uses the file keyring.

## Renew an existing grant

| Step | Command | Notes |
|------|---------|-------|
| Health | `gog auth list --check --json --no-input` | `valid` per account = refresh-token exchange works |
| Diagnose | `gog auth doctor --check --json --no-input` | keyring, password, client creds, per-token refresh |
| 1. Consent URL | `scripts/reauth.sh <email> start` | Snapshots the grant; reads client + **recorded** services; prints URL with `login_hint` |
| 2. Browser | person opens the URL in the profile signed in as `<email>` | "Google hasn't verified this app" → the small **Continue** link, not "Back to safety". Ends on a failed `http://127.0.0.1:<port>/oauth2/callback?...` page — copy that whole URL |
| 3. Exchange | `! ~/repos/gh/agent-config/skills/gogcli/scripts/reauth.sh <email> finish '<full redirect URL>'` | The **person** runs it (`!` as the very first character in Claude Code; a leading space sends it as chat). Keep the URL whole: its `scope` param is the grant receipt |
| 4. Verify | `scripts/reauth.sh <email> verify` | `REAUTH OK` = valid, `created_at` moved, services kept, no granted scope lost |
| 5. Oracle | `scripts/push-token.sh <email> oracle` | Backs up the remote keyring, imports, checks host gog **and** `~/openclaw/bin/gog`; temp files deleted both sides |
| 6. Reminder | move the work reminder to renewal + 11 weeks | `gog calendar update <cal> <eventId> --scope all --from … --to …`. Not `--scope future`: in v0.45.0 it only ended the old series (exit 0, no new one) |

## Why each piece is there

- **Never let `--services` default.** Its default `user` is 22 services in v0.45.0; on the work account that adds 9 scopes (adwords, youtube, photos, meet…) and can make consent fail. `reauth.sh` passes the account's recorded list.
- **`--force-consent` is required** to renew a still-valid grant. Without `prompt=consent` Google may skip consent and return no refresh token (`no refresh token received`).
- **Two-step `--remote`**: step 1 saves PKCE state keyed on client + scopes + force-consent, so step 2 must repeat the same flags — the script does.
- **`include_granted_scopes=true`** is sent by default (full drive/gmail modes), so scopes granted earlier but not requested now survive. Google's redirect `scope` list shows the real grant; `gog auth list` shows only the **requested** set right after login and catches up after the next use.
- The agent does not type the authorization code; the person pastes it into `finish`.

## Accounts

**Work expires on a cycle**: observed 2026-02-25 → 2026-05-24 (88 days) `invalid_grant`. The next grant (reminder created 05-24) was replaced on 08-07 after 75 days — whether it had expired is not recorded. Renewed 2026-10-17 → 88 days is 2027-01-13; the reminder is set for 2027-01-02 (11-week cadence, email 7 days ahead).

**Do not blindly renew the old personal grant this way.** On 2026-10-17, Google returned `400 invalid_request` when accumulated `drive.file` and `youtube.readonly` were combined. The error left local auth unchanged. Leave a valid grant alone; if it needs to be recreated, use the explicit personal profile above and verify the resulting scopes. Since v0.49.0, `gog auth add --no-include-granted-scopes` allows a retry with only the explicitly selected scopes if Google still rejects merged consent. This is a recovery option, not part of the tested first-login command; keep the same flags in both steps of remote auth.

**Oracle** shares one `~/.config/gogcli` between the host and the bot containers (rw mount, `nixos-config/ORACLE.md`), so one import serves both. Its keyring password is the host's own `GOG_KEYRING_PASSWORD` in `~/.env.local`; export/import re-encrypts, so the two hosts' passwords need not match. Oracle's personal token is a separate grant (2026-07-20, 4 services) — do not overwrite it from here.

## Other auth commands

```bash
gog auth status                          # config path, keyring backend, default account
gog auth services                        # services → scopes table of this binary
gog auth credentials list                # OAuth clients (personal, work)
gog auth tokens export <email> --out F   # secret file — prefer push-token.sh
```
