# Prepare and convert road centrelines

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md) · [allsite-project-setup](../skills/claude/allsite-project-setup/SKILL.md)

1. Inspect the named source layers, intended junctions and existing alignments. Confirm which road continues at each junction.
2. **Write.** Ask before using `civil3d_prepare_road_centrelines` on loose lines and arcs. Review one continuous polyline per road, station direction, short gaps and overlapping segments.
3. Verify `lai_rd_centre_simple` in `civil3d_list_convertible_gdb_keys`. **Write.** Ask before replacing source polylines with alignments using `civil3d_convert_objects` if supported. Verify alignments and schema with `civil3d_check_road_alignments`. Resolve omissions before corridor creation.
