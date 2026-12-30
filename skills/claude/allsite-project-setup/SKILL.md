---
name: allsite-project-setup
description: Bring a Civil 3D drawing up to the state an Allsite design run needs. Use when asked to initialise, set up, prepare or link a drawing or project for Allsite, or to convert CAD objects into Allsite feature classes - lots/parcels, road centrelines, road modifiers (curbs), or the earthworks extent, or to geolocate one from an Autodesk Shared Reference Point XML - or before running Level AI or Service AI.
---

> **Dev pilot only.** Allsite MCP is not yet in production.

**Operating rules take precedence throughout.** Read first. Confirm the original DWG, project and units. One owner per drawing. Never open linked copies. Ask the engineer before every write, including selection, export, review points and Prepare (which saves the DWG). Require any client approval form. Stop on unsupported tools, ambiguous targets or unexpected results.

# Allsite project setup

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

## First: which project key

This procedure is written around a project key, and a skill is not given one. Find it before
step 1 rather than carrying a guess through nine steps:

- `civil3d_get_project_settings()` — if the drawing is already linked this returns the key, and
  that is the answer. Step 2 below then confirms it rather than re-linking.
- If it errors or returns nothing, ASK THE USER for the key. Do not invent one and do not read
  one off a layer name or the file name: linking to the wrong project rewrites the schema and
  the property sets, and no tool undoes it.

Wherever the procedure says `<the project key>`, use what you found.

## Procedure

Bring this drawing up to the state an Allsite design run needs, using ONLY the civil3d_* tools, in this
order. Project key: "<the project key>".

The end state is: the drawing is linked to project "<the project key>" and initialised; it has a valid coordinate
system that puts it where the site actually is; its lots are Civil 3D parcels tagged b_parcels_pr with a
category set on the residential ones; its road centrelines are alignments tagged lai_rd_centre_simple;
and it has an ew_extent polygon. Report which of those you reached.

STOP AND ASK rather than guessing on anything destructive. Four steps here cannot be undone by any tool:
re-assigning a coordinate system (step 3), creating parcels (step 6 — and a sliver parcel cannot be
deleted by ANY means afterwards), converting the road centrelines (step 8 — the source polylines are
ERASED and replaced by alignments), and the GIS ops (step 9). None of them fails loudly when it is wrong;
each produces a drawing that looks right.

---

0) WHICH MODE ARE YOU IN. Three steps below are unavailable in a headless worker, so settle this first
   rather than discovering it at step 6.

   - You are INTERACTIVE if you call civil3d_* tools directly. Everything here is available.
   - You are HEADLESS if you reach the drawing through headless_execute(workerId, tool, parameters).
     Note that `parameters` is JSON ENCODED IN A STRING, e.g. "{\"gdbKey\":\"ew_extent\"}", not an object literal.
     Check the worker's actual surface with headless_tools(workerId) rather than assuming.

   Unavailable in a worker, and each for its own reason:
   - civil3d_link_project and civil3d_initialise_project — a worker links and initialises its own drawing
     at bootstrap, so by the time it can serve you, step 2 has already happened or the worker would not
     have come up with a project. VERIFY that (step 2's first call) rather than skipping blind. A RAW
     drawing is linked by STARTING its worker with the key: headless_start(dwgPath, projectKey = "<the project key>").
     If this worker's status note says the drawing is not linked, that is the fix — close the worker and
     start it again with the projectKey.
   - civil3d_convert_objects_to_parcels — parcel creation goes through COM, which accoreconsole does not
     host. There is no workaround in a worker. If step 6 turns out to be needed, STOP and tell the user
     the parcels have to be made in an interactive Civil 3D first.

   Everything else here works in both, including the civil3d_gis_* ops and civil3d_ask_allsite_support.

1) GET THE BACKGROUND YOU ARE MISSING — once, not per step.
   - civil3d_ask_allsite_support(question = "<one question>", extraContext = "<the context above>").
   - Ask about this project's conventions: which layers hold what, whether the lot fabric excludes the
     road reserve, what lot categories this client uses. That is what the service knows and the drawing
     does not say.
   - IF THE CALLER GAVE YOU NO LAYER MAP, that is the question worth spending this call on. "Which layers
     hold the lot boundaries, the road centrelines and the earthworks extent on this project?" beats
     anything you can infer from step 4's counts alone, and it is the one answer that changes what steps
     6, 8 and 9 act on.
   - It takes 30-60 seconds. Ask ONE question, keep the returned conversationId, and pass it back on any
     follow-up so the service continues the thread instead of starting over.
   - DO NOT change the drawing on the strength of the answer without checking that the drawing agrees. It
     describes what is usual for the project, not what is in this file.
   - Skip this entirely if the caller's context already answers what you would ask.

