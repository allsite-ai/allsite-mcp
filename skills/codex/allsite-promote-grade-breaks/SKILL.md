---
name: allsite-promote-grade-breaks
description: Add grade breaks (retaining walls) to an Allsite model by promoting potential grade breaks into real ones. Use when asked to add, promote or convert potential grade breaks, whatif walls or retaining walls - by type (frontage, internal, external, rear, side), by area, from the current selection, or along a non-viable Level AI spine - after a Layout Assist run has generated potential walls, or when a Level AI run came back non-viable and needs more walls before a re-run.
---

> **Dev pilot only.** Allsite MCP is not yet in production.

**Operating rules take precedence throughout.** Read first. Confirm the original DWG, project and units. One owner per drawing. Never open linked copies. Ask the engineer before every write, including selection, export, review points and Prepare (which saves the DWG). Require any client approval form. Stop on unsupported tools, ambiguous targets or unexpected results.

# Add grade breaks to an Allsite model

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

## If a tool says the drawing is not ready

Every tool below is gated on TWO separate things: this Civil 3D **session** having initialised
the drawing, and the drawing carrying a project key. Both fail with the same `DocumentNotReady`
error, and they mean opposite things about the drawing.

A session that has not initialised the drawing yet is the NORMAL state right after opening one,
however well linked it is — the flag lives in the session, not the drawing. Do NOT read it as
"not linked", and do NOT use a failing `civil3d_get_project_settings()` as a test for whether
this is an Allsite drawing: that tool is gated too, so on a fresh session it fails on a
perfectly good one. This mistake has been made and it is expensive — it was used as a screening
test, six properly linked drawings were called unlinked, and a session's work was written off.

The recovery is the same either way, and it is cheap and idempotent:

1. `civil3d_initialise_project()`, then poll
   `civil3d_get_operation_status(operation = "Initialise Project")` until it finishes.
2. Retry the tool that refused. A reply of `alreadyInitialised` means just retry.

Conclude this is the wrong drawing for the procedure ONLY when something says so in as many
words: the error naming "initialised but carries no project key", or `civil3d_initialise_project`
reporting that the drawing carries no Allsite data or no project key. Those need a person at the
project-link window — ask the user to run INITIALISEPROJECT, and note the
`allsite-project-setup` skill is for a drawing that has never been set up at all.
Anything short of that, initialise and carry on.

There also have to BE candidates. `civil3d_find_objects("ew_retaining_whatif")` returning
nothing means nothing has proposed any in this drawing yet, and none of the routes below can
invent them. Two things produce candidates and they are not interchangeable, so offer whichever
suits what the user is doing rather than drawing walls by hand:

- **Layout Assist potential wall generation** (`civil3d_run_layout_assist_walls`) lays them along
  lot boundaries from the layout alone. Minutes, and it needs no design run — but it reads the
  layout, not the ground, so it proposes walls wherever lots adjoin rather than where the earth
  actually needs holding.
- **A Level AI run** proposes them from a graded surface, so its candidates reflect real grade
  differences. Slower and better informed, and the usual answer when a run has come back
  non-viable.

## Procedure

Turn potential grade breaks into real ones.

A Level AI run proposes candidates on `ew_retaining_whatif` - hundreds of them on a real site,
and on one measured project 2,562. Promoting one makes it an actual grade break on
`ew_retainingwalls`, which is what the next run designs to. The candidates already exist as
drawing objects; promotion converts them in place.

## Promotion CARRIES THE ATTRIBUTES ACROSS. Do not re-set them

Conversion reads the existing Allsite property set and carries fields shared by the two schemas.
`SNAPPING`, `TYPE`, `SUBTYPE`,
`LAI_MAXHEIGHT`, `LAI_HEIGHT_LEFT`, `MAX_BATTER_WIDTH`, `BATTER_GRADE` and `IS_WALL_OK` all
survive the promote. Schema defaults only fill fields that came back empty.

This matters because the plausible defensive move is wrong and destructive. Reading the
candidates' fields first and writing them back afterwards with `civil3d_set_property_data` does
not protect anything: that tool applies ONE set of values to every handle in the call, so
restoring a mixed set in one batch overwrites each object's own value with a neighbour's.
`SNAPPING` is the field that punishes it - it decides which side of the lot boundary the wall
sits on, and on the measured project the candidates split 1,719 LEFT / 834 RIGHT / 9 CENTRE, so
a single write-back of "CENTRE" would have moved 2,553 walls onto the lot centreline.

