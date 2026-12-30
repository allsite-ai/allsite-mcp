# Level AI and non-viability

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md) · [allsite-diagnose-non-viability](../skills/claude/allsite-diagnose-non-viability/SKILL.md)

1. Confirm grading extent, surfaces, parcels, corridors and settings. **Write.** Ask before `civil3d_level_ai_prepare` saves the DWG including existing edits. Review `civil3d_get_validation_report` and resolve blockers.
2. **Write.** Confirm Level AI only and ask before submitting `civil3d_run_ai_design`. Record the job ID and poll `civil3d_get_ai_job_status`.
3. **Write.** Confirm project, job and chosen design. Ask before `civil3d_load_ai_design_results`. Verify the load with `civil3d_get_review_results`.
4. For non-viable or what-if results, locate the spine and use `civil3d_get_constraint_profile` to identify conflicting limits, required fall and available range. Report stations, units, uncertainty and alternatives before a change or rerun.