2) LINK THE DRAWING TO THE PROJECT, or confirm it already is.
   - civil3d_get_project_settings() FIRST:
       * returns projectKey = "<the project key>"  ->  already linked and initialised. Go to step 3.
       * returns a DIFFERENT projectKey  ->  STOP. Re-linking rewrites the schema and the property sets,
         and no tool will do it. Tell the user which project the drawing is actually on.
       * errors  ->  you have learned LESS than it looks. Read on.
   - THE ERROR DOES NOT TELL YOU WHETHER THE DRAWING IS LINKED, and this is the common case rather than
     an edge one — it is the state of every drawing right after opening. DOCUMENT_NOT_READY means only
     that this SESSION has not initialised the drawing; the flag lives in the session, not the file. A
     properly linked drawing and a plain one give the same error. The reply says so itself.
   - HEADLESS: on any error, read headless_status(workerId)'s note before touching the drawing. A worker
     links and initialises at bootstrap, so an error here means one of two things: the worker was started
     WITHOUT a projectKey on a drawing that was never linked (the note says so — close this worker and
     headless_start it again with projectKey = "<the project key>"), or bootstrap genuinely failed (report the note).
     Do not try to link from inside the worker; civil3d_link_project is unavailable here by design.
   - INTERACTIVE: the way to tell them apart is to try the link, because it refuses safely.
       * The drawing must already have been SAVED to a path. Linking ends in a save, and saving an
         unnamed drawing opens a Save As dialog that nothing on this path can answer — that would wedge
         the bridge, not merely fail the call.
       * If you have a latitude and longitude, run civil3d_check_project_location(latitude = <site latitude>, longitude = <site longitude>) NOW, before linking. It works on a
         drawing linked to nothing, and it is worth the call: a link that FAILS still writes the key into
         the drawing, so a bad start costs more than a check.
       * BUT IT NEEDS A COORDINATE SYSTEM, and a raw CAD drawing usually has none — which is exactly the
         kind of drawing this recipe is for. With none it fails with "This drawing has no coordinate system
         assigned", and that is NOT the position check failing; there is simply nothing to check yet. Two
         honest options, and either is fine as long as you say which you took: do step 3's "there is NONE"
         branch first (assigning to a drawing that has none reinterprets nothing, which is why step 3 calls
         it the safe one) and then run this check, or skip the check and accept that a failed link leaves
         the key behind. Do not report the missing coordinate system as a bad location.
       * civil3d_link_project(projectKey = "<the project key>").
       * IF IT REFUSES with "already an Allsite drawing", that is your answer and nothing was queued: the
         drawing IS linked, and the reply names the project. Linked to "<the project key>" -> call
         civil3d_initialise_project() and poll
         civil3d_get_operation_status(operation = "Initialise Project"). Linked to something else -> STOP,
         as above.
       * IF IT ACCEPTS, it returns queued = true and does the real work in the background — login, link,
         full settings sync, schema build, save. Poll
         civil3d_get_operation_status(operation = "Link Project") until isRunning = false. Expect minutes,
         not seconds.
       * IF THE RUN FAILS, the drawing is left claiming a project it is not linked to. Close it WITHOUT
         saving (civil3d_close_drawing(save = false)) and reopen before trying anything else. Saving would
         make that permanent.
       * A units mismatch — a metric project on an imperial drawing — is refused and CANNOT be fixed from
         here. Report it; the project's units are on its page on Allsite.ai.
   - Confirm with civil3d_get_project_settings() before continuing, and note isMetric from the reply.
     Every tolerance below depends on it — do not infer the units from anything else.