Convert, then READ BACK a sample with `civil3d_get_allsite_feature` to confirm. Only write a
field if the user asked for that field to change.

## Choosing which candidates

For candidates synced from a Level AI what-if, read `MAX_HEIGHT` (Max Required Height
(Read Only)) before conversion. A positive value identifies a candidate the design used
and gives its peak retained step in project units. Zero means the design needed no wall
there. "Set by run" means the height is unavailable. Use this information within the area,
type or selection the user asked for. The routes below also work when heights are unavailable.

Four routes. Pick the one the user's words name; do not widen a narrow ask into "all of them".

### By type - "the frontage walls", "the external ones", "the rear boundaries"

Those words live in TWO fields, and querying the wrong one returns nothing rather than an error:

- `TYPE` holds `FRONTAGE_WALL`, `INTERNAL_WALL`, `EXTERNAL_WALL`
- `SUBTYPE` holds `ROAD_FRONTAGE`, `SIDE`, `REAR`, `EXTERNAL_BOUNDARY`, `PAVING_EDGE`, `BUILDING_EDGE`

`PAVING_EDGE` and `BUILDING_EDGE` (both `INTERNAL_WALL`) are on commercial and industrial sites:
the edge of paving with grass behind it, and the outer thirds of a large building's faces.

So "rear" and "side" are SUBTYPE; "internal" and "external wall" are TYPE; "frontage" appears in
both and `FRONTAGE_WALL` is the one to reach for unless the user said road frontage. Use
`civil3d_query_objects("ew_retaining_whatif", field, value)` - its `handles` array goes straight
to the conversion. Check `truncated`: it means more matched than came back, and promoting
`handles` would silently leave the rest as candidates. Raise `limit` until it clears.

Both fields are populated by Level AI. If they are empty the drawing has candidates from
somewhere else, and this route cannot select them - say so rather than falling back to all.

### By area - "along the northern boundary", "around this cul-de-sac"

`civil3d_find_objects("ew_retaining_whatif", window = [minX, minY, maxX, maxY])`, or
`center` + `radius`, in DRAWING units. Answered from bounding boxes with no server round trip, so
it is the cheap way to scope a region before doing anything else. Get the numbers from the
feature the user named - `civil3d_get_bounds` on it - rather than estimating them from a plot.

### By selection - "the ones I've selected"

`civil3d_get_selected_objects`, then keep the handles whose schema is `ew_retaining_whatif` and
say how many you dropped. A user rubber-banding over candidates catches lot lines and road
centrelines too, and those are not silently ignorable: converting a lot line to a grade break is
a thing `ew_retainingwalls` will happily do.

Interactive only. In a headless worker there is no selection - ask for a type or an area instead.

### By viability spine - "fix the non-viable run"

The route for a failed Level AI, and the one with the most measured detail behind it. Buffer the
spine and promote every candidate the buffer touches; about 50 ft either side works, because the
spine is the path the design fails along, so a candidate that touches it is on the failure and
one that does not is somewhere else.

Do NOT compute how many are "needed" by dividing the fall deficit by `LAI_MAXHEIGHT` and
spreading that many along the run. That reasoning is wrong twice over: grade breaks do not
substitute for one another the way the arithmetic implies, and on a real site it produces a
handful where hundreds are wanted. Measured on one site the deficit maths asked for 5; the
buffered-spine intersection found 334.

Use the whole spine, not only the runs that cross the site - a segment that branches still marks
ground the design could not grade.

The spine segments are ranked. `SPINEORDER` 1 is the worst run on the site, 2 the next, and so on,
so "the non-viable spines" is the first few by that field, not a judgement you have to make. Do
NOT rank by `meanSeverity`: it is severity per cell, so a short bad run and a long bad run sort
wrongly against each other. In one example a segment was third by SPINEORDER but had a LOWER
meanSeverity than seven spines that mattered less.

Doing it:

1. `civil3d_get_review_results(includeGeometry = true)` for the spine geometry. This is the same
   data as `lai_range_design_spine.shp` in the results folder - read the shapefile only if the
   results are not loaded, and note its `ID` field is the RDSnnn name.
