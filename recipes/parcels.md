# Parcels from linework

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md) · [allsite-parcels-from-linework](../skills/claude/allsite-parcels-from-linework/SKILL.md)

1. Ask for lot, right-of-way and site boundary layers. Inspect lines, arcs and polylines with `civil3d_get_layer_objects`. Exclude setbacks, labels and centrelines. **Write.** Ask before changing the on-screen selection.
2. **Write.** Ask before cleaning loose edges with `civil3d_clean_linework` with the confirmed boundary and a project-unit tolerance. Review every fix ring and suspect on the working layer. Stop for human review before creating parcels. Slivers are difficult to undo.
3. **Write.** Ask before using `civil3d_create_parcels_from_linework` on reviewed edges or `civil3d_convert_objects_to_parcels` on already closed boundaries. Check `civil3d_get_parcels` for count, areas, slivers and unexpected gaps. Preserve parcel edges.
4. **Write.** Get approval for road, park and lot classifications before `civil3d_set_property_data`. Read back a sample of each class.