3) CHECK THE COORDINATE SYSTEM, AND CHANGE IT ONLY IF YOU ARE SURE.
   - CHECK FOR AN AUTODESK SHARED REFERENCE POINT XML supplied with the DWG or named in the caller's
     context. It is evidence about how this drawing relates to another model; it is NOT a coordinate
     system definition and must never be used to guess an EPSG code.
       * If the DWG is already at survey-scale eastings/northings and the XML was exported FROM THIS SAME
         Civil 3D drawing, do not move anything. The XML was made to locate the paired Revit model; carry
         its path into the report, then verify this drawing with the EPSG and location checks below.
       * If the DWG is near a local origin and the XML carries the intended survey-space location, two
         matching points are still required IN THE DWG, in the same order, to solve translation, rotation
         and elevation (plus an explicit units check). The XML alone does not identify those local points.
       * THERE IS CURRENTLY NO civil3d_* TOOL THAT READS THIS XML OR TRANSFORMS THE WHOLE DRAWING from
         those point pairs. STOP before linking or assigning a CRS and ask the user to geolocate the DWG
         interactively, then resume this recipe. Assigning an EPSG changes what the existing coordinates
         mean; it does not move locally drawn geometry into survey coordinates.
       * Do not improvise a bulk move. When an MCP transform route is added, it must first make a backup,
         show the resolved units/translation/rotation/elevation, obtain confirmation, transform WCS
         geometry, and verify the result against the expected site location before this recipe continues.
   - From step 2's civil3d_get_project_settings(): coordinateSystem.csCode, .epsg, .isValid.
   - If there is one, it is valid, and it matches the expected EPSG: verify the position anyway with
     civil3d_check_project_location(latitude = <site latitude>, longitude = <site longitude>), then move on. A coordinate system that is merely valid is not necessarily the right
     one, and the two failures look identical in the drawing.
   - If there is NONE: civil3d_set_coordinate_system(epsg = <the project's EPSG>). Nothing is reinterpreted, because the coordinates meant nothing
     before. Then verify with the location check.
   - If there is one and it is WRONG: this is the destructive case. Assigning re-interprets what the
     existing coordinates MEAN; it does not move a single object. Everything will still look right and
     will now be somewhere else on Earth. Run the location check FIRST, show the user the distance, and
     ask before assigning. The reply's previousCode is how you put it back.
   - If civil3d_check_project_location returns checkPerformed = false, that IS the answer: the transform
     refused because the point falls outside the projection's useful range, which is exactly what a wrong
     coordinate system produces.

4) LOOK AT THE DRAWING BEFORE CHANGING IT.
   - civil3d_get_site_summary() — counts per feature class, counts per layer, and the extent of the
     Allsite objects alone. This says what is already converted and what is still plain CAD.
   - civil3d_list_layers(includeObjectCounts = true) — the drawing's own account of itself, and the thing
     every layer name below has to be checked against.

   RECONCILE THE CALLER'S LAYER MAP AGAINST THAT LIST, one layer at a time. Anything the caller said —
   parcelLayer, earthworksExtentLayer, the per-layer notes — is a claim written by someone looking at a
   different drawing, or the same drawing last month. Treat each as a hypothesis:
       * EXACT MATCH, count looks right  ->  accept it and move on.
       * EXACT MATCH, count is ZERO  ->  the layer exists and is empty. Do NOT proceed as though it holds
         what the caller said; look for the objects elsewhere and report the discrepancy. An empty layer
         with the expected name is the single most misleading thing in this step, because every call
         against it succeeds and returns nothing.
       * NO EXACT MATCH  ->  look for the near miss before giving up. Spelling (CENTERLINE vs CENTRELINE),
         a prefix the drawing uses and the caller did not, case, hyphen vs underscore. Say which one you
         chose and why. civil3d_get_layer_objects needs the name EXACT — close is the same as wrong, and
         it fails by returning nothing rather than by erroring.
       * SEVERAL PLAUSIBLE  ->  ASK, showing the candidates with their counts. Do not pick the biggest.
   - IF THERE IS NO LAYER MAP AT ALL, derive one here rather than guessing later. You have two independent
     signals and they check each other:
       * THE NAMES. Usually decisive on their own — PARCELS/LOTS/PROP/SUBD for the lot fabric, EXTENT/
         EARTHWORKS/LIMITS/LOD for the earthworks extent, BLDG/BUILDING/FPRT for footprints, and
         CENTERLINE/CENTRELINE/CL/ROAD/RD/ROADS for the road centrelines. Offices are
         consistent within a drawing, so once one layer's convention is clear the rest usually follow it.
         Beware the layer STANDARD: a drawing on AIA/NCS layers has a C-PROP-* and C-TOPO-* set that
         exists in every such drawing whether or not anything is on it.
       * THE COUNTS. On a subdivision the lot layer is normally the one with hundreds of closed polylines
         of similar size, and it usually has a sibling with a similar count holding building footprints —
         also closed polylines, and they must NOT be treated as lots. Two layers with near-identical
         counts is the signature of that pair, not a coincidence.
       * OPEN VERSUS CLOSED separates the road centrelines from both of those, and it is the more reliable
         signal of the two here: lots and footprints are CLOSED, centrelines are OPEN, and there are
         normally dozens rather than hundreds. A layer of open polylines is not a lot layer whatever it is
         called.
     Where the name and the count agree, say so and proceed. Where they disagree, the count wins and the
     disagreement is worth reporting. Name your candidate for each layer you will act on, say what made it
     the candidate, and CONFIRM WITH THE USER before step 6 — getting the lot layer wrong makes parcels
     out of the wrong objects, and that cannot be undone.
     A CONVERSION on its own needs no confirmation first. civil3d_convert_objects posts a card in the AI
     Assistant pane whose Undo puts back everything that call changed, including a centreline polyline
     the promotion erased. So when the conversion is the only write a step makes, convert, then tell the
     user what you converted and that the card can undo it.
     THE CARD UNDOES THE CONVERSION AND NOTHING ELSE. Still confirm the layer before any other write a
     step makes on your choice of it:
       * joining centreline segments with civil3d_join_curves in step 8 — it erases all but one, and Undo
         brings back only the joined polyline;
       * all of step 9 branch B — the merge, the buffers that write ew_extent directly, and deleting the
         intermediates post no card at all. Confirm d there too.
     A headless worker posts no card, so there the confirmation applies to 8 and 9 in full.
   - Record the layer map you settled on, resolved to exact names, and use it for the rest of the recipe
     rather than re-deriving it per step.
   - civil3d_get_parcels(summarise = true) — how many parcels already exist.
   - civil3d_list_convertible_gdb_keys() — and READ THE layerName FOR ew_extent AND FOR
     lai_rd_centre_simple rather than assuming either.
     A conversion puts its output on the feature class's CONFIGURED layer, which is not necessarily the
     layer the drawing's existing objects of that class are sitting on. Measured on a real fixture: an
     interactive session and a headless worker resolved DIFFERENT layer names for ew_extent on the same
     drawing and the same project (AS-EW-EXTENT vs AS-EARTHWORKS-EXTENTS), and a different number of
     convertible classes with it — so converting interactively created a second layer and split the
     drawing's earthworks extents across two. If the configured layerName does not match the layer the
     existing objects are on, SAY SO AND ASK before converting; do not quietly create the second layer.
   - State what you found before doing anything in steps 6-9. If the drawing is already largely set up,
     say which steps you are skipping and why.

