# Allsite MCP

> **Dev pilot only.** Allsite MCP is not yet in production.

Allsite helps civil designers grade sites, build corridors and design services in Autodesk Civil 3D. Model Context Protocol (MCP) lets an agent inspect drawings, query projects and invoke design workflows through named tools.

**Start with [operating rules](AGENTS.md).** Ask permission before changing client settings. Choose one route, check `tools/list` and verify the account with a read. Stop if the target differs.

| Connection | Choose it for | First check |
|---|---|---|
| Local Windows plugin | An open DWG or an approved headless pilot worker | `civil3d_list_open_drawings` |
| [Hosted Civil API](#hosted-civil-api-pilot) (pilot) | Projects and runs without opening Civil 3D | `list_projects` |
| [Microsoft 365 Copilot](docs/m365-admin-checklist.md) (pilot only) | Managed deployment or IT-approved personal upload in Teams web | Ask “List my projects” and verify the results in Allsite |

[Tools](docs/tools.md) · [Settings from standards](docs/standards-settings.md) · [Recipes](recipes/README.md) · [Skills](skills/README.md) · [Configs and prompts](examples/README.md) · [Troubleshooting](troubleshooting.md) · [Allsite setup guide](https://support.allsite.ai/en/articles/19157501-mcp-with-allsite-in-development)

## What Copilot can do with standards

The **Allsite.ai Dev** agent can find your project and draft Level AI and Service AI settings from a standards PDF. Open the review link in Allsite to check each value against the cited page. Values read from a scan or table image need a manual check. Where prompted, choose **Approve as engineer** for each verified value. Only **Apply proposal** updates the project. See [settings, examples and limits](docs/standards-settings.md).

## Local Windows plugin

Confirm the approved channel with your administrator first. For Dev, obtain the matching Dev extension from your administrator, use only an authorised Dev test project and skip step 1. Keep Dev and standard plugins separate.

1. **[Get the Allsite Civil 3D Extension on Autodesk Marketplace](https://marketplace.autodesk.com/apps/e5d9afed-7c04-4302-9c0a-a8c3b604030e).** Existing users can also sign in to [Allsite.ai](https://app.allsite.ai/) and choose **Profile → Install Civil 3D Extension**. See the [official installation guide](https://support.allsite.ai/en/articles/11720070-installing-the-allsite-ai-civil-3d-extension).
2. Before switching builds, close Civil 3D and verify the publisher with IT. Load Civil 3D once to provision the local marketplaces. Launch your client under the same Windows user. Open the intended DWG and sign in with its Microsoft or Autodesk account under **Allsite.ai → Account → Switch account**.
3. Verify the installed build matches your channel. On the **Allsite** ribbon in Civil 3D, open **Account** and choose the option for your assistant. Review proposed changes before applying them.
   - **Set up Claude** for Claude Code or the Code tab in Claude Desktop.
   - **Set up ChatGPT / Codex** for ChatGPT desktop or Codex. Install the Codex CLI with plugin support first.
4. Restart the assistant and start a local session. Ask “List my open drawings.” Confirm the active drawing path, project and units before continuing. [Recipes require verified Dev](recipes/README.md#verify-dev-first).

If you use Claude Code without the ribbon, follow [Dev setup from PowerShell](troubleshooting.md#claude-code-dev-from-powershell). For grading in the open drawing use the [local standards recipe](recipes/standards.md#local-dev-extension). A web chat cannot launch the Windows relay.

### Claude Desktop Chat

1. Open **Settings → Developer → Edit Config** to identify Chat’s live file. Back it up before changes. Code uses a separate plugin.
2. Choose **Account → Set up Claude** on the Allsite ribbon in Civil 3D. Review all proposed changes before Apply. Quit Claude from the tray and reopen.
3. **After every update or tray Quit**, reopen Edit Config. Verify the intended Allsite server is still under `mcpServers` in the live file. If setup updated only the legacy file, [repair the missing entry](troubleshooting.md). Start a new chat and confirm the drawing tools appear.

### Files on Windows

- Under `%LOCALAPPDATA%\Allsite\Mcp\`, the supplied launcher reads `current-version-dev.txt` for Dev or `current-version.txt` for the standard channel. The pointer selects `versions\<ver>\Allsite.Civil3D.Mcp.exe` and `versions\<ver>\Allsite.Civil3D.HeadlessMcp.exe`. Live session registrations are in `registrations\`. Leave these to the extension. Use the plugin launcher for headless so the right runner loads.
- Claude Chat uses `%APPDATA%\Claude\claude_desktop_config.json` or `%LOCALAPPDATA%\Claude-Data\<package>\claude_desktop_config.json` (MSIX). **Settings → Developer → Edit Config** identifies the live file.
- Claude Code supports `<project>\.mcp.json`. The plugin supplies its own `.mcp.json`. Codex and ChatGPT use `%USERPROFILE%\.codex\config.toml` by default.

## Hosted Civil API (pilot)

Choose **one** transport. Project and job queries need no open drawing. Stop if the expected tools or projects are missing.

### Direct HTTP

1. Get the exact approved URL from the pilot administrator. Pattern only, `https://<host>/<civil-api-route>/mcp`.
2. Add a remote Streamable HTTP server in an OAuth-capable client. Connect with the Microsoft work account and organisation linked to Allsite. Refer admin consent prompts to IT.
3. Check `list_projects` before `list_recent_jobs`. Expect only projects available to that work account.

### Administrator-provisioned pilot bridge

The pilot administrator supplies a separate local stdio bridge to the hosted API and its configuration privately. In a new session verify the bridge server appears. Run `allsite_sign_in` and complete device sign-in privately with the Microsoft work account that opens the pilot project. Keep codes out of chat. Confirm identity with `allsite_status` and the expected project with `list_projects`. [Troubleshoot a 403](troubleshooting.md) even if sign-in succeeded.

### Hosted drawing reads on either transport

Open the linked original, clear dialogs and finish active commands. **After every Civil 3D restart**, Windows may restore the default account. Choose **Account → Switch account** and [sign in to the Microsoft relay](troubleshooting.md#relay-sign-in) even if it appears online. Verify the relay account and tenant match the hosted client before any drawing read. Stop on a mismatch. Then confirm `civil3d_list_layers` returns the expected layers.

## Licence

The contents of this repository (docs, recipes, skills, examples and scripts) are under the [MIT licence](LICENSE). The Allsite plugin, MCP servers and hosted services are not covered by it; they remain under Allsite's terms of service.
