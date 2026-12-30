## Copilot drawing tools (Dev pilot)

> **Dev pilot only.** Allsite MCP is not yet in production.

In **Allsite.ai Dev**, ask “What can you check in this drawing?” Copilot uses `find_allsite_tools` to list groups for your project. Choose a group to see its inputs. The menu depends on the active desktop and your permissions.

If the bridge is offline, desktop examples are marked unavailable. Open the linked drawing in Civil 3D, sign in with the project account and enable the bridge and relay. Ask again once the drawing is active. Check the project, operation and inputs before confirming `run_allsite_tool`, even for a read. Cancel if the details are missing.

### Drawing and layers

Tool | Access | Ask
---|---|---
`civil3d_get_site_summary` | Read | How many objects, alignments, corridors and surfaces are in this drawing?
`civil3d_list_layers` | Read | Which layers can I inspect?
`civil3d_get_bounds` | Read | What area does this layer cover in drawing units?
`civil3d_get_operation_status` | Read | What is the local status of Prepare, Run and Results?
`civil3d_get_validation_report` | Read | What did the latest validation report find, including issues without a location?
`civil3d_get_validation_review_items` | Read | Which review points should I inspect first in this drawing?
`civil3d_get_service_ai_load_summary` | Read | What did the last Service AI import add, and did it commit?

### Surfaces

Tool | Access | Ask
---|---|---
`civil3d_list_surfaces` | Read | Which surfaces are available?
`civil3d_check_surface` | Read | Does this surface have data and cover the road alignments?

If no alignments were assessed, corridor coverage is unknown. Check whether the surface needs rebuilding before relying on it.

### Grading and Level AI

Tool | Access | Ask
---|---|---
`civil3d_level_ai_run` | Write | Show me the confirmation before queuing a Level AI run.

Running Level AI uploads drawing data and may cost credits. Check the project and drawing before approving. A queued request does not prove submission. Use `civil3d_get_run_receipt` with the returned reference before taking another action. Never resubmit because a reply was delayed.

### Without an open drawing

- Search by project key, name or site address with `list_projects`. Ask for recent jobs or give `list_recent_jobs` a numeric job ID for details.
- Ask for a published lot, road or pipe capacity report with `get_design_report`. For a validation code, use `lookup_validation_code`.
- To draft settings from a standard, start with `get_standards_recipe`. Follow the [engineer review steps](../recipes/configure-project-settings.md#review-and-apply) in Allsite.