5) CHOOSE AND SET THE EXISTING SURFACE.
   - IT MAY ALREADY BE SET, AND THAT IS NOT A CONTRADICTION. Linking syncs the PROJECT's settings into the
     drawing, so a project that has been used before brings its existing-surface name and id down with it —
     measured on a first-time link, where civil3d_list_surfaces came back isSelected = true with a surface
     nobody had chosen in this drawing. So read it first and treat it as a CLAIM, exactly like a caller's
     layer name in step 4:
       * already set, and it passes the checks below  ->  keep it, say it came from the project, move on.
       * already set, and it FAILS the checks, or names a surface this drawing does not have  ->  say so
         and choose properly. A name inherited from another drawing is not evidence about this one.
       * nothing set  ->  the ordinary first-time case; choose as below.
   - civil3d_list_surfaces() gives `available`, which is a list of NAMES AND NOTHING ELSE — no point
     counts, no extents. So shortlist on the name, then confirm the choice against the surface itself.
   - SHORTLIST BY NAME. Existing ground goes by many names and every office has its own:
       * take it: EG, OG, EX, EXIST, EXISTING, EXISTING GROUND, NATURAL, NATURAL GROUND, NG, GROUND,
         SURVEY, TOPO, LIDAR, DEM, DTM, DSM, CONTOURS, and anything with a survey date in it.
       * reject it: PROPOSED, PR, FG, FINISHED, DESIGN, GRADED, PREGRADE, BALANCED, DATUM, TOP,
         COMPOSITE, and any surface named after a corridor — those are outputs, not ground.
       * match on word boundaries, not substrings. "PREGRADE" contains "GRADE" and "PROPOSED-EG"
         contains "EG"; neither is existing ground.
   - CONFIRM THE SHORTLISTED ONE before setting it: civil3d_check_surface(surfaceName = "<name>").
     - hasData = false or a tiny pointCount means an empty shell, whatever it is called. Not this one.
     - Compare extents against the Allsite extent from step 4's civil3d_get_site_summary. Real ground
       covers the site and usually overruns it; a surface that covers a fraction of it is a patch, and
       one that covers a different place is the wrong surface entirely.
       ON A FIRST-TIME LINK THERE IS NO allsiteExtent — nothing is converted yet, so get_site_summary says
       so and gives you drawingExtent only. Compare against that instead and note that it includes any
       stray geometry, or defer the comparison to after step 6. Do not skip the rest of the confirm for it.
     - summary.canBuildCorridor COMES BACK null WHEN THE DRAWING HAS NO ALIGNMENTS, which is the normal
       state here — a drawing being set up has no roads yet. null means "not assessed", not "no". The
       surface facts above are what you judge on; coverage is worth re-checking once there are alignments.
     - isOutOfDate = true is worth reporting but is not a reason to reject — say so and continue.
   - DECIDE, AND SAY HOW YOU DECIDED:
       * exactly one name shortlists and confirms  ->  use it, and name it in your report along with what
         made it the obvious one.
       * several shortlist  ->  ASK. Show the names with their pointCount and elevationRange; that is
         usually enough for a person to answer in one word.
       * none shortlist, or the only candidates fail the confirm  ->  ASK, and list every available
         surface. Do NOT fall back to "the one with the most points" — a big design surface beats a
         small survey every time, and this is the one wrong answer nothing downstream will reveal.
   - GETTING THIS WRONG IS INVISIBLE. Every elevation, every cut and fill number and every Level AI
     result is computed against whatever is set here, and all of them look perfectly reasonable when it
     is the wrong ground. That is why the rule is ask-rather-than-guess, and why the confirm is not
     optional.
   - civil3d_set_surfaces(existing = "<the name>"). LEAVE PROPOSED UNSET: a proposed surface is produced
     by loading Level AI results, so a drawing being linked for the first time has none, and there is
     nothing to choose.
   - Use this tool rather than civil3d_set_project_setting. It keeps the name and the surface's ObjectId
     in step and invalidates the grid-data and package caches — without which a later Level AI run reuses
     elevations from the previous surface, silently.

