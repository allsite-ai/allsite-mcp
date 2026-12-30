# Promote grade breaks

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md) · [allsite-promote-grade-breaks](../skills/claude/allsite-promote-grade-breaks/SKILL.md)

1. Find `ew_retaining_whatif` candidates with `civil3d_find_objects`. Confirm scope by type, window, selection or viability spine. If missing, check the loaded design and discuss Layout Assist Walls.
2. Check `civil3d_find_overlapping_duplicates` at an agreed tolerance. Review `keptHandles` against existing walls. **Write.** Ask to convert only approved survivors to `ew_retainingwalls` with `civil3d_convert_objects`. Preserve carried attributes.
3. Inspect skipped handles and schema failures. **Potential write.** Ask before reading back `LAI_MAXHEIGHT` with `civil3d_get_allsite_feature` in project units. Report counts and residual constraints. Only a new run confirms viability.
