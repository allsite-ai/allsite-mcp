# Service AI including water

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md)

1. Confirm terrain, grading design and selected networks. For water check `civil3d_get_pressure_networks`, catalogue and live water support. Stop on unsupported combinations.
2. **Write.** Ask separately before changing the parts list with `civil3d_add_water_fittings`. Confirm water appears in the selection summary if requested.
3. **Write.** Ask before `civil3d_service_ai_prepare` saves the DWG including existing edits. Check validation and stop on omitted networks.
4. **Write.** Confirm Service AI and the included networks before asking to submit `civil3d_run_ai_design`. Poll `civil3d_get_ai_job_status` by ID.
5. **Write.** Ask before loading the verified job with `civil3d_load_ai_design_results`. Reconcile `civil3d_get_service_ai_load_summary` against expected pipes, structures, laterals and water parts. Report omissions.