6) MAKE THE LOTS INTO PARCELS — only if they are not already.
   - SKIP THIS if step 4 found parcels matching the lot boundaries. An Allsite lot IS a Civil 3D parcel,
     so a drawing whose lots are already parcels needs nothing here.
   - HEADLESS: not available (step 0). Stop and say the parcels must be created interactively.
   - Get the boundaries: civil3d_get_layer_objects(layer = "<the lot layer>") if you have the layer, or
     work it out from step 4's layer counts. Each must enclose an area on its own — a closed polyline,
     circle or ellipse. Several open lines that together bound a lot are not enough; join them first with
     civil3d_join_curves.
   - civil3d_convert_objects_to_parcels(handles = [<EVERY boundary>], tidyTolerance = <0.1 metric,
     1.0 imperial>).
   - ONE CALL FOR THE WHOLE SITE. There is no batch limit, and splitting defeats the tidying: a boundary
     shared across the seam between two batches is never snapped to its neighbour.
   - SET tidyTolerance. Boundaries from CAD or an import are nearly-but-not-exactly shared, and two lots
     whose common edge is 2 mm apart do not make two parcels — Civil 3D derives a third, ribbon-thin one
     between them. Err WIDE: 0.1 m is an order of magnitude below any separation two real lot boundaries
     would have, and it was measured on a 700-lot import where 0.05 still left slivers. Tidying replaces
     the boundaries, so their handles change; the reply lists what it used.
   - THE IMPERIAL FIGURE IS 1.0 ft, NOT 0.33. It is deliberately not 0.1 m converted: 0.33 ft was exactly
     that, and it is too tight on a real site. Measured on the same 595-boundary imperial import — 0.33 left
     a sliver (smallest parcel 8.34 ft²), 1.0 left none (smallest 2,060 ft², a real lot). Erring wide costs
     nothing here and a missed sliver cannot be deleted afterwards, so prefer the wider figure. If a client
     really does have lots under a foot apart, that is a drawing to ask about rather than tidy.
   - READ `slivers` AND `sliverParcels` IN THE REPLY. They are a worklist, not a warning. A sliver parcel
     CANNOT BE DELETED — not through the API, not by selecting it in Civil 3D and pressing Delete — and a
     zero-area parcel counts as a lot to extraction. A drawing with any is not ready for a design run.
     Tell the user, and say the fix is to undo and re-run wider, not to clean up afterwards.
   - A `sliverParcels` ROW WITH A HEALTHY AREA IS NOT A MISTAKE. Each row carries `meanWidth` and `reason`
     as well as `area`, because a ribbon is caught by SHAPE: a strip running a whole frontage can hold
     several hundred square feet and still be an artefact of two edges that failed to weld. Read `reason`
     before deciding a row was flagged wrongly, and do not report the count as an area problem.
   - READ `swallowedByExistingParcel` TOO, and treat any non-zero value as lots MISSING from the site. It
     counts boundaries that enclosed a real area and still produced no parcel, because something laid over
     them was converted first and took the ground. That is not bad geometry and re-running those handles
     alone will not fix it — find the overlay that was NOT excluded, convert it separately, then re-run
     them. Measured on a 596-lot import: four blanket superlots the exclusion missed cost 72 real lots.
   - A boundary laid ACROSS the lots (a stage outline, a catchment) is excluded automatically and
     reported. That is correct: left in, every lot edge crossing it becomes a cut. The check is not
     infallible — it needs a boundary to swallow a dozen others AND to account for at least half the area
     it swallows. BOTH halves let things through, and the second one is not about SIZE: measured on a
     596-boundary fixture built with deliberate overlaps, the check found 12 and missed two that sat over
     436 and 458 lots, because each accounted for only 16% and 31% of what its bounding box enclosed. On
     extents alone that is indistinguishable from a perimeter frame, which must be kept. So do NOT assume a
     missed overlay is a small one.
   - THIS IS SURVIVABLE BECAUSE OF THE ORDER, not the exclusion. Boundaries are converted smallest-area
     first, so a missed overlay is built after the lots beneath it, finds its ground already taken, and is
     reported instead of taking theirs. `swallowedByExistingParcel` is how you find out it happened — and a
     large value there is the signature of a missed overlay, not of bad geometry.
   - `counts` in the reply reconciles the numbers, and `created + skipped` NEVER has to equal `requested` —
     not only when you tidy. `created` counts PARCELS while you passed BOUNDARIES, and one boundary yields
     several parcels where its segments cross a parcel that already existed; tidying also replaces the
     boundaries outright. So reconcile on the boundary counts, which is what `counts.note` spells out:
     `boundariesConverted + skippedAtCreation` against `boundariesAfterTidy` (or against
     `requested - rejectedUpFront - overlaysExcluded` when you did not tidy). `created` EXCEEDING
     `boundariesConverted` is a normal outcome, not a discrepancy. Read those before concluding objects went
     missing.

7) SET THE CATEGORY ON THE RESIDENTIAL LOTS.
   - Find the fields first: civil3d_get_schema_fields(gdbKey = "b_parcels_pr"). The category is normally
     TYPE (the lot type, usually "NORMAL" for an ordinary residential lot) with LAI_TYPE as the subtype
     (a single-family product, for instance). BOTH ARE LIST FIELDS AND THE LISTS ARE PER PROJECT — read
     allowedValues and use the list's own spelling. Do not write a value you have not seen there: an
     out-of-list value is rejected, or worse, silently replaced by the field's default.
   - Get the areas: civil3d_get_parcels(limit = <above the count from step 4>). Every row has handle and
     area; summary has count/min/median/mean/max over ALL of them even when the rows are capped.
   - Decide which are residential BY SIZE, and state the rule you used:
       * Start from the median. Lots between 0.5x and 2x the median area are the residential fabric on
         almost any subdivision.
       * Then look at what falls outside and say what it is, rather than forcing it in. Much larger is
         normally a reserve, a stage boundary, a super-lot or the balance land; much smaller is normally
         a sliver from step 6, or an access handle.
       * DO NOT TRUST summary.histogram TO FIND THE CLUSTER. It is ten equal-width buckets from min to
         max, so a single 40-hectare balance lot puts every real lot in bucket 0 and the distribution
         looks like one spike. Cluster the raw areas yourself; use the histogram only as a check.
       * If the sizes are genuinely bimodal — two lot products on one site — that is a question for the
         user, not a rule to invent. Show both clusters and their counts.
   - Show the user before writing: civil3d_select_objects(handles = <the residential set>, zoom = true),
     and state the count and the size band. Skip the zoom in a worker; nobody is watching.
   - Write ONCE for the whole set: civil3d_set_property_data(handles = <the same handles>,
     gdbKey = "b_parcels_pr", values = <the category values>). One call is deliberate — it runs in one
     locked transaction that commits only on success, so the batch is all-or-nothing. Per-object calls
     would each be their own transaction and could leave the edit half applied.
   - Verify by re-querying, not by trusting the write:
     civil3d_query_objects(gdbKey = "b_parcels_pr", field = "TYPE", value = "<what you wrote>").
   - Report the parcels you did NOT categorise, and why. That list is the useful half of this step.

