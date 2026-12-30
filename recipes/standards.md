# Standards to settings • Dev pilot

> **Dev pilot only.** Allsite MCP is not yet in production.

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

For a document, follow [Configure project settings from standards](configure-project-settings.md). For a batch preview or reversal, use the same signed-in **Standards review** page.

1. **Preview.** Ask before calling `civil3d_propose_settings_change`. Confirm the project, values and units. Keep the proposal ID.
2. **Get the link.** With permission, call `civil3d_apply_settings_change` with that ID. It returns a review link. The project stays unchanged.
3. **Review.** The engineer opens the link in Allsite, checks the exact changes and chooses whether to apply or decline. Never split the batch into direct edits to bypass review.
4. **Verify.** Check `allsite_setting_change_status` and read the settings back. If the link expired or the outcome is uncertain, stop and check project history before retrying.
