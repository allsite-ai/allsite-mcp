# Standards to settings • Dev pilot

> **Dev pilot only.** Allsite MCP is not yet in production.

**[Verify Dev first](README.md#verify-dev-first)** · [Rules](../AGENTS.md) · [Tools](../docs/tools.md)

## Local Dev extension

Use the [Dev desktop plugin](../troubleshooting.md#claude-code-dev-from-powershell). The [catalogue](../docs/tools.md) is a snapshot of a different build. Check the live tool descriptions and inputs. Stop if the required tools are missing or the workflow differs.

1. **Check the drawing.** Call `civil3d_list_open_drawings` and confirm the active original path. If an open times out, check the list before retrying. Call `civil3d_get_project_settings` without snapshot or cancellation. `DOCUMENT_NOT_READY` can mean this session has yet to initialise the linked project. Stop and ask the engineer to confirm the Dev account, project key and extension channel as in [project setup](project.md). Initialisation can save changes. With explicit permission, initialise the intended writable original using `civil3d_initialise_project` and poll `civil3d_get_operation_status(operation="Initialise Project")`. If the call times out, check the operation status before retrying. Once it succeeds, read the settings again. Never relink to fix this message. Verify the project key, units and `jobEnvironment: Development` before proceeding.
2. **Get the workflow.** Call `civil3d_standards_get_recipe` first among the standards tools. Follow its confirmation gates. Ask before saving a snapshot with `civil3d_get_project_settings(saveStandardsSnapshot=true)` and retain `standardsRunFolder`. Confirm the jurisdiction, scope, road classes, exceptions and approved sources. Pause for answers, including in unattended sessions.
3. **Verify evidence.** Ask before extracting approved sources with `civil3d_standards_extract`. Use `civil3d_standards_find` and `civil3d_standards_convert`. Check quotes, pages, units and applicability. Ask before building `civil3d_standards_build_verification_page`. Show the proposed values, conflicts and exclusions. Leave unsupported settings unchanged.
4. **Save only a draft.** Check that the live `civil3d_standards_apply_settings` description explicitly promises an Allsite review draft with no setting changes. If it does not, stop. Ask for explicit consent to send the exact verified proposals and source pages. Follow the live recipe with the same run folder and confirmed exclusions. Return the review link and stop. The engineer signs in to Allsite to review, approve, apply or decline. Never use a direct setter or apply on the engineer’s behalf. Keep the run folder for any separately authorised reversal with `civil3d_standards_revert_settings`.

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
