---
name: allsite-diagnose-non-viability
description: Explain why a Level AI run came back non-viable (or what-if) and propose what to change so the site can grade. Use when asked why a site or run is non-viable, why it cannot grade, what the viability spine, range design or constraint profile shows, or how to fix a non-viable Level AI result - reads the run's review results and constraint profiles, plots them over the design, and proposes grade breaks, wall heights, grade changes or settings to relax.
---

> **Dev pilot only.** Allsite MCP is not yet in production.

**Operating rules take precedence throughout.** Read first. Confirm the original DWG, project and units. One owner per drawing. Never open linked copies. Ask the engineer before every write, including selection, export, review points and Prepare (which saves the DWG). Require any client approval form. Stop on unsupported tools, ambiguous targets or unexpected results.

# Explain a non-viable Level AI run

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

The evidence is in the review folder the last Level AI Results load wrote beside the drawing
(`Review\<drawing name>\`). `civil3d_get_review_results` and `civil3d_get_constraint_profile`
find it from the active drawing and need no project initialisation; the plot, site summary and
surface tools do. If one of those says the drawing is not ready, `civil3d_initialise_project()`,
poll `civil3d_get_operation_status(operation = "Initialise Project")`, and retry — the
`allsite-promote-grade-breaks` skill spells that recovery out.

If `civil3d_get_review_results` finds no review folder, no results have been loaded into this
drawing yet: say so and offer to run Level AI Results rather than diagnosing from nothing.

## Procedure

Diagnose a non-viable Level AI run and PROPOSE FIXES. The deliverable is a marked-up plan — areas
circled where grade breaks should be added, arrows where overland flow paths should run — plus the
arithmetic that justifies each one.

A site is non-viable when it cannot be graded within the maximum grades it has been given. That is
an arithmetic fact, not an opinion, and the whole recipe is about producing the numbers. A run
that exported its constraint profiles has already written them down — the lowest and highest
level every constraint allows, sample by sample along each viability spine — and step 3 is then
READING them, not rebuilding them from rasters and surface samples.

DIAGNOSING IS READ-ONLY. Steps 1-5 must not change the drawing: no conversions, no property
writes, no new geometry. The deliverable is the marked-up plan and the arithmetic behind it, and
every mark on it is a PROPOSAL for the user to accept or reject. Step 6 is where you offer to
apply them, and only after they say so.

## The feature classes, because three of them have a near-twin that is wrong

- Earthworks extent: `ew_extent`. NOT `ew_extent_boundary` — that one clips the returned surface
  and contains a bounding-box rectangle, so it plots as a false site boundary and would give
  nonsense tie-in levels.
- Grade breaks (retaining walls): `ew_retainingwalls` — the walls actually drawn.
  `ew_retaining_whatif` is CANDIDATES, not design. Never draw it as built; cite it as the source
  of proposals. An empty `ew_retainingwalls` is a finding, not a wrong key.
- Road layout to LOOK at: `lai_rd_alignment`. But AN ALIGNMENT IS NOT A CENTRELINE — that class
  also holds cul-de-sac and knuckle rings, curb-return fillets and offsets — so anything that has
  to TOUCH a centreline, which is every OLFP you propose in step 4, must use the PROCESSED
  `lai_rd_centreline` instead (step 4 says how to get it). On one corridor site an OLFP was
  extended 25.7 m onto the nearest alignment, the intersection was confirmed, and `OLFPConnectivity` still failed:
  that alignment ringed a knuckle, and the real centreline was 6.7 m away the whole time.
  `lai_rd_centre_simple` is the simple-corridor form and does not apply on a Civil 3D corridor
  project, where it will be nearly empty.
- Overland flow paths: `sw_olfp`. Parcels: `b_parcels_pr`.

To get the GEOMETRY of any of them: `civil3d_find_objects(gdbKey)` for the handles, then
`civil3d_get_allsite_geometry(handles)`. That tool does NOT take a gdbKey and will refuse the
call if you give it one.

## 1. Get the evidence

`civil3d_get_review_results`, and read BOTH halves of what it returns — they are different
failures with different fixes, and a site can have each at once:

- `spine.hasFeatures` TRUE — non-viability stretches across the site. The spine is the path it
  fails along, segments worst-first by meanSeverity. This is what the fall budget in step 3 is
  for.
- `range` — pinnedCells have no room to move; invertedCells have min ABOVE max, so the
  constraints contradict each other. NO grade break satisfies a contradiction, so inverted cells
  are a constraint conflict to resolve, not a grading problem. Report them separately with
  `invertedExtent` for where. Check this even when the spine is populated: a site whose spine
  looks like a fall problem can be 40% inverted underneath, and then the fall budget is not the
  headline.
- `diagnostics` — what the run SAMPLED along each spine, when this results load carried it. With
  `diagnostics.present` true the fall budget in step 3 is read, not rebuilt: the run propagated
  every constraint it honoured to every cell and wrote the two bounds down. Note `generation`,
  the `viabilityPlan` path, and `spines` — one line per spine, worst first, with mean and max
  conflict (a height, in drawing units), length, and whether each end is a boundary tie-in
  (`isEwBoundary`) or a junction with another spine (`connectedToOtherSpine`). Their `order` is
  the `spineOrder` on the spine segments and the `spine` argument of step 3. `present` false
  means the results run predates the diagnostics export, or was loaded by an older build; step
  3b is then the long way.

Then `civil3d_get_site_summary` and note the counts of `ew_retainingwalls`, `ew_retaining_whatif`
and `sw_olfp`. Zero drawn grade breaks on a failing site is usually the headline. For anything
spatial use its `allsiteExtent`, which covers the design objects — NOT `drawingExtent`, which
takes in profile views, labels and any stray object at the origin, and has been measured over a
thousand times too wide.

## 2. See it

`civil3d_plot` with gdbKeys `b_parcels_pr`, `lai_rd_alignment`, `ew_retainingwalls`, `sw_olfp`,
`ew_extent`; put `ew_extent` in `outlineOnly` or its fill washes out everything inside it. Add the
spine as an overlay, using each segment's meanSeverity as its `width` so the worst runs read as
the thickest lines. Keep the returned extent and layer colours — you will want them when you
describe what you found.

CHECK `featuresSkipped` AND THE LEGEND against what you asked for. A layer whose features all fail
to render is reported only as a number, and it drops out of the legend rather than appearing empty —
so a plot missing the class the diagnosis is about looks like a clean plot. If a gdbKey you passed
is not in `layers`, say so and do not reason about that class from the picture.

When `diagnostics.viabilityPlan` is set, SHOW IT TOO — `![Level AI viability plan](path)`. It is
the run's own plan: the design range as a heat map with the spines drawn on it and NUMBERED, and
those numbers are the `spine` values step 3 reads. Your plot carries the handles and the layers
the run did not draw; the run's carries the range under the spines. The reader wants both.

## 3. The conflict — read it, do not rebuild it

A site is non-viable where the LOWEST level the constraints will accept is above the HIGHEST level
they will accept. The run propagates both bounds to every cell — tie-in levels at the earthworks
boundary, maximum grades band by band, grade-break heights, road cross-falls — and along each
spine it wrote them down. So the fall budget is `minimumLevel` against `maximumLevel`, sample by
sample, and the DEFICIT is the gap between them. Skip to 3b only when `diagnostics.present` is
false.

`civil3d_get_constraint_profile(spine: 1)` reads the worst spine; read the next one or two with
`includeSamples: false` to see whether they fail the same way. Everything is in drawing units and
the reply says which. Field names inside `explanation` carry the unit as a suffix — `_ft` on an
imperial project, `_m` on a metric one — and are written without it below. SHOW `image` in your
reply, `![spine 1](path)`: it is the run's rendering of exactly this data, the no-feasible-level
band shaded, the two bounds as lines, the maximum grade stepping along the bottom.

Read it in this order:

- THE GAP. `spine.meanConflict` and `maxConflict` are how far the minimum required level sits
  ABOVE the maximum permitted one, averaged and at worst — a height, not a grade. `worst` says
  where, with the coordinate to plot. `explanation.conflict.intervals` says how much of the run
  is in conflict; a `positive_fraction_of_evaluated_length` near 1 is the whole spine failing,
  not a local pinch.

- THE TWO ENDS. `start` and `end` carry existing ground, minimum required and maximum permitted
  at each end of the constrained run.
  - `isEwBoundary` true is a tie-in to existing ground. Its `maximumPermitted` normally sits at
    or just under `existingGround` — the CEILING is pinned there. So if `minimumRequired` at that
    same end is well ABOVE the ground, the FLOOR is being forced up from somewhere else: the
    design would have to fill at a boundary it must meet, which no grading achieves.
  - `connectedToOtherSpine` true is a junction: the bound at that end arrives from the other
    spine (`explanation.endpoints.A|B.shared_with_spine_orders` names it), so the cause may be
    on that one.
  - `constraints` lists any control the run recorded AT the end. It is usually empty, and that is
    information rather than a gap: the input governing a bound is normally elsewhere on the
    connected surface, not at the end you are looking at — `explanation.glossary.propagation`
    says exactly this.
  - `explanation.endpoint_differences` is the end-to-end arithmetic — existing ground A minus B,
    minimum A minus B, maximum A minus B. When the ceiling falls end to end by about the ground
    fall and the floor falls by much less, the floor is what cannot follow the ground down, and
    the difference between those two falls is the size of the fix.

- WHERE THE FALL GOES. `explanation.grades.raw_raster_caps.maximum.runs` is the maximum grade as
  constant runs along the spine, each with the surface bands it lies on. A cap of 0.00001 is a
  FLAT PAD — a building slab — and every unit of length at that cap is length across which the
  floor cannot drop and the ceiling cannot rise. `explanation.surface_evidence` totals it per
  surface type: `sampled_length`, the nominal fall the caps would allow across it
  (`raw_raster_cap.nominal_cap_times_distance`), and how far each bound ACTUALLY moved across it
  (`minimum_required.observed_fall_A_to_B`, `maximum_permitted.observed_fall_A_to_B`). The surface
  with the length and no movement is where the budget is spent; the one whose bound moved as far
  as its cap allows is already doing all it can.

- WHAT IT CROSSES. `explanation.surface_bands` (what lies under each stretch, by chainage) and
  `explanation.crossings` (parcel lines, roads, grade breaks, OLFPs, by chainage). A crossing of
  kind "Grade break" is an existing step whose `LAI_MAXHEIGHT` might be raised, and
  `grades.nominal_wall_height_accounting` totals what the crossed breaks are allowed. A road
  crossing has its own record under `grades.road_pavement_estimates` when the run could estimate
  one: `crossing_angle_degrees` near ±90 is ACROSS the road, where the cross-fall rather than the
  longitudinal grade is the cap, and `reason: no_road_centreline_crossing` means the spine
  touched the corridor without crossing a centreline.

- THE GROUND INSIDE, AGAINST BOTH BOUNDS. `existingGround` is recorded only outside the
  earthworks extent and at the two ends. For the ground between, `civil3d_sample_surface` with
  `points` built from `samples.x` and `samples.y` (every few samples is enough). Then set it
  against BOTH bounds, not just the floor — this is the reading that separates the two halves of
  the failure. Floor above the ground is fill being forced. CEILING BELOW the ground is cut being
  demanded and capped, and it is easy to miss because the recipe's attention is on the floor. A
  stretch where both are true has no feasible level at all, and no amount of fall found along the
  spine changes that. Count the samples in each state and report the counts.

- OFFSET FROM THE GROUND — the pattern the along-spine caps do NOT explain. Take floor minus
  ground and ceiling minus ground at both ends and along the run. A floor that rides a
  near-constant height ABOVE the ground along a whole road — the same 8-10 units at both
  boundary tie-ins, at every junction, flat across a road band whose cap would have let it drop
  (`surface_evidence` for Road: `minimum_required.maximum_absolute_slope` near zero against a cap
  of several percent) — is not being spent along the spine. It arrives from the SIDE, and there
  are two ways it does, which want different fixes:
  - A SPARSE FLOOR SOURCE somewhere off the spine. Two of these exist:
    - **Overland flow paths**. A flow path has to keep falling to its outfall, so it plants a
      minimum level along its WHOLE ROUTE. Usually the larger of the two by a long way — on one
      measured site it set the adopted floor at 292 cells against 4 for services, sitting up to
      14 ft above the ground, with the floor's lift over the ground decaying from +5.5 ft within
      20 m of a path to below ground past 100 m. The flow paths themselves are in the drawing
      as `sw_olfp`, so where they run is always readable even when their levels are not.
    - **Service connections**. One cell per building: the level the pad must sit at for its
      lateral to reach the existing gravity main.
      `civil3d_get_site_summary`'s `ww_link` / `sw_link` counts say whether existing services are
      in the model at all — they are what "Include Existing Services" enforces.
    Both TRAVEL, which is why neither shows on the spine: the flat slab spreads a pad's fill
    across it, the lot grades carry it to the road, and the run's drainage step propagates it
    further.

    PER-CELL NUMBERS FOR EITHER ARE AVAILABLE ONLY ON OLDER PACKAGES. They come from
    `olfp_min_levels.tif` and `DesignFloor.tif`, which the results export shipped for one period
    and no longer does, so `floorSources` reports each one `present: false` on a current run and
    the comparisons below simply are not there. Check `floorSources` before planning around
    them: where they are present they are the most direct evidence of an off-spine cause there
    is, and where they are not, say that the per-cell reading was not available rather than
    concluding the source is absent. Without them the route is the qualitative one — where
    `sw_olfp` runs relative to the lift, and whether existing services are in the model at all —
    and it names a suspect rather than measuring it.

    When they ARE present, read the three comparisons in this order:
    - `aboveMinDesign` FIRST: the cell's level against the adopted minimum design level AT THAT
      CELL. Zero means this constraint is exactly what sets the design there — `bindingCells`
      counts them. This is the one that identifies a cause.
    - `aboveGround`: the same level against the ground the RUN worked from. A binding cell that
      is also ABOVE the ground is demanding fill, and that fill is what travels. Binding but
      below ground costs nothing. Null whenever the package has no `ExSubgrade.tif`, which is
      the normal case now that the export no longer ships it; fall back to
      `civil3d_sample_surface` at the cell and say the ground came from the drawing.
    - `aboveSpineFloor` compares against the floor on the SPINE up to a corridor away — the worst
      path across the site — so it reads far more negative, and a cell that binds at its own
      building can still sit tens of units below it. Do not read that as the source being
      irrelevant; read it as the spine carrying more lift than this source accounts for, and say
      how much more.
    Where the service is the bound, no grade break, wall or cap touches it: the remedy is a
    setting — "Include Existing Services" off, or a deeper main — settled by a what-if run.
  - THE LOTS UPHILL OF THE ROAD. A lot's cut limit holds its pad near the ground; the maximum
    lot-to-road grade caps how far below that pad the road may sit; so where the ground climbs
    away from the road faster than that grade allows, the road's floor is the uphill pad's level
    minus what the grade lets it drop across the setback — a constant height above the ROAD's
    ground for as long as the cross-slope lasts. A grade problem, but ACROSS the spine, which
    the along-spine profile cannot show. Test it: `civil3d_sample_surface` on a short line
    perpendicular to the road at `worst`, through the adjoining lot, and compare the rise with
    the lot's grades (`civil3d_get_allsite_feature` on the parcel) over that distance. If the
    ground beats the cap, the fix is a grade break between the lot and the road (or along the
    lot's rear) so the pad can step down to it — the ordinary remedy again, placed transversely.
  A ceiling that rides just UNDER the ground along lots and pads is the fill limit on those
  lots, carried to the road by the same relationship. Say which of the two floor mechanisms the
  evidence supports, and what you checked; do not name services as the cause on the strength of
  the offset alone.

### What consumes the range, and how to tell which of them did it here

The two bounds are not authored; the run BUILDS them, in one pass from below and one from above,
and every step of each pass tightens what is left between them. Non-viability is the two passes
crossing. So "why is this site non-viable" is really "which steps consumed the range", and the
answers below are the ones that show up, roughly in the order they tend to matter. Do not stop at
the first that fits — say which you checked, and report the ones you ruled out too, because the
cheap remedies attach to different causes:

1. DRAINAGE. Every cell has to shed water, so the run removes depressions — raising the floor to
   fill a hollow and lowering the ceiling to keep a fall. On a site whose flow paths run a long
   way to an outfall this is routinely the largest single consumer on BOTH sides, and it is the
   one a fall budget along the spine cannot see, because it acts across the surface rather than
   along a path. The tells: `floorSources` for the overland flow paths binding at many cells; a
   floor lifted well above the ground over broad areas rather than at a few controls; a ceiling
   that also drops in the same places. The remedies are drainage ones — an added or rerouted
   overland flow path, a lower outfall, a relaxed minimum surface drainage grade — not walls.
2. CUT AND FILL LIMITS. Where the ceiling sits BELOW the existing ground the design must cut
   there, and how far it may cut is a setting. Where the floor sits above the ground it must
   fill. Both at once, at the same cell, is the sharpest statement of a non-viable site: sample
   the ground along the spine and say how many samples are in each state — a site whose ceiling
   is below ground over most of the failing area is being held by a cut limit, whatever else is
   also true.
3. ROAD VERTICAL DESIGN. Fitting a road profile through crest and sag K values and a maximum
   longitudinal grade moves both bounds where the corridor runs, and by a lot at a few places
   rather than a little everywhere. Look for the conflict concentrated on road cells and for
   `explanation.grades.road_pavement_estimates` at the crossings.
4. FLAT PADS AND BUILDINGS. A slab is a cap of ~0 grade, so the floor cannot drop across it and
   the pad's level is carried to its neighbours. Cheap to see: cap runs of 0.00001 in
   `grades.raw_raster_caps`, and `surface_evidence` for the building bands showing length with
   almost no movement in either bound.
5. GRADE BREAK HEIGHTS. A wall absorbs fall vertically and is capped; the smoothing the run does
   around walls moves both bounds near them. `crossings` of kind "Grade break" and
   `grades.nominal_wall_height_accounting` say what the crossed walls are allowed.
6. SERVICE CONNECTIONS. The smallest of these on most sites — a handful of cells — but check it,
   because when it does bind the remedy is a setting rather than any change to the design.

Then say what it means, as arithmetic, before saying what to do about it. The deficit is
`maxConflict` at `worst`. Three things can supply it when the fall really is being spent on the
way — checked in this order because the first changes a number on something already drawn and
the last changes the design standard — and which one fits now follows from the evidence rather
than from a guess:

1. RAISE THE HEIGHT OF GRADE BREAKS THE SPINE ALREADY CROSSES (`crossings` of kind "Grade break").
   A step absorbs fall vertically; if its `LAI_MAXHEIGHT` cap is what stops the floor dropping, a
   taller cap is the cheapest change on the site. See below — the cap is not always the one you
   think.
2. ADD A GRADE BREAK where a flat or low-cap run meets a steeper one — the pad edge, the building
   line — so a pad's level stops being carried into its neighbour. `samples.x/y` at the index
   where the cap run changes is the coordinate to circle. Cross-check `ew_retaining_whatif`: a
   candidate already sitting there is the easiest recommendation you can make.
3. RAISE THE MAXIMUM GRADE on the surface type that owns most of the length and moved least. Say
   which band, and by how much its `nominal_cap_times_distance` would grow.

And none of the three is the answer at all when the cause is drainage or a cut limit — 1 and 2
above. A wall added to a site whose ceiling is below ground over half its area buys nothing,
because the problem is not that fall cannot be found along the path; it is that no level works at
that cell. Say so plainly when that is what the numbers show, and put the drainage or the limit
first in the report.

And when the floor is above ground at BOTH ends with no control recorded at either, none of the
three acts on the cause: the floor is arriving from elsewhere — a spine that joins this one, or
the inverted area `range.invertedExtent` marks. A spine joining at an END is named in that end's
`shared_with_spine_orders`; one that branches off MID-RUN shows up in
`explanation.site_context.profiles_ranked` with `connected_ends: ["start"]`, and its own `start`
coordinate says where it meets this one. Where the two floors agree — this spine's floor runs
flat at the level the other spine's floor arrives with — that is the junction the bound came
through. Read that spine before proposing anything on this one.

READ `explanation.limitations` AND CARRY THEM INTO WHAT YOU SAY. Cap × distance is nominal
arithmetic, not a feasible allowance; a bound's cause is not proven by what lies beside it; and a
proposed remedy is tested by a re-run, not by this reading. "The evidence points at", not "the
cause is".

### 3b. No diagnostics — build the fall budget by hand

Only when `diagnostics.present` is false. This is the long way the profiles replaced, and it is
coarser: it works one crossing run at a time, takes the maximum grade from a raster rather than
from the run's propagated bounds, and cannot see a control that originates off the spine. Say
that in the report.

The spine is a NETWORK of segments, not one path end to end. The budget only means anything on a
run that crosses the site, so first find which segments have BOTH endpoints on `ew_extent`: pull
the extent geometry (step 0 route above) and measure each segment's first and last vertex against
its vertices. Most segments touch at one end only — they branch off another segment — and the
worst one by meanSeverity is not guaranteed to be a crossing. Say which run you picked and why.

For that run:

- REQUIRED FALL: `civil3d_sample_surface` ALONG the run, not just at its two ends. The end-to-end
  difference is the fall the design has to absorb, because those are tie-in levels and cannot
  move — but the intermediate samples are what tell you a ridge or hollow in between, and the
  run's `summary.steepest` gives the local grade the ground itself demands.
- ACHIEVABLE FALL: walk what the spine crosses and sum `length x max grade` for each part. A road
  crossed PERPENDICULAR contributes ZERO, because no fall is allowed across a road at right
  angles to its direction. Those zero-contribution crossings are usually where the budget is
  lost.
- DEFICIT = required - achievable. If it is positive the site cannot grade, and the deficit is
  exactly how much fall has to come from somewhere else.

### Where the max grade comes from, and how coarse the answer is

Read `rasters` in the review results FIRST, because the best available source depends on what the
package carried. `LotGrades.tif` gives the maximum grade CELL BY CELL, which is exactly what this
sum needs, and `RdLongGrade.tif` is its complement — the carriageway and nothing else — so it is
also the cleanest way to split the run: walk the spine's vertices, test each segment's midpoint,
and a point with data is on the road while a point with nodata is not. Use both whenever they are
there, and confirm the raster has valid cells rather than trusting the file name.

THEY ARE USUALLY NOT THERE. The results export shipped these two TIFs for one period and no
longer does, so on a current package the parcel attributes are the only source and the figure is
coarse — say so in the verdict rather than reporting a number as if it were measured.

It is coarse because a parcel does not have one max grade: `LAI_MAXGRADE`, `FRONT_MAX_GRADE`,
`SIDE_MAX_GRADE`, `REAR_MAX_GRADE` and `DRIVE_MAX_GRADE` apply to different PARTS of the same
parcel and routinely differ, and nothing in the attributes says which one governs where the spine
actually crosses. The spread is not small. On one site the worst run needs 70.2 ft of fall over
848 ft of lot, and the parcels carry front 5%, headline 8%, side 10% — so the same run reads as
MISSING BY 27.8 ft, missing by 2.4 ft, or PASSING with 14.6 ft to spare, purely by which of one
parcel's own grades you apply. So report the range the attributes admit, not one figure from it,
and do not turn a borderline deficit into a verdict: where it lands inside that spread, say the
arithmetic cannot settle it and name what would — a what-if run, or the grade actually applied on
the ground the spine crosses. All the attributes are FRACTIONS — 0.08 means 8%.

Attribute reads (`civil3d_get_allsite_feature`) cap at 100 handles per call, so batch them.

The deficit is then supplied the same three ways as in step 3 — a taller cap on a grade break the
run already crosses, a new grade break, or a higher maximum grade — checked in that order,
cheapest first.

### The height of a grade break is `LAI_MAXHEIGHT`, and that is the only field to change

On `ew_retainingwalls` and `ew_retaining_whatif`, `LAI_MAXHEIGHT` caps how much fall the grade
break can absorb. It applies whether the break is realised as a retaining wall or as a batter
slope, so it is the one number to quote and the one to propose changing. Leave the other fields
alone: `IS_WALL_OK`, `MAX_BATTER_WIDTH` and `BATTER_GRADE` shape HOW the step gets built, not how
much fall it buys, and recommending changes to them is a construction decision you have not been
asked to make.

Read them with `civil3d_find_objects(gdbKey, includeAttributes = true)`. The attribute reader
MANGLES the leading capitals — `LAI_MAXHEIGHT` comes back as `laI_MAXHEIGHT` — so match
case-insensitively or you will conclude the field is absent. `civil3d_get_schema_fields` gives
the canonical names, and works even where nothing is drawn.

## 4. Propose, with marks

Re-plot with `marks`:

- CIRCLE where a grade break should go — along the thickest spine, concentrated where the budget
  is tightest. With the constraint profile that is a coordinate, not a judgement: `worst.x/y`,
  and `samples.x/y` at the index where a flat or low cap run meets a steeper one. Without it,
  the perpendicular road crossings first, since they contribute nothing. Label each with what it
  buys, e.g. "grade break ~3 m". Cross-check `ew_retaining_whatif`: a candidate
  already sitting there is the easiest recommendation you can make, and plotting the candidates
  as their own overlay shows the user what is already on offer. Circle any EXISTING grade break
  on the failing run too, labelled with the height change you are asking for and the cap that
  currently governs it — raising a number beats drawing a wall.
- ARROW where an overland flow path should run — but only where one is actually needed, and drawn
  BETWEEN THE TWO THINGS IT WOULD HAVE TO CONNECT. An arrow placed anywhere else is a picture of a
  path that would be inert, and step 6 then either contradicts the plan or implements a dud.

  Work off the PROCESSED `lai_rd_centreline`, not the alignments and not the drawing. It is the road
  network whatever the project type — a corridor project's `lai_rd_region` and a simple-road
  project's `lai_rd_centre_simple` are both processed into it — so one rule covers every site.

  CENTRELINES ARE PRODUCED, NOT READ, so check `includesProcessed` before you measure. Without
  processing this class is empty on every project of either kind, and a 1-feature answer is a stray
  drawn polyline rather than a site with one road. `lai_rd_region` is worth a look only for what
  merging drops — `SOURCE_ID`, station ranges, carriageway widths, crossfall — and its vertices
  are DOUBLED, so de-duplicate before measuring a length. It carries no design settings: the
  category, grades and placement are on the road's `lai_rd_centre_simple`.

  `civil3d_extract_design_data(includeProcessing = true)` is what makes them QUERYABLE, and it is
  the only thing that does. A Prepare runs the same processing and puts the result in the package it
  uploads — which is what its own validation then judges — but that never lands anywhere
  `civil3d_get_extracted_features` can read, and a Prepare's fresh extraction DISCARDS any processed
  data already cached. So run the extract AFTER the Prepare, never before, and do not answer a
  1-feature read by running another Prepare: that is the wasted-Prepare loop this recipe exists to
  stop. A DRAWING EDIT DOES NOT DROP IT — the overlay is still served and the reply says
  `processedIsStale: true`, so it describes the drawing as it was when processing ran rather than as
  it is now. Test that flag, not just `includesProcessed`: a stale overlay reads exactly like a
  current one otherwise. A Civil 3D restart does clear it, and so does any re-extraction.

  SAMPLE THE LEVELS, do not read them off the geometry. `lai_rd_region` arrives with a Z per vertex
  and `lai_rd_centreline` with none, and neither is a level to design from — the region Z is an
  extraction by-product, and its doubled vertices disagree with themselves by about 25 mm at the same
  point. Use the centreline geometry to know WHERE the road runs and `civil3d_sample_surface` against
  the appropriate surface to know how HIGH it is, and say which surface you sampled.

  Sample along each stretch and keep the minima that sit AWAY from both ends of it, since an end low
  point is just the downhill end. Then rank what is left by
  DISTANCE TO THE `ew_extent` EDGE, largest first, and NOT by elevation. The lowest point on a road
  network is normally the site's natural outfall, sitting on the boundary where water already
  leaves; it needs no OLFP and its arrow is too short to see. What needs one is an ENCLOSED sag — a
  cul-de-sac head with a long way to the edge. If even the most enclosed sag is close to the
  boundary, the honest finding is that overland flow is not this site's problem, and you should say
  so rather than draw an arrow to fill the space.

  Pick the DISCHARGE END by level, not by distance. Take the handful of `ew_extent` points nearest
  the sag, `civil3d_sample_surface` at them, and run the path to the LOWEST of those. The closest
  vertex is frequently the wrong one — the extent runs over ground of every height, so the nearest
  point can sit above the sag, and an overland flow path that has to climb is not one. Quote both
  levels so the fall along the path is visible.

  So each arrow runs `at` the sag ON a centreline and `to` the discharge point,
  labelled with the fall it buys — e.g. "OLFP 84 m, 1.9 m fall". Drawn that way the arrow IS the
  specification step 6 implements, down to the two endpoints, and the user is accepting a path that
  will activate rather than an indication of a general direction.

  Show those centrelines on the plot whenever you draw one of these arrows. An arrow to a centreline
  the reader cannot see is not reviewable — and it is what makes a knuckle ring visibly different
  from the road it wraps.

  Pass them as an OVERLAY, not as a gdbKey. `gdbKeys` plots what is DRAWN, and none of this road
  geometry is: the drawn `lai_rd_region` objects are the ASSEMBLIES those regions hang off —
  cross-section templates parked to one side, with no plan linework — so the plot finds all of them
  and renders none. One measured site reported `featuresSkipped: 10` with the layer simply absent
  from the legend: a picture that looked fine and was missing its subject. The line geometry is built
  during extraction and the centrelines during processing, so the cache is the only place either
  exists. `civil3d_get_extracted_features` returns geometry in the same Esri JSON shape `overlays`
  accepts, so feed it straight through:
  `overlays: [{label: "road centrelines", features: [{geometry}, ...]}]`.

Overlay polygons FILL by default, same as feature classes, so an extent rectangle drawn as an
overlay will wash out everything under it. Pass `fill: false` on that overlay (`outlineOnly`
applies to gdbKeys, not overlays). Marks are dashed and drawn on top so they read as proposed
rather than built. Open or return the image — it is the deliverable.

## 5. Check yourself against the documentation

`civil3d_ask_allsite_support` with what you found. The article "Diagnosing non-viable Level AI
runs" lists the causes: over-constrained model, large grade changes across existing ground,
missing overland flow path, existing gravity services, grade breaks needed at extent edges, and
buildings too close to roads. If your numbers point at a cause it does not list, say so plainly
rather than forcing the fit. If the support service errors, note that you could not check and
report the diagnosis anyway — the arithmetic stands on its own.

Two things it will tell you that are worth carrying into the recommendation:

- The target is **viability >= 90%**, not 100%. Say how far short the run is against that bar
  rather than treating any shortfall as equally fatal.
- **What-If scenarios** (high walls, more walls, increased lot grades) exist to test options
  before committing to any of them. That is the honest suggestion when the deficit is large or
  the grade assumption is shaky — better than naming one fix with false confidence.

For INVERTED cells specifically, the levers are different because no grade break applies: relax
the min/max elevation controls, the max cut/fill limits, or the grading relationships — and if
servicing is driving the levels, re-run with "Include Existing Services" off, or correct the
existing invert levels it is honouring.

## Reporting

Lead with the arithmetic. With the constraint profile: the gap (mean and max, and where), the two
bounds against existing ground at each end, and the surface bands where the fall is spent, with
the run's profile image beside your plot. Without it: required fall, achievable fall, deficit.
Then the ranked proposals, each with a coordinate and the handles it sits on. Anything you could
not measure, say you could not measure. A confident recommendation built on a guessed max grade is worse than an admitted gap.

## 6. Offer to apply the fixes — ASK FIRST

Having reported, end by asking whether the user wants the fixes applied, and list which of these
you can actually do on THIS drawing. Do not touch anything until they answer, and apply only what
they agree to. These are write tools and they change the design.

- PROMOTE CANDIDATE GRADE BREAKS TO REAL ONES. Follow the `add_grade_breaks` recipe: buffer the
  spine and promote every candidate it touches, rather than picking a few. Sizing the count from
  the fall deficit is wrong and produces a handful where hundreds are wanted.
- RAISE THE HEIGHT ON GRADE BREAKS. `civil3d_set_property_data(handles, {"LAI_MAXHEIGHT": n})`,
  and that field alone. Pass every handle in ONE call: the batch shares a transaction and is
  all-or-nothing. Quote the before and after.
- ADD AN OVERLAND FLOW PATH. Follow the `add_overland_flow_paths` recipe: where one is needed,
  which two things it has to connect to activate at all, and how to choose the discharge end.
  Drawing one that touches nothing reports success and changes nothing.

  GEOMETRY DECIDES WHETHER IT DOES ANYTHING. An overland flow path takes effect only if it
  connects two things the model recognises — the `add_overland_flow_paths` recipe is the authority
  on which, and it carries the support-documentation check to run first. In outline: a road
  centreline plus any of the `ew_extent`, a second centreline, another OLFP or ditch; or an
  impervious polygon plus the extent, another OLFP/ditch or a second impervious polygon. Chaining
  through another OLFP is often how a deep sag is drained in stages. TYPE `DITCH` is a different
  feature with different rules and must cross the boundary.

  A line that starts near a sag and stops short of everything is drawn, converted, counted and
  reported as created — and inert. Nothing errors, `sw_olfp` goes up, and the next run behaves
  exactly as before, so this failure is invisible unless you check the geometry, and you will
  have told the user you fixed something you did not.

  So end ON the thing, not near it: start on a processed `lai_rd_centreline` — NOT an alignment, for
  the reason given in the feature-class list — and extend slightly PAST it rather than stopping at
  a sampled point that merely lies close. Land the far end ON the extent, on another centreline, or
  on an existing OLFP. Running out past the boundary is correct, not a defect: a path discharging
  off site necessarily ends outside the extent, so do not tidy that end back inside. Choosing the
  discharge by level is still right — it is what buys the fall — but a point picked only for being
  low is correct hydraulically and inert geometrically. Pick the lowest point that is also ON one of
  those things.

  If you arrowed it in step 4, that arrow's two endpoints ARE this geometry. Drawing something else
  here means the user accepted one path and got another.

  An OLFP added to resolve VIABILITY is not a ditch, so leave `TYPE` as `None` — its default,
  which means the tool gets this right on its own and there is nothing to set. Do not set it to
  `DITCH`: that is a different thing being asked for, a cut channel rather than a surface route
  for water. The `DITCH_BASE_WIDTH` / `DITCH_DEPTH` / `SIDE_GRADE` values the feature class
  fills in are inert while `TYPE` is `None`, so leave them alone rather than tidying them.

After any change, the design has to be re-run to know whether it worked: none of these recompute
viability, so do not report a site as fixed. Say what was changed and that a fresh Level AI run
is what settles it.
