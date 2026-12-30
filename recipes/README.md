# Recipes

> **Dev pilot only.** Allsite MCP is not yet in production.

## Verify Dev first

Use the Dev extension and an authorised Dev test project. Read `civil3d_get_project_settings` and match the project key, units and `jobEnvironment: Development` before generating files or changing anything. A test DWG name alone proves nothing. If missing, mismatched or unlinked, stop and ask the engineer to verify the target in Dev. For hosted steps also confirm the approved Dev endpoint and matching project.

Follow [operating rules](../AGENTS.md). **Write** means ask first for that action, including when a tool may write. Stop on missing tools or changed targets. Check the live schema. The tools below run locally unless marked hosted.

- [Link and initialise](project.md)
- [Parcels from linework](parcels.md)
- [Prepare and convert road centrelines](roads.md)
- [Create Corridor, check quality and rebuild](corridor.md)
- [Level AI and non-viability](level-ai.md)
- [Promote grade breaks](grade-breaks.md)
- [Service AI including water](service-ai.md)
- [Compare runs and check a design](design-check.md)
- [Claude Code with an open Civil 3D drawing · local grading draft](standards.md#local-dev-extension)
- [Configure project settings from standards in Copilot or Claude Code • hosted pilot](configure-project-settings.md)
- [Local standards tools and hosted Standards review](standards.md)
