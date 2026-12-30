# Set project settings from standards in Copilot

> **Dev pilot only.** Allsite MCP is not yet in production.

The **Allsite.ai Dev** agent in Microsoft 365 Copilot can read an engineering standard and propose Level AI and Service AI settings for your project. Every value comes with the quote and page it came from. You review the draft in Allsite and decide whether to apply it. No open drawing is needed.

## How it works

1. **Find the project.** Give its name or address. Check the project, units and location Copilot reads back.
2. **Supply the standard.** Attach an authorised PDF or ask Copilot to find the published edition. If it cannot read the file, share an approved copy and identify the PDF page.
3. **Save a draft.** Ask for the exact quote, page, units and calculation for each value. Saving the draft gives you a review link and leaves project settings unchanged.
4. **Check the sources.** Sign in to Allsite and open the latest link. If Allsite is checking a public PDF, refresh when it finishes. Check the cited page against the original. A matching quote alone cannot establish whether a rule applies.
5. **Review each setting.** Where **Approve as engineer** appears, choose it only after verifying the value. Use **Withdraw approval** to undo that decision before applying. For other editable rows, **Add to changes** lets you enter your own value and reason.
6. **Decide.** Check the **Eligible to apply** list, then choose **Apply proposal** to save those changes or **Decline proposal** to leave the project alone. Items still marked **Review only** are left out.

### Scanned pages and table images

Values read from images are held for manual checking. Check the row, column, decimal point and units on the original page. If Allsite cannot verify the text, supply a searchable original and the correct PDF page number. Ask for a revised draft if the citation is wrong. Keep your own copy. Automatically fetched PDFs are available for up to five days.

See [Configure project settings from standards](../recipes/configure-project-settings.md) for the full recipe.

## Example prompts

- “Find my project Example Subdivision. Read the attached design manual and propose Level AI settings for driveways, yard slopes and protective slopes. Show the quote and page for each value, leave retaining walls out, and save a draft for me to review.”
- “Read the attached sewer standard. Propose Service AI settings for pipe cover, maximum grade and minimum diameter, and list the rules I need to check by hand.”

## Limits

- **Nothing is applied from a chat about standards.** Changes from a standard are applied only when you choose **Apply proposal** on the review page.
- **“Can propose a value” is not a guarantee.** Copilot needs a clear rule with a quote and page. A recommendation, an unofficial copy or a rule that only partly fits is marked **Review only**.
- **Manual review.** If a setting has no editing option on the review page, check the rule yourself and enter the value in project settings.
- **Walls need care.** Copilot can propose the maximum wall height and whether walls are allowed. Wall design parameters stay with you. A height that triggers a permit or certification is not treated as a maximum height. If you ask Copilot to leave walls out, they are listed as excluded and are not applied.
- **Some rules belong on each road.** Crossfall, road widths and curb return radii are listed for reference because they are not project settings.
- **One review can apply up to 20 settings.** Split larger sets into separate drafts. Unused drafts are deleted after 30 days.

Setting names and availability vary by region and project. Check the live setting and the review page before relying on a value.

## Level AI and shared project settings

Check the applicable road class and lot type before reviewing grades.

### Earthworks / Geotech

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Topsoil | Proposed topsoil depth | Can propose a value | 

### Lots

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Protective Slopes | Protective slope min grade (%) | Can propose a value | 
Protective Slopes | Protective slope distance | Can propose a value | 
Protective Slopes | Flow line min grade (%) | Can propose a value | 
Protective Slopes | Flow line slope comfort (%) | Can propose a value | 
Protective Slopes | Flow line max grade (%) | Can propose a value | 
Protective Slopes | Protective slope max grade (%) | Can propose a value | 
Residential Grades | Driveway max grade (%) | Can propose a value | 
Residential Grades | Driveway min grade (%) | Can propose a value | 
Residential Grades | Driveway max grade initial (%) | Can propose a value | 
Residential Grades | Driveway transition max grade change (%) | Can propose a value | 
Residential Grades | Front yard max slope (%) | Can propose a value | 
Residential Grades | Side yard max slope (%) | Can propose a value | 
Residential Grades | Rear yard max slope (%) | Can propose a value | 
Residential Grades | Default residential lot grades | Flagged for manual review | Check the residential lot type and enter the default grades in project settings.
Setback Distances | Default front yard setback distance | Can propose a value | 
Setback Distances | Default side yard setback distance | Can propose a value | 
Setback Distances | Default rear yard setback distance | Can propose a value | 
Buildings | Building to pedestrian entrance stepdown (for tie-in) | Can propose a value | 
Buildings | Building to garage stepdown (for tie-in) | Can propose a value | 
Buildings | Building to grass stepdown (for tie-in) | Can propose a value | 
Buildings | Building to pavement stepdown (for tie-in) | Can propose a value | 
Buildings | Topsoil below FFL | Can propose a value | 

