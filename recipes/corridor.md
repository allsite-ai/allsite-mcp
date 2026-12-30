# Create Corridor, check quality and rebuild

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md)

1. **Branch first.** New network → Create. Existing corridor after a profile edit → Rebuild. If unsure, stop. Check profiles, targets and terrain with `civil3d_get_alignments` and `civil3d_check_surface`.
2. **Rebuild only — Write.** Inspect `civil3d_get_corridor_structure`. Ask before `civil3d_update_edge_levels`. Skip Create and go to QC.
3. **Create only — Write.** Ask before `civil3d_check_roads` draws review points. Resolve blockers. **Destructive write.** Confirm network scope and recovery plan, then obtain separate approval for `civil3d_create_simple_road_corridor`.
4. **QC after either route.** Wait for completion. Run `civil3d_check_corridors` and `civil3d_check_corridor_quality`. Report skips, overlaps, missing targets, gaps, steps and kinks by baseline and station.

## Choose what Create builds

Before approving Create, check the installed tool schema. Where supported, **Build as** in Generate Road Corridor lets you choose **Feature lines** or **Alignments** independently for cul-de-sacs, knuckles and curb returns. Alignments get finished-grade profiles. The per-road **Existing only** setting controls which knuckles and cul-de-sacs are rebuilt.

The window opens with the saved project choices. **Generate Corridor** saves supported choices under **Road Settings → Corridor Objects**. If the server omits a setting, that selector starts on Feature lines and the plugin skips saving it. Other supported settings still work.

For `civil3d_create_simple_road_corridor`, use `culDeSacsAs`, `knucklesAs` and `curbReturnsAs` only when listed. Each accepts `featureLines` or `alignments` for this run only. For example, `"knucklesAs": "alignments"` overrides just the knuckles. An omitted argument uses its saved value or defaults to feature lines. If an older tool lacks a required option, stop and check with the engineer.
