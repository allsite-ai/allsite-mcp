# Link and initialise

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md) · [allsite-project-setup](../skills/claude/allsite-project-setup/SKILL.md)

1. Match `civil3d_list_open_drawings` and `civil3d_get_site_summary` to the intended original. Never relink a shared original or open linked copies.
2. If unlinked or `DOCUMENT_NOT_READY` prevents Dev verification, stop the recipe. Ask the engineer to confirm the project key in the Dev account and the extension channel before manual setup. **Write.** Linking and `INITIALISEPROJECT` can save changes. For a moved practice file, **Create a separate copy** creates a new project and requires explicit approval. Repeat the Dev check before continuing.
3. Check `civil3d_check_project_location` and `civil3d_list_surfaces`. Confirm units, coordinates, terrain roles and boundary. **Write.** Ask before `civil3d_set_surfaces` and recheck the summary.
