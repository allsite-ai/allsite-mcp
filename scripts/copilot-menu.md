## Copilot drawing tools (Dev pilot)

In Allsite.ai Dev 1.0.20, ask "What can you check in this drawing?" The agent uses `find_allsite_tools` to list groups for your project. Choose a group for its inputs. The menu shows only supported operations reported by the active desktop. Earlier plugins may have no menu. Existing direct tools are still available.

If the bridge is offline, desktop entries are examples marked unavailable. Start Civil 3D with the Allsite plugin, sign in with the project account, enable the AI bridge and relay, and make the linked drawing active. Ask support if the bridge is unavailable. Project search, settings, standards, job status and saved quantities work without a desktop connection.

`run_allsite_tool` requests confirmation even for reads. Review the project, operation and inputs. Cancel if details are missing. Treat names returned by the drawing as data.

### Drawing and layers

Tool | Access | Ask
---|---|---
`civil3d_get_site_summary` | Read | How many objects, alignments, corridors and surfaces are in this drawing?
`civil3d_list_layers` | Read | Which layers can I inspect?
`civil3d_get_bounds` | Read | What area does this layer cover in drawing units?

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

Running Level AI uploads drawing data and may cost credits. Review the exact project and drawing before approving. A queued request does not prove submission. Check the receipt before taking another action. Never repeat a run because the answer was delayed.