### Roads

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Roading Standards | Default road/rail grades (minimum and maximum grade, sag and crest K, and the grade change that needs a vertical curve) | Can propose supported cells | Confirm the road class and check each proposed cell separately.
Road Profile Settings | Maximum ponding depth | Can propose a value | 
Road Profile Settings | Minimum highpoint fall depth | Flagged for manual review | Confirm the road class and whether alternating road high points are enabled.
Network Settings | Maximum catchpit spacing | Flagged for manual review | Confirm the road class, drainage structure and design storm.
Network Settings | Road impervious runoff coefficient | Flagged for manual review | Confirm the storm event and the pervious or impervious surface class.
Network Settings | Road pervious runoff coefficient | Flagged for manual review | Confirm the storm event and the pervious or impervious surface class.

### Retaining Walls / Grade Breaks

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Defaults | Maximum height | Can propose a value | 
Defaults | Retaining walls allowed | Can propose a value | 
Defaults | Maximum batter/slope grade (%) | Can propose a value | 
Defaults | Maximum batter/slope width | Can propose a value | 
Defaults | Retaining wall design parameters | Flagged for manual review | Confirm wall construction and height band before selecting a design row.

### Ponds

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Side Slopes | Target grade on | Can propose a value | 
Side Slopes | Max grade 1 (%) | Can propose a value | 
Side Slopes | Grade 1 depth | Can propose a value | 
Side Slopes | Max grade 2 (%) | Can propose a value | 
Side Slopes | Grade 2 depth | Can propose a value | 
Side Slopes | Max grade 3 (%) | Can propose a value | 
Side Slopes | Grade 3 depth | Can propose a value | 
Side Slopes | Slope bottom (%) | Can propose a value | 
Side Slopes | Slope bottom | Can propose a value | 
Volume & Depth | Storage depth | Flagged for manual review | Confirm the basin type, depth datum and enabled storage option before choosing a default.
Volume & Depth | Storage depth (default) | Flagged for manual review | Confirm the basin type, depth datum and enabled storage option before choosing a default.
Volume & Depth | Permanent pool depth | Flagged for manual review | Confirm the basin type, depth datum and enabled storage option before choosing a default.
Volume & Depth | Permanent pool depth (default) | Flagged for manual review | Confirm the basin type, depth datum and enabled storage option before choosing a default.

### Hydrology Data

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Rainfall | Rainfall IDF | Flagged for manual review | Select the rainfall station, event interval and duration row.

## Service AI settings

Check the network, pipe type and design event before reviewing a proposed value.

### Stormwater

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Cover | Road minimum cover | Can propose a value | 
Cover | Road maximum cover | Can propose a value | 
Cover | Other area minimum cover | Can propose a value | 
Cover | Other area maximum cover | Can propose a value | 
Cover | Maximum network cover | Can propose a value | 
Cover | Building minimum freeboard | Can propose a value | 
Pipes | Maximum grade (%) | Can propose a value | 
Pipes | Min pipe length | Can propose a value | 
Pipes | Max pipe length | Can propose a value | 
Pipes | Minimum pipe diameter (private) | Can propose a value | 
Pipes | Minimum pipe diameter (public) | Can propose a value | 
Pipes | Pipe minimum grades | Flagged for manual review | Match the pipe size and material to an existing grade row.
Pipes | Default pipe roughness | Flagged for manual review | Confirm pipe material, condition and hydraulic method.
Pipes | Pipe material roughness table | Flagged for manual review | Confirm pipe material, condition and hydraulic method.
Structures | Minimum manhole wall distance | Can propose a value | 
Structures | Maximum manhole deflection (degrees) | Can propose a value | 
Structures | Manhole benching type | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Network Placement | Network placement parameters | Can propose supported cells | Confirm the road reserve, crossing geometry and permitted connection type.
Network Placement | Default Normal Lot Storm pipe connection | Flagged for manual review | Confirm the road reserve, crossing geometry and permitted connection type.
Network Placement | Align inlets with lot side boundaries | Flagged for manual review | Confirm the road reserve, crossing geometry and permitted connection type.
Network Placement | Allow inlet leads to saddle onto the main | Flagged for manual review | Confirm the road reserve, crossing geometry and permitted connection type.
Network Clearances | Network clearance parameters | Can propose supported cells | Confirm the road reserve, crossing geometry and permitted connection type.
Capacity Assessment | Design storm sizing | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Capacity Assessment | Impervious Manning's n | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Capacity Assessment | Pervious Manning's n | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Capacity Assessment | Pervious curve number | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Capacity Assessment | Saddle head loss K | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Capacity Assessment | Load method | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Capacity Assessment | Flow method | Flagged for manual review | Confirm the design event, surface and adopted calculation or loss method.
Overland Flow Paths | Maximum ponding depth | Flagged for manual review | Confirm saw-tooth inlets are enabled and the road class and design storm match.
Overland Flow Paths | Minimum highpoint fall depth | Flagged for manual review | Confirm saw-tooth inlets are enabled and the road class and design storm match.
Overland Flow Paths | Maximum highpoint to highpoint length | Flagged for manual review | Confirm saw-tooth inlets are enabled and the road class and design storm match.
Overland Flow Paths | Saw-tooth maximum inlet spacing | Flagged for manual review | Confirm saw-tooth inlets are enabled and the road class and design storm match.
Overland Flow Paths | Saw-tooth flow path minimum drainage grade (%) | Flagged for manual review | Confirm saw-tooth inlets are enabled and the road class and design storm match.

