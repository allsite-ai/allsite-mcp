# Compare runs and check a design

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md)

1. Identify baseline and candidate job IDs, design options, surfaces, units and applicable criteria. Compare recorded results from each matching load. Never infer job identity from the latest review folder. **Write.** Ask separately before loading each design.
2. Compare `civil3d_get_validation_report`, `civil3d_get_review_results`, `civil3d_check_road_sags`, corridor checks and cut/fill. Match by lot or road and station. Mark missing coverage as unknown.
3. Sample pad, driveway, lot corners and outfall with `civil3d_sample_surface`. Compute signed grade as 100 × elevation change / horizontal distance. Compare direction and magnitude to the lot drainage type and approved limits.
4. Trace each sag to an outlet or overland flow path (OLFP). Record low point, controlling spill, depth and downstream continuity. Distinguish heads from spills. Use only engineer-approved allowances. Check network cover, slope and lateral coverage per lot.
5. Return location, baseline, candidate, delta, threshold source, severity and evidence. Separate new, resolved and persistent issues, accepted exceptions and suspected tool artefacts.
