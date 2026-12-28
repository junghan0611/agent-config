# Microsoft 365 integration

The [`m365` work-tier skill](../skills/m365/SKILL.md) is the repository's Microsoft 365 entry point. Pi and pi-durable use [PnP CLI for Microsoft 365](https://pnp.github.io/cli-microsoft365/) with the same administrator-approved Entra app. The skill uses Microsoft Graph reads and local mail filing. Each operation also depends on the signed-in account's access to the target resource.

Cyborg's host shell has verified Outlook Inbox and a calendar window, Teams chat and channel posts, SharePoint document libraries and folder listing, Excel worksheet listing, and To Do lists and tasks. The operations coordinator confirmed that the running pi-durable shell resolves `m365` through pnpm, reports v12.0.0, and has a work connection. The API reads still need verification inside that session, and Pi needs its own connection and read checks. A successful request with zero appointments, folder items or tasks is a valid read.

## Set up another machine

1. Run `command -v m365` and `m365 version` in a local shell. Cyborg was tested with PnP CLI v12. Azure CLI is used for app registration and verification.
2. Reuse the approved app's client ID and tenant ID from internal setup records. Sign in on that machine with the work account and a method permitted by the tenant. Keep the connection with the operating-system user that runs the harness. [CLI sign-in options](https://pnp.github.io/cli-microsoft365/cmd/login/)
3. In both Pi and pi-durable, check `m365 status` and run the count-only probes below. An empty collection still confirms a successful request. Use a SharePoint site the work account can access if the root site is unavailable.

```bash
m365 request --url '@graph/me/mailFolders/inbox/messages?$top=1&$select=id' --query 'length(value)'
m365 request --url '@graph/me/events?$top=1&$select=id' --query 'length(value)'
m365 request --url '@graph/me/chats?$top=1&$select=id' --query 'length(value)'
m365 request --url '@graph/sites/root/drives?$top=1&$select=id' --query 'length(value)'
m365 request --url '@graph/me/todo/lists?$top=1&$select=id' --query 'length(value)'
```

Keep credentials, tenant configuration, and workplace content out of this public repository, shared transcripts, session embeddings, and public exports. Authenticate locally on each machine. Writes require explicit user instruction.

## Oracle over SSH

On 2026-12-28 the operator successfully signed in from Oracle using this one line **in the already provisioned work environment**:

```bash
m365 login --authType password
```

This is an observed Oracle procedure, not a general login default. It requires the approved Entra app and tenant to be configured, the required work-account inputs to be supplied by the approved local setup, and company policy to permit password authentication for that account and operation. The bare command does not provision those inputs. Run it yourself in the Oracle terminal under the same Unix user as the harness; do not put credentials in command-line examples, shared logs, or agent messages. If sign-in requires MFA or is blocked by Conditional Access, stop and use an administrator-approved interactive method; do not weaken policy or copy a login session. [PnP sign-in options](https://pnp.github.io/cli-microsoft365/cmd/login/) · [PnP v12 credential store](https://pnp.github.io/cli-microsoft365/v12-upgrade-guidance/)

Oracle pi-durable resolved CLI v12.0.0 and the skill link, and verified Graph `/me` and an Inbox ID-only query without printing identifiers. The operator separately reported a successful native Pi read of messages and a shared image in one Teams chat, bounded to one KST day. These are different read checks; they do not establish channel access or feature parity in both harnesses.

### If the host is not yet provisioned

1. Make the `m365` CLI available to the Unix user that owns the Pi and pi-durable sessions. Use the host's package deployment when it manages global tools. For a user-managed pnpm environment, the tested Cyborg version can be installed with `pnpm add --global @pnp/cli-microsoft365@12.0.0`. Check `command -v m365` and `m365 version` in the login shell and in the shell that starts each harness.
2. Once Oracle has this revision of `agent-config`, run `./run.sh setup:links --profile work` from the checkout to expose the work-tier skill. Verify `~/.pi/agent/skills/pi-skills/m365/SKILL.md` and confirm `m365` appears in each harness's skill discovery. The setup profile links the skill and the CLI is installed by the host or user package workflow.
3. Reuse the existing approved app and tenant. If the IDs are needed, check internal setup records or Microsoft Entra admin center → **App registrations** → the approved app → **Overview** for **Application (client) ID** and **Directory (tenant) ID**. Do not use an Object ID. If the administrator and tenant permit device-code login, start it yourself from the Oracle terminal and complete it in an approved work browser. If that route is blocked, confirm the approved browser or other interactive route with the administrator. Keep device codes, account details, and credential material out of agent messages and logs.

   ```bash
   m365 login --authType deviceCode --appId '<client-id>' --tenant '<tenant-id>'
   ```

4. Verify `command -v m365`, `m365 version`, and `m365 status` separately in Pi and pi-durable. The two shells can inherit different `HOME`, `PATH` and user D-Bus environments on the same host. Compare the active connection with the expected account locally and record only whether it matches. Start with one count-only metadata request within the agreed test scope per harness, then run the other relevant probes. If either shell cannot see the executable or credential store, check that shell's environment before retrying.

## Mail filing and harnesses

The `m365` skill contains the Outlook triage, local EML/MSG inspection, attachment recovery and project filing procedures. Microsoft Graph [MIME export](https://learn.microsoft.com/graph/outlook-get-mime-message) was verified for one selected message with an attachment. The pinned offline parser inspected the file and its attachment extractor passed a dry run. Pass approved artifacts to the receiving project through its existing filing workflow.

Treat moving Codex or Claude Code from their existing connectors to the shell CLI as a separate rollout. Compare the full workflows each harness needs and verify them on that harness before changing its connector configuration.