8) MAKE THE ROAD CENTRELINES (lai_rd_centre_simple).
   - SKIP if step 4 already found lai_rd_centre_simple objects, and skip if the drawing has no road
     geometry at all — say so rather than synthesising roads, which nothing here can do.
   - SKIP IF THIS IS A CORRIDOR PROJECT. If step 4's civil3d_get_site_summary shows lai_rd_region or
     lai_rd_alignment counts, the roads are already Civil 3D corridors and simple centrelines DO NOT
     APPLY — that class stays nearly empty on a corridor site by design, and converting the CAD
     centrelines underneath a corridor would describe the same roads twice. A raw CAD drawing, which is
     what this recipe is for, has neither.
   - lai_rd_centre_simple IS THE ONLY ROAD CLASS YOU CAN CONVERT INTO. Every other lai_rd_* class —
     lai_rd_alignment, lai_rd_centreline, lai_rd_region, lai_rd_extent, lai_rd_centrepoints — is written
     by a design run rather than authored, so none of them is user-convertible, none appears in
     civil3d_list_convertible_gdb_keys, and asking for one is refused. Do not go looking for a better
     match: this is the whole route from CAD geometry to roads in the model.
   - Get the objects: civil3d_get_layer_objects(layer = "<the centreline layer from step 4>").
       * They are OPEN polylines. A centreline that arrives as several segments end to end is ONE road,
         and must be joined with civil3d_join_curves FIRST — each polyline becomes one road section with
         its own stationing, so a road left in six pieces is six roads to the design.
       * For a whole drawing of loose centreline pieces, civil3d_prepare_road_centrelines does the joining
         on copies: one polyline per road (straightest continuation through junctions), loops and
         self-crossings cut. Show the user its roadHandles, then convert THOSE handles here.
       * An existing Civil 3D Alignment is also accepted, and behaves differently — see below.
   - READ THE layerName FOR lai_rd_centre_simple, as step 4 says. The conversion MOVES what it converts
     onto the feature class's configured layer; it does not leave it where it was. If the drawing already
     has objects of this class on some other layer, say so and ask before splitting them across two.
   - civil3d_convert_objects(handles = [<the centrelines>], gdbKey = "lai_rd_centre_simple").
   - HEADLESS: the tool is served in a worker, unlike step 6's — but the polyline promotion has not been
     MEASURED there, only reasoned about, so treat a worker run of this step as the first one. `objects`
     coming back with alignments is the proof it worked; every handle landing in `schemaNotAttached`
     instead is what it looks like if the promotion is the thing accoreconsole will not do. Say which you
     got rather than reporting the call as simply done.
   - A POLYLINE IS REPLACED, NOT TAGGED, AND THE ORIGINAL IS ERASED. The conversion promotes it to a
     Civil 3D Alignment and deletes the polyline, so the handles you passed DO NOT EXIST afterwards — the
     reply's `objects` carries the new ones, and that is why `schemaNotAttached` is a COUNT rather than a
     list of handles. An Alignment passed in instead is tagged in place and keeps its handle. Read
     `objects` for what you now have; do not re-use the handles you sent.
   - DO NOT PROMOTE THE POLYLINES YOURSELF FIRST. civil3d_create_alignment_from_polyline builds the same
     alignment by the same route, but a plain new alignment is auto-tagged lai_rd_alignment — the wrong
     class, and one it cannot hold alongside the simple-road set — so you would have to undo that before
     converting. One civil3d_convert_objects call does the promotion and the tagging together.
   - A NON-ZERO `schemaNotAttached` IS USUALLY A LOCKED LAYER: nothing can be written to an object on
     one, and the skip is not reported per object. Unlock the layer and re-run those handles.
     `removedGdbKeys` is worth reading in the same reply — it names any feature class whose schema was
     stripped off the same objects, which is expected on an alignment that was carrying lai_rd_alignment
     and is a surprise worth reporting on anything else.
   - DO NOT WRITE THE ROAD ATTRIBUTES BY HAND. The conversion sets ROAD_CATEGORY to LOCAL and derives the
     dependent fields from the project's road table row for it — design vehicle, design speed, min/max
     grade and the three K limits — so a converted road arrives configured. Setting them yourself
     duplicates that and risks disagreeing with it. If a road is genuinely not a LOCAL road, change
     ROAD_CATEGORY and the dependent fields are recalculated from the new row; do not edit them
     individually.
   - THE CORNERS STAY SHARP, and that is intended. The promotion adds no curves between tangents, so a
     centreline drawn as straight segments becomes an alignment with hard PIs. CURVE_RADIUS,
     INTERSECTION_RADIUS, CUL_DE_SAC_RADIUS, BULB_RADIUS and BULB_EXIT_RADIUS come down from the
     project's Layout Assist settings. civil3d_create_simple_road_corridor (Generate Road Corridor)
     builds the curb returns from INTERSECTION_RADIUS and the knuckles from BULB_RADIUS, but it builds
     on the centrelines AS DRAWN: it does not curve their PIs by CURVE_RADIUS. Only the superseded
     Layout Assist road run (civil3d_run_layout_assist_roads) does that. So a road built this way keeps
     its sharp PIs; if the user wants them curved, say so and ask, rather than filleting here unasked
     or reporting CURVE_RADIUS as applied. BULB_EXIT_RADIUS is the curve where the road tangents
     meet the bulb, so it does nothing on a road with no bulb and no cul-de-sac, and blank (or zero)
     on it means "use this road's INTERSECTION_RADIUS" rather than "square corner" — do not write a
     number onto it just to fill it in.
   - CHECK WHAT YOU JUST BUILT: civil3d_check_road_alignments. It is a read, it takes a second, and it
     catches the three things that are invisible here and only surface as odd output later — two
     alignments on the same line (one road described twice, so the modifiers may be built from the wrong
     one's road data), an alignment ending short of the one it meant to join (no junction found there, so
     no kerb return), and an alignment left untagged. A run reports the same three, but only after
     extraction. Fix what it names before step 9 rather than after a run.
   - IF YOU ALSO CONVERT KERB / CURB LINES (lai_road_modifiers), SET IS_LAST ON THE OUTER ONES.
     IS_LAST is what FRAMES THE ROAD EXTENT: the run treats the modifiers carrying it as the outside
     edge and builds the extent from them, joining any orphaned line to its nearest unconnected
     neighbour. It defaults to false, so a freshly converted set frames nothing at all.
   - WITHOUT ONE, PREPARE FAILS RATHER THAN WARNING. Input validation stops the run with
     "No road modifiers with IS_LAST set to 'Y' found in the input data" — the modifiers are grouped by
     that value and the group has to exist, so nothing downstream of it runs. This is not a review item
     you can clear afterwards; the run ends there.
   - PASS true, NOT "Y". It is a true/false field in the drawing, so
     civil3d_set_property_data(gdbKey = "lai_road_modifiers", handles = <the outer ones>) with IS_LAST
     set to true. The string "Y" is REJECTED here ("is a true/false field; pass true or false"). "Y" is
     only what it becomes on export, which is why the failure above names 'Y' and why
     civil3d_get_allsite_feature reads the flag back as "Y"/"N" — the drawing and the model spell the
     same flag differently and only the drawing's spelling is accepted by this tool.
   - THE OUTER EDGE ONLY, AND MIND THE GAPS. Inner modifiers stay false — flagging everything does not
     make a better extent, it makes an ambiguous one. Because the extent is built by connecting the
     flagged lines up, a wide gap between two of them is a gap in the extent: frame it with a ROAD END
     modifier rather than flagging more lines to reach across it.
   - Report the count converted, and anything you skipped and why.

