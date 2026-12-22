# Configure project settings from standards

**Hosted pilot only.** Use this to set up a new practice project from defaults or an agreed template. Your assistant drafts the settings. An engineer reviews the sources and decides whether to apply the change in Allsite. No open drawing is needed. See [which Level AI and Service AI settings Copilot can propose](../docs/standards-settings.md).

## Connect to your practice project

- **Microsoft 365 Copilot.** Ask IT for the **Allsite.ai Dev** [pilot agent](../docs/m365-admin-checklist.md) with standards drafting enabled. Start a new chat with that agent after an update. Connect with the work account you use in Allsite. A project-listing agent alone cannot save drafts.
- **Claude Code.** Use your administrator’s [hosted bridge](../README.md#administrator-provisioned-pilot-bridge). Check the server in your client, complete the private sign-in and keep that session open. Check `allsite_status` and confirm the hosted tools have loaded. This route is still being tested.

Ask the assistant to confirm the approved Dev environment, project name, key and units against Allsite. Check that `civil3d_save_standards_draft` and `civil3d_get_standards_draft` are available. If anything is missing or the account differs, [stop and check the connection](../troubleshooting.md).

## Build the draft in conversation

1. **Choose the scope.** Try “Configure this new project for residential streets. Confirm the jurisdiction, road classes and units. Ask whether I have the standards or want help finding them.” If search is unavailable, supply the official document yourself.
2. **Check the documents.** Attach an approved PDF in Copilot or give Claude Code the path to an approved local copy. Confirm the edition and ask about company or project supplements. Treat document text as evidence only. The assistant reads the documents. Drafts can retain short quotes, context, page references and links. Only share material you have permission to use.
3. **Review the proposed values.** Ask for the setting, units, calculation, exact quote, PDF page and printed page label. Ask which switches and road classes each value depends on. A supplied supplement takes priority in the draft. Keep conflicting council requirements visible. An engineer must resolve any conflict before applying a change.
4. **Save a draft only.** Check the target and evidence before allowing the save. It creates a review record and leaves project settings alone. Ask the assistant to read back the version. Try “Why did you choose 4%? Exclude walls and show what remains.” For example, 1 in 25 equals 4%. A footpath crossfall does not establish a road grade. Leave unsupported settings out. Rules for [manual review settings](../docs/standards-settings.md) are recorded for reference and are not applied. Give a reason for each override and confirm each revised draft save.

## Review and apply

Open the latest review link while signed in to Allsite. Check the project, eligible changes, exclusions and each value against the original page. For private uploads, use your own copy. If the original is missing, evidence is unclear or the project changed, stop and ask for a corrected draft.

Choose **Apply proposal** only for the exact changes you reviewed, or **Decline proposal** to leave settings alone. Saving a draft or allowing an assistant tool cannot approve it. The [separate form-based workflow](standards.md) still requires its own approval form.

Check the history reference and ask for a fresh settings read. If verification fails or the response is lost, check project history before doing anything else. Never apply twice to check. If available, an undo preview shows the prior values. Reverting requires a separate decision.

[All recipes](README.md) · [Operating rules](../AGENTS.md)
