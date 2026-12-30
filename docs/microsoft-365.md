# Microsoft 365 integration

The [`m365` work-tier skill](../skills/m365/SKILL.md) is the repository's Microsoft 365 entry point for native Claude Code, native Codex, Pi and pi-durable. It uses the administrator-approved Entra app through the [PnP CLI for Microsoft 365](https://pnp.github.io/cli-microsoft365/) for Microsoft 365 reads, requested writes and local mail filing. The skill's capability table is the command entry point. Delegated consent enables an API operation; the signed-in account still needs access to the target resource. Skill discovery does not prove that a harness can access work data.

Cyborg's host shell has verified Outlook Inbox and a calendar window, Teams chat and channel reads, SharePoint document libraries and folder listing, Excel worksheet listing, and To Do lists and tasks. The operator also confirmed To Do writes in use. The operations coordinator confirmed that the running pi-durable shell resolves `m365` through pnpm, reports v12.0.0, and has a work connection. The API reads still need verification inside that session, and Pi needs its own connection and read checks. A successful request with zero appointments, folder items or tasks is a valid read.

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
2. When the operator approves linking, run `./run.sh setup:links --profile work` from this revision of the checkout. It links the skill, not the CLI or credentials. See [native skill discovery](#native-skill-discovery-before-connector-cutover) for the exact paths and acceptance check.
3. Reuse the existing approved app and tenant. If the IDs are needed, check internal setup records or Microsoft Entra admin center → **App registrations** → the approved app → **Overview** for **Application (client) ID** and **Directory (tenant) ID**. Do not use an Object ID. If the administrator and tenant permit device-code login, start it yourself from the Oracle terminal and complete it in an approved work browser. If that route is blocked, confirm the approved browser or other interactive route with the administrator. Keep device codes, account details, and credential material out of agent messages and logs.

   ```bash
   m365 login --authType deviceCode --appId '<client-id>' --tenant '<tenant-id>'
   ```

4. Verify `command -v m365`, `m365 version`, and `m365 status` separately in Pi and pi-durable. The two shells can inherit different `HOME`, `PATH` and user D-Bus environments on the same host. Compare the active connection with the expected account locally and record only whether it matches. Start with one count-only metadata request within the agreed test scope per harness, then run the other relevant probes. If either shell cannot see the executable or credential store, check that shell's environment before retrying.

## Mail filing and harnesses

The `m365` skill contains the Outlook triage, local EML/MSG inspection, attachment recovery and project filing procedures. Microsoft Graph [MIME export](https://learn.microsoft.com/graph/outlook-get-mime-message) was verified for one selected message with an attachment. The pinned offline parser inspected the file and its attachment extractor passed a dry run. Pass approved artifacts to the receiving project through its existing filing workflow.

## Native skill discovery before connector cutover

1. Link with `./run.sh setup:links --profile work` only after approval. Expect `~/.claude/skills/m365/SKILL.md`, `~/.pi/agent/skills/pi-skills/m365/SKILL.md` (also used by pi-durable), and `~/.codex/skills/m365/SKILL.md` to resolve to the same file in this checkout. The existing Pi/Claude links are unchanged. Work adds **only** the `m365` link to Codex's default skill directory; `core` adds none and `full` still links the full set. The installer preserves occupied paths and won't follow a foreign symlinked parent; inspect a `DONE (partial)` result. For a native Codex session using a custom `CODEX_HOME`, first confirm its effective skill root; this command does not write there.
2. In each planned native Claude Code and Codex session, inspect the skill catalogue and check that `m365` is the shared skill, not a vendor action with the same label. Run `command -v m365` and `m365 version` there. Do not query Microsoft 365 for this smoke test. The prior Oracle native Codex catalogue lacked `m365`; a link test does not establish what a running session loads. Stop before connector cutover if the shared replacement is missing or a required workflow isn't supported by it.

## Opt-in native connector policy

The examples below are **not loaded by setup**. Use only after step 2 and separate rollout approval. They do not change Pi, pi-durable, the Claude ACP overlay, OpenClaw, account connections, or Microsoft Entra consent. Do not change the default harness configs or use global plugin/app toggles or tool-level permission denies for this rollout.

| Native harness | Candidate | What is excluded |
|---|---|---|
| Claude Code terminal | [`claude/m365-off.settings.json`](../claude/m365-off.settings.json), passed as `claude --settings /absolute/path/to/claude/m365-off.settings.json` on a separately approved launch. If the launch already uses `--settings`, merge just these two entries into that settings layer rather than replacing it. | An exact `deniedMcpServers` name (`claude.ai Microsoft 365`, confirm the account's spelling), plus the official `microsoft365.mcp.claude.com` HTTPS endpoint for a locally configured alias. This filters the MCP server **before connecting**, so its tools and server-provided skills aren't loaded; it isn't `permissions.deny`. Other Claude-account connectors can still be fetched. A project-only `/mcp` toggle is narrower and leaves a Disabled row; an account-wide disconnect is not needed. |
| Codex CLI | [`codex/m365-off.config.toml`](../codex/m365-off.config.toml). On approval, put this in the effective `CODEX_HOME` as `m365-off.config.toml` for `codex --profile m365-off`; do not overwrite an existing profile. If a launch already uses a profile, merge only the listed tables into its selected layer, preserving existing settings. | Requests local disablement of the plugins and apps for Outlook Email, Outlook Calendar, SharePoint and Teams; not a verified block for account-installed remote plugins. The plugin IDs cover the observed `@openai-curated-remote` names and the same products in the upstream `@openai-curated` fallback. Setting only `apps.<id>.enabled=false` is insufficient to suppress plugin skills. In Codex 0.180.0, [remote installed-plugin state can override the local plugin flag during the merge](https://github.com/openai/codex/blob/cc8ab2ea5654c15673ca3095fee461c88429a0c3/codex-rs/core-plugins/src/loader.rs#L248-L382). Other plugins that depend on those same app IDs can lose their Microsoft features. Cached bundles or directory entries can remain; these are not active capabilities. |

Sources: [Claude server policy evaluation](https://code.claude.com/docs/en/managed-mcp#how-a-server-is-evaluated) and [where account connectors come from](https://code.claude.com/docs/en/mcp#how-connectors-reach-claude-code); [Codex app config](https://learn.chatgpt.com/docs/config-file/config-reference), [0.180.0 plugin load gate](https://github.com/openai/codex/blob/cc8ab2ea5654c15673ca3095fee461c88429a0c3/codex-rs/core-plugins/src/loader.rs#L813-L873), [curated plugin names](https://github.com/openai/codex/blob/cc8ab2ea5654c15673ca3095fee461c88429a0c3/codex-rs/core-plugins/src/discoverable.rs#L19-L50). The four app IDs came from the Oracle cached `.app.json` manifests; recheck the mapping on version or catalog changes. This is not a policy for Claude Desktop or cloud-host-injected connectors.

### Verify the loader, not a denied call

The isolated checks used temporary homes and no account or network: Claude Code 2.1.358 omitted the synthetic Microsoft-name and endpoint-alias entries and kept an unrelated MCP entry; Codex 0.180.0 parsed all target overrides, left unrelated settings enabled, and listed the shared `m365` skill. Those results do not verify either live account's installed or loaded connectors.

- Before opting in, record the native launch's config scope, a positive control unrelated to Microsoft, and the Microsoft plugin/server/skill inventory. Do not store raw diagnostics. Use the same scope in the next approved session. A missing connector with the wrong login, a failed fetch, or an empty inventory is inconclusive.
- **Claude Code:** after startup discovery settles, check `/mcp` for absence of the target server with the denylist (or Disabled/no connection when using the project toggle), and check that its tools and remote skills aren't advertised. Confirm the positive control and the local `m365` skill. `claude mcp list/get` can health-check servers; don't use them as a blind preflight. Don't attempt a blocked tool call as the test. Use another account connector as the positive control, not just a local MCP server. `--settings` is a per-launch trial: do not assume Entwurf fresh or resume reapplies it. Before merging only the two deny entries into user settings, verify the intended fresh/resume paths and obtain approval. Use the shared skill for supported writes after cutover. A connector exposure check is not a write test.
- **Codex:** check the effective policy for the named plugins/apps, not just the file. The plugin inventory should show the targets inactive or absent, the skill catalogue should contain the local `m365` and no target-plugin skills, and app/tool discovery should expose none of the four connectors' capabilities (`app/list` may still show disabled entries). Keep an unrelated plugin/skill as a positive control; the shared `codex_apps` MCP surface can remain. Verify within the same native launch and profile, including trusted project and CLI overrides. A separate app-server's `config/read` does not prove the TUI's effective profile; 0.180.0 did not accept that profile on the app-server invocation tested. Do not roll out the candidate if target capabilities remain visible or no unrelated positive control is available. No business calls or raw dumps.
- **Rollback:** omit the opt-in Claude settings or Codex profile on the next approved launch. If entries were merged into another layer, restore only those entries to their previous values or absence. For link-only rollback, remove only the work-created Codex `m365` symlink after verifying its target; leave current configuration and other skills intact. Compare the same inventories. Do not disconnect/reconnect accounts, modify grants, or rerun business calls as rollback.