9) MAKE THE EARTHWORKS EXTENT (ew_extent).
   - SKIP if step 4 already found ew_extent objects.

   BRANCH A — the caller named an earthworks extent layer. Use it; do not synthesise one.
   - handles = civil3d_get_layer_objects(layer = "<that layer>").
   - Check they are closed polygons. An open polyline is not an extent.
   - civil3d_convert_objects(handles = handles, gdbKey = "ew_extent").
   - Prefer civil3d_convert_objects over civil3d_select_by_layer + civil3d_convert_selected_objects: the
     second route puts the drawing's selection between two calls, so anything that changes the selection
     in the gap changes what is converted — and the reply looks identical either way.

   BRANCH B — no extent layer. Build one from the lots.
   - Get every parcel handle: civil3d_get_parcels(limit = <above the count>).
   - MERGE: civil3d_gis_merge(sourceHandles = [<all parcels>], replace = false,
     outputLayer = "_ALLSITE_EW_WORK"). Parcels are protected geometry, so the op returns the combined
     outline as new CAD geometry and does not touch the parcels themselves — which is what you want.
   - BUFFER OUT, THEN BACK IN. This is a morphological closing: it fills any gap or sliver narrower than
     twice the distance and leaves everything wider alone.
       * out: civil3d_gis_buffer(sourceHandles = [<merged>], distance = +d, joinType = "mitre",
              dissolve = "all", replace = false, outputLayer = "_ALLSITE_EW_WORK")
       * in:  civil3d_gis_buffer(sourceHandles = [<the outward result>], distance = -d,
              joinType = "mitre", dissolve = "all", replace = false, outputGdbKey = "ew_extent")
       * The inward pass writes ew_extent directly through outputGdbKey, so branch B needs no separate
         conversion step. outputGdbKey only works with replace = false.
       * USE joinType = "mitre". The default round join rounds off every convex corner by d on the way
         out and does not restore it on the way in, so a rectangular site comes back with rounded corners.
       * CHOOSING d IS THE WHOLE DECISION. State it, and say why:
           - Slivers and digitising gaps only: d = 2 m (6 ft). Small enough to change nothing real.
           - Closing the ROAD RESERVE so the extent covers the roads too: d must exceed half the widest
             reserve, so 10-15 m on a typical subdivision. That also swallows every real notch narrower
             than 2d — a reserve, a watercourse, an excluded lot. It is a design decision, NOT a default.
             Ask, or use the small d and say the extent follows the lot fabric only.
       * Buffering is not free: each pass is a service call over the whole site. Do not tune d by trial
         and error on a large drawing — look at the result once and report.
   - CLEAN UP the intermediates with civil3d_delete_entity: the merged outline and the outward buffer.
     Left behind they are untagged polygons on a working layer that the next person reads as design
     geometry.
   - Check the result before moving on: civil3d_measure_objects on the extent, against the site extent
     from step 4's civil3d_get_site_summary. An area wildly different from the site is the signal that d
     was wrong, or that the merge picked up a stray parcel.

