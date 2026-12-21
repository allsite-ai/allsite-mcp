# Standards to settings • Dev pilot

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md)

## Local Dev extension

1. Require a separate Dev build. The [desktop snapshot](../docs/tools.md) lacks these tools. Verify all seven `civil3d_standards_` tools below, including `civil3d_standards_revert_settings`. Follow `civil3d_standards_get_recipe` and confirm jurisdiction, road classes and units.
2. **Write.** Ask before saving a snapshot and extracting approved sources with `civil3d_standards_extract`. Retain the run folder. Use `civil3d_standards_find` and `civil3d_standards_convert`. Check exact quotes, pages, table headers and applicability.
3. **Write.** Ask before `civil3d_standards_build_verification_page`. Flag conflicts, judgment, unofficial evidence, partial fits and relaxed limits. Keep unsupported defaults.
4. **Write preview.** Ask before `civil3d_standards_apply_settings` with `dryRun=true` for selected rows. Show all old/new values by class. Stop on collateral changes.
5. **Write.** Require explicit approval of the exact preview before applying with its fresh ID. Compare read-back to snapshot and preview. Retain the revert plan. Reverting needs separate permission.

### Check a local grading proposal

Ask the assistant to suggest grading settings from local standards. Confirm the site, reviewing authority, road classes, exceptions and sources together. Check the location against the drawing or supply a corrected address. Keep the starting settings, extraction, preview and undo plan in the same fresh run folder.

- If a download is blocked, supply an approved local PDF and its original link. Check the full page for scanned tables missing from searchable text. Match row and column headings, units, footnotes and page numbers. Leave uncertain values pending until you have a clean adopted source.
- Require finite numbers within the setting limits. Check slope units and the exact lot row. Reject unknown rows, NaN and infinity. Check each class and untouched road cell in the preview, including any differences hidden by rounding.
- If a write fails or cannot be verified, read back before retrying. With separate approval, use the saved revert plan and verify every restored value. If there is no plan, undo makes no changes.

## Hosted Civil API pilot

Hosted settings tools are unavailable in standard production. These steps require an enabled pilot.

For a saved draft with an Allsite review link, follow [Configure project settings from standards](configure-project-settings.md). The steps below apply to the separate form-based proposal tools.

1. **Write.** Ask before creating a proposal with `civil3d_propose_settings_change`. Check the exact changes and retain the proposal reference.
2. **Write.** Only request `civil3d_apply_settings_change` with permission and a client that can display the MCP approval form. The engineer must approve in that form. Check `allsite_setting_change_status` and read back confirmed changes.
3. If no form appears, leave pending, check status and stop. A typed yes, selected row or tool permission cannot substitute. Never use a generic setter to bypass approval.
