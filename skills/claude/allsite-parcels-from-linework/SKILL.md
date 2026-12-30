---
name: allsite-parcels-from-linework
description: Create Civil 3D parcels (Allsite lots) from a subdivision plan's loose lot linework - lot lines, right-of-way lines and arcs, site boundary - when the lots are not closed polylines. Use when asked to create parcels or lots from lines, layers or a CAD layout, to clean lot linework like MAPCLEAN, or to set lots, parks and road parcels afterwards.
---

> **Dev pilot only.** Allsite MCP is not yet in production.

**Operating rules take precedence throughout.** Read first. Confirm the original DWG, project and units. One owner per drawing. Never open linked copies. Ask the engineer before every write, including selection, export, review points and Prepare (which saves the DWG). Require any client approval form. Stop on unsupported tools, ambiguous targets or unexpected results.

# Parcels from lot linework

## What this needs before it can run

Every step below is an `allsite_civil3d` MCP tool call against a LIVE Civil 3D. There is no
offline path and no substitute: the tools talk to the running drawing over the Allsite bridge.

If the `civil3d_*` tools are not available to you, or they fail because nothing is listening,
STOP and ask the user to confirm the approved channel and account. Verify the loaded
Civil 3D extension matches that channel before setup. On the Allsite ribbon under Account, choose
Set up Claude or Set up ChatGPT / Codex for the intended client. If the button is missing,
follow [manual setup](https://github.com/allsite-ai/allsite-mcp/blob/main/troubleshooting.md#missing-ribbon-options) for the approved channel.
Make sure the drawing is
open with the Allsite bridge started. DO NOT improvise another way to do this - there is no
scripting route to these operations, and a plausible-looking substitute (editing the DWG by
some other means, or reporting steps as done that never ran) is worse than stopping.

Parcel creation needs an initialised Allsite project (`civil3d_initialise_project()`, then poll
`civil3d_get_operation_status(operation = "Initialise Project")`) and an interactive Civil 3D.

## Procedure

Keep to these steps and STOP where it says so. A sliver parcel cannot be deleted by any route, so
nothing is converted until the user has looked at the linework.

1. **Layers — the user names them.** Ask which CAD layers hold the lot edges: lot lines, right-of-way
   (its arcs are the curved frontages), and the site boundary. Do not guess from layer names. Leave
   out text, building setbacks, curbs, easements and centrelines.
2. **Show and confirm.** `civil3d_select_by_layer` (or `civil3d_get_layer_objects` +
   `civil3d_select_objects`) on exactly those layers, lines/arcs/polylines only. STOP: ask the user
   to confirm the selection.
3. **Copy and clean.** `civil3d_clean_linework(layers, tolerance, boundary)` — tolerance 1.0 on an imperial
   site, 0.3 on a metric one; `boundary` the handle of the site boundary (the future earthworks extent),
   so legends and any duplicate of the layout drawn elsewhere are dropped in the same call. It copies to `AS-PARCEL-LINEWORK`, erases duplicates and zero-length pieces, trims
   overshoots, closes undershoots, and rings every fix on `AS-PARCEL-LINEWORK-FIXES`. The source
   layers are not changed.
4. **Suspects.** If the reply lists `suspects`, select them with
   `civil3d_select_objects(handles = suspectHandles)` and tell the user what each is: `far` pieces are
   usually a legend or north arrow in the margin (a closed one becomes a stray parcel); `short`
   pieces are usually a zigzag against an arc (it becomes a sliver). STOP: ask the user to delete
   the junk from the copy (or to tell you to, with `civil3d_delete_entity`), and to fix anything else
   by hand ON `AS-PARCEL-LINEWORK` — ends that still fall short, lines that should not bound a lot.
5. **Create.** Only when the user says the copy is ready:
   `civil3d_create_parcels_from_linework(layer = "AS-PARCEL-LINEWORK")`. Read `slivers` first — any
   above zero means the copy needed more fixing; tell the user, and that the clean answer is to
   reopen the drawing without saving and repeat from step 3.
6. **Type the parcels.** Every parcel arrives with schema defaults. With `civil3d_set_property_data`:
   all of them `TYPE=NORMAL`, `LAI_TYPE` the product (e.g. `SINGLE FAMILY`) via `applyToAll`; then the
   largest parcel spanning the streets `PUBLIC ROAD`, open spaces `PUBLIC PARK` — show the large and
   the oddly small parcels to the user and let them say which is which; `LAI_TYPE=None` for both.
   Anything the user wants excluded: `TYPE=None`, `LAI_TYPE=None`.
7. **Earthworks extent**, if asked: draw the site boundary again with
   `civil3d_create_polyline(points, closed = true, gdbKey = "ew_extent")`, reading the points from the
   boundary polyline with `civil3d_get_allsite_geometry`.

The parcel lines Civil 3D creates sit on `AS-PARCEL-LINEWORK` afterwards (`AeccDbLotLine`); they are
the parcels' own edges, not leftovers — do not delete them. The fix rings can go once checked.
