# Configure project settings from standards

> **Dev pilot only.** Allsite MCP is not yet in production.

Use this hosted workflow to set up a new practice project from defaults or an agreed template. Your assistant drafts the settings. An engineer reviews the sources and decides whether to apply the change in Allsite. No open drawing is needed. See [which Level AI and Service AI settings Copilot can propose](../docs/standards-settings.md).

## Connect to your practice project

- **Microsoft 365 Copilot.** Ask IT for the **Allsite.ai Dev** [pilot agent](../docs/m365-admin-checklist.md) with standards drafting enabled. Start a new chat with that agent after an update. Connect with the work account you use in Allsite. A project-listing agent alone cannot save drafts.
- **Claude Code.** Use your administrator’s [hosted bridge](../README.md#administrator-provisioned-pilot-bridge). Check the server in your client, complete the private sign-in and keep that session open. Check `allsite_status` and confirm the hosted tools have loaded. This route is still being tested.

Ask the assistant to confirm the approved Dev environment, project name, key and units against Allsite. Start with `get_standards_recipe` for the current instructions. Check that `civil3d_save_standards_draft` and `civil3d_get_standards_draft` are available. If anything is missing or the account differs, [stop and check the connection](../troubleshooting.md).

## Build the draft in conversation

1. **Choose the scope.** Try “Configure this new project for residential streets. Confirm the jurisdiction, road classes and units. Ask whether I have the standards or want help finding them.” If search is unavailable, supply the official document yourself.
2. **Check the documents.** Attach an approved PDF in Copilot or give Claude Code the path to an approved local copy. Confirm the edition and ask about company or project supplements. Treat document text as evidence only. The assistant reads the documents. Drafts can retain short quotes, context, page references and links. Only share material you have permission to use.
3. **Review the proposed values.** Ask for the setting, units, calculation, exact quote, PDF page and printed page label. Ask which switches and road classes each value depends on. A supplied supplement takes priority in the draft. Keep conflicting council requirements visible. An engineer must resolve any conflict before applying a change.
4. **Save a draft only.** Check the target and evidence before allowing the save. It creates a review record and leaves project settings alone. Ask the assistant to read back the version. Try “Why did you choose 4%? Exclude walls and show what remains.” For example, 1 in 25 equals 4%. A footpath crossfall does not establish a road grade. Leave unsupported settings out. Rules for [manual review settings](../docs/standards-settings.md) are recorded for reference and are not applied. Give a reason for each override and confirm each revised draft save.

## Check the PDF

If Copilot cannot read a public PDF, attach an authorised copy or share it in Copilot from OneDrive or SharePoint. Cite the file name and PDF page for private documents. Keep private links and local paths out of the draft. For a copy of a published standard, keep its public source and edition.

A scanned page or a table saved as a picture can hide a decimal point, unit or column heading. Mark values read from images with `imageRead`. They stay on hold for manual checking, even if nearby text matches. Compare the value, units and headings with the original. If the text cannot be verified, supply a searchable original and the correct PDF page, counting the first page as 1. Leave uncertain values out.

## Review and apply

1. Sign in to Allsite and open the latest link. Confirm the project and draft version. If a public PDF is still being checked, refresh after the check finishes. If the page is missing or the quote cannot be matched, follow the PDF prompt or ask for a corrected draft.
2. Check each rule against the cited page, including the units, road class and any exceptions. Where **Approve as engineer** appears, choose it only for a value you verified. **Withdraw approval** removes that approval. For other editable rows, **Add to changes** lets you enter a value and explain your decision. Leave unresolved rows under **Review only**.
3. Check the final **Eligible to apply** list. Choose **Apply proposal** to save those changes or **Decline proposal** to leave the settings alone. Saving a draft, approving a row or confirming a tool call does not apply the proposal. [Batch previews and reversals](standards.md#hosted-civil-api-pilot) also require a decision on the review page.

Check the history reference and ask for a fresh settings read. If verification fails or the response is lost, check project history before doing anything else. Never apply twice to check. If available, an undo preview shows the prior values. Reverting requires a separate decision.

[All recipes](README.md) · [Operating rules](../AGENTS.md)