2. `civil3d_find_objects("ew_retaining_whatif")`, then `civil3d_get_allsite_geometry(handles)` in
   batches of 100 - DTO reads cap there.
3. Keep every candidate with any vertex within the buffer of any spine vertex. Compute this
   yourself from the two vertex lists - do NOT draw the spine and do NOT call `civil3d_gis_buffer`.
   Promotion draws NOTHING. Drawing a polyline over a candidate leaves two objects where the
   design has one, and a buffer polygon drawn to answer a question is litter.

## Before converting: check for duplicates

`civil3d_find_overlapping_duplicates(promoteSet, tolerance)`. A boundary shared between two lots
can turn up as two candidates, one per adjoining lot, and promoting both stacks two walls on the
same line. This is not the normal case - it has been seen on one project, not on most - so expect
the check to come back clean and treat it as cheap insurance rather than a step that usually finds
something.

It is worth doing anyway because of what it costs when it does happen: validation reports stacked
walls as `WallAngleVeryAcute` ("Retaining Wall Segment Angle far too small"), since a ~0 degree
angle IS a duplicate, and priority 9 blocks the run.

The tool splits the set for you: promote `keptHandles` and leave `duplicateHandles` as candidates.
Start the tolerance small - a tenth of a foot finds boundaries meant to be the same line - and do
not reach for a large one, which starts calling genuinely distinct walls on neighbouring lots
duplicates. It reports only; nothing is changed until you convert.

Do NOT try to fix stacked walls afterwards with `civil3d_gis_integrate` - snapping pulls
near-duplicates exactly on top of each other rather than merging them. In one example that took
the blocker count from 5 UP to 8 and consumed 24 grade breaks.

## Converting

`civil3d_convert_objects(handles, "ew_retainingwalls")`, in batches of about 100.

By handle, NOT `civil3d_select_objects` followed by `civil3d_convert_selected_objects`. The
selection route needs two calls with the drawing's selection as the state between them, and a
person clicking in Civil 3D in that gap changes what gets converted while the reply looks
identical. Every route above ends in handles, so there is nothing to gain by putting them through
the selection. It is also the only shape that reads the same in a headless worker.

Each batch reports requested / converted / skipped, and `removedGdbKeys` - which will list
`ew_retaining_whatif`, because the candidate schema is stripped as the real one is attached. That
is the promote working, not a loss.

A skipped object is one whose type the feature class does not accept, and the reply NAMES those:
`skippedHandles`, with a `skippedReason` saying which types it does accept. Do not diff the
counts to find them. If `schemaNotAttached` is present it is a different failure - the type was
accepted but the schema did not land - and it is a count with no handles on purpose, because the
conversion can replace an entity and the handle you sent may no longer exist.

REGEN afterwards. The conversion applies the grade-break linetypes, but the screen keeps drawing
the old ones until the drawing regenerates, so promoted candidates still look like candidates. Do
not read that as a failed promotion - check the counts and the log line
`[Symbology] Applied linetypes for ew_retainingwalls`, which is the actual evidence.

## Then check the height, in the right units

`LAI_MAXHEIGHT` caps how much fall each break absorbs, and it applies to walls and batter slopes
alike. Read it with `civil3d_get_allsite_feature`, which answers in the DRAWING's own units -
`units = "project"` is that default spelled out, and passing it explicitly costs nothing.

What you must not do is reach for `units = "metric"`. That is the DB encoding, so a 6.56 ft cap
comes back as 2.0, and comparing that against a deficit in feet is out by 3.28. (This recipe used
to say metric was the default and that "project" had to be asked for. It was, once; it is not
now, and both feature reads were changed together so they cannot disagree.)

Candidates commonly carry the schema default rather than something chosen for the site. If the
total available fall still falls short of the deficit, say so and offer raising `LAI_MAXHEIGHT` as
the cheaper lever - it changes a number rather than adding geometry. Leave `IS_WALL_OK`,
`MAX_BATTER_WIDTH` and `BATTER_GRADE` alone: they shape how the step is built, not how much fall
it buys.

Nothing here recomputes viability. Report which route selected the set, how many were promoted and
how many skipped, and that a fresh Level AI run is what settles whether it was enough.
