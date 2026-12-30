# Plugin skills

> **Dev pilot only.** Allsite MCP is not yet in production.

The [Claude](claude/) and [Codex](codex/) directories contain guides adapted from the Allsite Civil 3D plugin. Both use `<skill-name>/SKILL.md` with YAML name and description. The plugin already installs them. Use the [Civil 3D ribbon](../README.md#local-windows-plugin) to set up your assistant. Review the [rules](../AGENTS.md). Skills require the live tools.

| Skill | Claude | Codex |
|---|---|---|
| Project setup | [Read](claude/allsite-project-setup/SKILL.md) | [Read](codex/allsite-project-setup/SKILL.md) |
| Parcels | [Read](claude/allsite-parcels-from-linework/SKILL.md) | [Read](codex/allsite-parcels-from-linework/SKILL.md) |
| Diagnose non-viability | [Read](claude/allsite-diagnose-non-viability/SKILL.md) | [Read](codex/allsite-diagnose-non-viability/SKILL.md) |
| Promote grade breaks | [Read](claude/allsite-promote-grade-breaks/SKILL.md) | [Read](codex/allsite-promote-grade-breaks/SKILL.md) |

When contributing, update both copies together and preserve the approval rules. Check `git diff --no-index skills/claude skills/codex` for unintended differences. The [standards pilot](../recipes/standards.md) is separate.
