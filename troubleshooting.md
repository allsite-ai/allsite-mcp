# Troubleshooting

> **Dev pilot only.** Allsite MCP is not yet in production.

| Symptom | Next check |
|---|---|
| “Upload failed. Please check the manifest file and try again.” in Integrated apps | The agent may already be in your organisation. Ask an administrator to open **Agents > All agents** and search for **Allsite**. If it is listed, select **Update in store** and choose the newer ZIP. For a first install, choose **More actions (…) > Add agent**. If validation still fails, check that you selected the original ZIP and that its version is newer than the installed one. |
| 403 or wrong projects | Check the account that opens the project in Allsite. Switch account in the extension or disconnect and reconnect hosted OAuth. Verify organisation, pilot access and project permissions. |
| Windows Account Manager (WAM) returns to the default account | Use **Account → Switch account** first. After every Civil 3D restart, run `ALLSITERELAYSIGNIN`, select the intended Microsoft work account and tenant explicitly and check it again before proceeding. Stop if it switches back. |
| Claude ignores edits | After an update or tray Quit, check **Settings → Developer → Edit Config** for the Allsite entry under `mcpServers`. Back up the [active file](README.md#files-on-windows). With permission, merge only the missing server from the verified setup output, preserving other servers. Quit from the tray, reopen, recheck the live entry and test in a new Chat session. |
| Missing tools or stalled calls | Clear Civil 3D startup, sign-in and modal dialogs. Finish active commands. Check `ALLSITEAIMCPSTART` and run `ALLSITEAIMCPCONFIG` to review repairs. Check job status before any retry. |
| “No Civil 3D is online” | Open the linked original and leave Civil 3D idle. For the Microsoft relay pilot run `ALLSITERELAYSIGNIN` with the same account and tenant as the client. Wait briefly and list layers again. |
| “This layer has no objects in model space. Choose a layer with objects to get its bounds.” | The relay responded. Check the active drawing and choose a populated model-space layer. |
| Standards review link missing | For a saved draft, ask for its latest review link. For a batch, check `allsite_setting_change_status`. If still pending, request the [review link](recipes/standards.md#hosted-civil-api-pilot) and sign in to Allsite. Stop if the preview expired or the project differs. |
| A cited PDF page is missing | Refresh after the public PDF check finishes. If prompted, supply the original PDF and verify the exact quote and PDF page. Automatically fetched copies expire within five days. |
| A scanned table stays under **Review only** | Check the value, column and units on the original page. A text match elsewhere cannot clear an image warning. Supply a searchable original and ask for a revised citation if needed. [Check the PDF](recipes/configure-project-settings.md#check-the-pdf). |
| Copilot reports `TokenFetchFailed` with an app ID mismatch | Have the registration owner check [Microsoft’s MCP OAuth guidance](https://learn.microsoft.com/en-us/plugins/plugin-authentication-oauth). MCP needs **Any Teams app**. For a pilot in the owner's tenant, pair it with **My organization only**. Review the wider app eligibility with IT and keep deployment limited to pilot users. See the [registration checks](docs/m365-admin-checklist.md#check-the-mcp-oauth-registration). |
| Copilot opens but says the project tool is unavailable | Confirm the [installation route](docs/m365-admin-checklist.md#personal-upload-for-an-approved-pilot-user). After deployment, the agent can appear before the action is available. For the organisation copy, reopen it from **Built for your org** in a new chat. For an approved personal upload, use **Add → Open with Copilot**. Ask “List my projects” and choose **Sign in to Allsite Civil** if prompted. |
| How do I confirm a real Copilot read? | In the agent, enter `-developer on`, ask “List my projects” and check **Agent debug info → Executed actions** for `list_projects`. Compare live results with Allsite. If none ran, give [support](mailto:support@allsite.ai) the time, client, install route and version. Keep raw diagnostics, credentials and project data private. |
| Teams upload missing or project lookup fails after installation | Allow time for changes to propagate, reopen Teams on the web and ask “List my projects” in a new agent chat. Check the [admin checklist](docs/m365-admin-checklist.md) before changing plans. |

For support include client and extension versions, time with time zone, tool name and redacted error. Keep drawings, credentials and account identifiers private.

## Relay sign-in

Run `ALLSITERELAYSIGNIN` in Civil 3D. Select the Microsoft work account and tenant used by the hosted client. Verify both after sign-in. The local bridge alone does not establish this connection.

## Claude Code Dev from PowerShell

Use the same Windows account as Civil 3D. Sign in to Claude Code privately. Separately, open the original authorised DWG in Civil 3D with the Dev extension and sign in to Allsite with the project account. If sign-in or an account choice is required, pause for the user. A hosted bridge is unnecessary for this route.

Ask before changing the Claude profile. Use the same Claude profile for setup and the new session. If you use `CLAUDE_CONFIG_DIR`, keep it set in this shell. Check `claude plugin list` first. Skip registration if the correct plugin is already enabled. If the Dev marketplace is already listed by `claude plugin marketplace list`, skip the add command. Stop on any failed command.

```powershell
$market = (Resolve-Path -LiteralPath "$env:LOCALAPPDATA\Allsite\claude-marketplace-installer-dev" -ErrorAction Stop).Path
claude plugin marketplace add "$market"
claude plugin install allsite-civil3d-dev@allsite-installer-dev --scope user
claude plugin list
claude mcp list
```

If the folder is missing, open Civil 3D once with the Dev extension or ask your administrator to repair it. Never substitute the standard installer. Start a new local Claude Code session in the same profile. Safe mode disables installed plugins and strict MCP configuration ignores implicit registrations. For a restricted client, ask the operator to expose the approved desktop tools.

Look for `allsite_civil3d` under `allsite-civil3d-dev`. The package also registers a headless server. Use the desktop server for the open drawing. “Connected” confirms server startup only. Follow the [drawing and project checks](recipes/standards.md#local-dev-extension).

## Missing ribbon options

Try [ribbon setup](README.md#local-windows-plugin) first. If the local bridge is stopped, run `ALLSITEAIMCPSTART` in Civil 3D. To stop it, use `ALLSITEAIMCPSTOP`. For Claude Desktop Chat, review changes with `ALLSITEAIMCPCONFIG`. For plugin setup, confirm the matching marketplace folder exists before using the commands below. Avoid duplicate installations. After setup, restart the client and check the active drawing in a new local session.

For Claude Code on Dev, use [the Dev commands above](#claude-code-dev-from-powershell). The examples below use the standard channel. For Dev, use the matching Dev extension and an authorised test project. Append `-dev` to the marketplace folder and use `allsite-civil3d-dev@allsite-installer-dev` in place of the standard plugin. Keep channels separate.

### Claude Code or Claude Desktop Code tab

Enter these one at a time in Code. If needed, expand the path with PowerShell `Resolve-Path "$env:LOCALAPPDATA\Allsite\claude-marketplace-installer"` and paste the full path in quotes.

```text
/plugin marketplace add %LOCALAPPDATA%\Allsite\claude-marketplace-installer
/plugin install allsite-civil3d@allsite-installer
```

### Codex and ChatGPT desktop

Run in PowerShell with a plugin-capable CLI.

```powershell
codex plugin marketplace add "$env:LOCALAPPDATA\Allsite\chatgpt-marketplace-installer"
codex plugin add allsite-civil3d@allsite-installer
```

If PowerShell blocks `codex.ps1`, check `codex.cmd plugin --help` and use `codex.cmd` for both commands. Leave execution policy unchanged.