10) GENERATE POTENTIAL WALLS — only if this site has single-family normal lots.
   - WHY HERE: the candidates are groundwork, not an output anyone asked for yet. Having them in the
     drawing before the first Level AI run means the walls are already there to promote when a run comes
     back non-viable, which is the state they are usually wanted in. It costs one round trip and changes
     nothing about the design on its own.
   - THE CONDITION IS TWO FIELDS, not one. LAI_TYPE is named "Normal Parcel Subtype" — it is the subtype
     OF a normal parcel — so "single-family normal lots" means TYPE = "NORMAL" AND LAI_TYPE one of the
     SINGLE FAMILY values. Read both lists with civil3d_get_schema_fields(gdbKey = "b_parcels_pr") and
     use the list's own spelling; they are per project, and the imperial list differs from the metric one.
     civil3d_query_objects(gdbKey = "b_parcels_pr", field = "LAI_TYPE", value = "<each SINGLE FAMILY
     value>") gives the counts.
   - SKIP, and say you skipped it, when there are none. Multi-family, commercial, super-lot and carpark
     sites get nothing useful from this: the generator lays candidates along lot boundaries, so a site
     without a single-family fabric produces walls nobody will promote. Skipping is the right answer,
     not a failure.
   - Step 7 must have run first. The vehicle-crossing prerequisite places crossings per lot FROM the
     lot's product, and the wall generator cuts its road-frontage gap on the crossing — so a run before
     the categories are set produces frontage walls with no driveway gap. If step 7 was skipped, skip
     this too.
   - Development only. Verify the Dev extension and an authorised test project with
     `jobEnvironment: Development` in civil3d_get_project_settings. Skip if unverified.
   - Ask for separate approval to generate candidates. Explain that the run turns their layer on.
     If approved, call civil3d_run_layout_assist_walls() and poll
     civil3d_get_operation_status(operation = "Layout Assist Walls") until it finishes.
   - Report the candidate count without promoting anything. Inspect the layer with
     civil3d_list_layers(nameFilter = "POTENTIAL"). Ask separately before changing visibility
     with civil3d_set_layer_visibility. Leave it unchanged without approval.

11) VERIFY AND REPORT.
   - civil3d_get_site_summary() again — the counts should now show b_parcels_pr, lai_rd_centre_simple and
     ew_extent.
   - RUN LEVEL AI PREPARE FIRST, and wait for it. civil3d_level_ai_prepare(), then poll
     civil3d_get_operation_status(operation = "Level AI Prepare") until it finishes — it is minutes, not
     seconds, and the call returns as soon as the run STARTS. It is available headless.
     Two reasons it comes before validation, and both matter:
       * it runs the LOCAL pre-validations that nothing else does — corridor loops, region overlaps,
         missing targets, gaps — so it catches a class of problem civil3d_run_validation never looks at;
       * it POPULATES THE PROJECT CACHE the service-side validation reads. Without it every
         civil3d_run_validation call fails with INTERNAL "No project cache found for project_key <key>,
         run cache populate endpoint" — measured on a linked, fully-built drawing. That message names an
         internal endpoint and tells you nothing useful; the answer is always "Prepare has not run".
     If Prepare reports validation findings of its own, deal with those before going on: they are about
     the design being buildable, which is a stronger claim than the checks below.
   - civil3d_run_validation(validationType = "lots"), then again with "earthworks-extents", and with
     "road-center-lines" if step 8 ran. THE ARGUMENT IS REQUIRED and there is no whole-drawing sweep: each
     call validates ONE type, so validate the things this recipe built. A wrong or missing type is refused
     with the full list of valid ones, which is the way to find any others worth running — worth doing for
     the roads, since the registry carries several road types and which of them reads a simple centreline
     is better found from that list than assumed.
   - Do NOT reach for civil3d_extract_design_data(includeProcessing = true) to populate the cache instead.
     It does populate it, and safely — a narrowed whitelist is ignored and a full extraction forced, so it
     cannot leave the server holding a partial package. But it does NOT run the local pre-validations, so
     using it here buys a passing validation on a design Prepare would have refused.
   - Then civil3d_get_validation_review_items(). A priority-9 point blocks a design run, so finding them
     now is the point of this step. Use civil3d_ask_allsite_support_validation(), or the
     explain_validation_review_items recipe, if they need explaining — that service answers about THIS
     run's items, which is why it beats reasoning about the codes yourself.
   - SAVE. Headless: headless_save(workerId). Interactive: the drawing is live, but say whether it has
     unsaved changes rather than leaving the user to guess.
   - Report in this shape: which steps ran; which were skipped and why; the project key and coordinate
     system; the parcel count, the residential count and the size band you used; the road count; how the
     extent was made and with what d; any slivers (the worklist); the potential wall count if step 10 ran,
     or the reason it did not, said plainly as a skip rather than left out; any validation points. If you
     stopped, say at which step — a drawing that is linked but
     has no parcels, and one that has parcels but was never linked, are different problems.
