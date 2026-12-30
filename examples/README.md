# Configs and prompts

> **Dev pilot only.** Allsite MCP is not yet in production.

The three pinned Windows examples are **standard channel only**. Start with [Account on the Allsite ribbon](../README.md#local-windows-plugin). Use these examples only for troubleshooting. For Dev recipes verify the environment before writing. The remote JSON is for direct HTTP only. Obtain the pilot bridge separately from your administrator. For manual setup choose **one** example, review with the user and merge only the new entry. Preserve other servers. Avoid duplicate registrations. Replace `<ABSOLUTE_MCP_ROOT>` with the expanded Windows path to the Mcp directory and `<VERSION>` with the folder named in current-version.txt. Double backslashes in JSON. Update pinned paths after upgrades.

- [Claude Desktop Chat](claude_desktop_config.json)
- [Claude Code project config](.mcp.json) — keep resolved personal paths out of version control.
- [Codex](config.toml)
- [Remote HTTP pilot](remote.json) — for clients accepting this JSON shape. Use the administrator's exact URL and the client's interactive sign-in. Never add credentials to a shared config.

## Prompts

- “List my open drawings and the active drawing’s surfaces. Read only.”
- “Which Allsite projects can I access? Wait for me to pick one before listing recent jobs.”
- “Read the attached design manual and propose Level AI settings for driveways, yard slopes and protective slopes. Show the quote and page for each value, leave retaining walls out, and save a draft for me to review.” ([Copilot, Dev only](../docs/standards-settings.md))
- “Check road alignments and show gaps by station. Ask before any tool that draws markers.”
- “Compare lot grades and ponding in these two reports. Flag missing evidence and leave the drawing unchanged.”