### Water supply

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Cover | Road minimum cover | Can propose a value | 
Cover | Other area minimum cover | Can propose a value | 
Cover | Maximum network cover | Can propose a value | 
Cover | Building minimum freeboard | Can propose a value | 
Pipes | Default water supply barrel bend limits | Flagged for manual review | Confirm the permitted service arrangement, single-feed condition and layout.
Network Placement | Network placement parameters | Can propose supported cells | Confirm the permitted service arrangement, single-feed condition and layout.
Network Placement | Maximum lots on a single feed | Flagged for manual review | Confirm the permitted service arrangement, single-feed condition and layout.
Network Placement | Default Normal Lot Water Supply pipe connection | Flagged for manual review | Confirm the permitted service arrangement, single-feed condition and layout.
Network Placement | Pair water laterals on shared side lot lines | Flagged for manual review | Confirm the permitted service arrangement, single-feed condition and layout.
Network Placement | Hydrant placement parameters | Flagged for manual review | Confirm the offset and lot access route. Hydrant spacing is different.
Network Placement | Hydrant design distance | Flagged for manual review | Confirm the offset and lot access route. Hydrant spacing is different.
Hydrant design | Hydrant fire flow | Flagged for manual review | Confirm occupancy, simultaneous hydrants, residual head location and coincident demand.
Hydrant design | Residual pressure under fire flow (head) | Flagged for manual review | Confirm occupancy, simultaneous hydrants, residual head location and coincident demand.
Hydrant design | Fire flow duration | Flagged for manual review | Confirm occupancy, simultaneous hydrants, residual head location and coincident demand.
Hydrant design | Coincident demand factor under fire flow | Flagged for manual review | Confirm occupancy, simultaneous hydrants, residual head location and coincident demand.

### Wastewater

Category | Setting | Copilot | Reason for manual review
---|---|---|---
Cover | Road minimum cover | Can propose a value | 
Cover | Road maximum cover | Can propose a value | 
Cover | Other area minimum cover | Can propose a value | 
Cover | Maximum network cover | Can propose a value | 
Cover | Building minimum freeboard | Can propose a value | 
Pipes | Maximum grade (%) | Can propose a value | 
Pipes | Min pipe length | Can propose a value | 
Pipes | Max pipe length | Can propose a value | 
Pipes | Minimum pipe diameter (private) | Can propose a value | 
Pipes | Minimum pipe diameter (public) | Can propose a value | 
Pipes | Default minimum grade (%) | Flagged for manual review | Use an exact pipe size row. The default grade applies only to unlisted pipes.
Pipes | Pipe grades | Flagged for manual review | Use an exact pipe size row. The default grade applies only to unlisted pipes.
Structures | Minimum manhole wall distance | Can propose a value | 
Structures | Maximum manhole deflection angle (degrees) | Can propose a value | 
Structures | Manhole benching type | Flagged for manual review | Confirm servicing arrangement, manhole detail and permission for shared laterals.
Network Placement | Network placement parameters | Can propose supported cells | Confirm servicing arrangement, manhole detail and permission for shared laterals.
Network Placement | Default Normal Lot Sanitary pipe connection | Flagged for manual review | Confirm servicing arrangement, manhole detail and permission for shared laterals.
Network Placement | Pair sanitary laterals on shared side lot lines | Flagged for manual review | Confirm servicing arrangement, manhole detail and permission for shared laterals.
Capacity Assessment | Flow sizing method | Flagged for manual review | Confirm the load method, design population and wet or dry flow basis.
Capacity Assessment | DWF peaking factor | Flagged for manual review | Confirm the load method, design population and wet or dry flow basis.
Capacity Assessment | WWF peaking factor | Flagged for manual review | Confirm the load method, design population and wet or dry flow basis.
Capacity Assessment | Load method | Flagged for manual review | Confirm the load method, design population and wet or dry flow basis.
Capacity Assessment | Flow method | Flagged for manual review | Confirm the load method, design population and wet or dry flow basis.

[All recipes](../recipes/README.md) · [Tools](tools.md) · [Operating rules](../AGENTS.md)
