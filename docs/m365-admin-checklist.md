# Microsoft 365 Copilot pilot • tenant administrator

> **Dev pilot only.** Allsite MCP is not yet in production.

Ask the pilot administrator for the preconfigured ZIP. Have IT verify the publisher, OAuth registration and consent. Keep IDs and credentials private. Record effective policies and assignments privately, then limit the pilot to approved users with Allsite project access.

| Check in order | What it unlocks | Missing or blocked |
|---|---|---|
| 1. Confirm the user can open the test project in Allsite under the same work account. | Correct project scope | 403 or expected project absent |
| 2. For self-upload only, check organisation custom app settings. In Teams admin centre → Teams apps → Setup policies, create a pilot policy with **Upload custom apps** on. Assign it to the pilot group. Check effective policy for the user, including direct assignments and higher-ranked groups. Skip self-upload for managed deployment. | The Teams package picker. This allows other custom uploads too. | **Upload a custom app** missing even when **Upload an app** is visible. Refresh Teams web after propagation. Desktop may lag for hours. |
| 3. Review the publisher, tenant, app registration and requested permissions against the pilot release. An authorised Entra admin grants consent under Enterprise applications → application → Permissions. The user still connects with their own account. | Delegated Civil API access | **Need admin approval** or repeated consent prompts |
| 4. Start with the tester’s existing plan, including Basic. If access just changed, allow time for it to take effect. If Microsoft displays a billing prompt, ask IT to review the tenant’s billing policy. | Test on the intended account | A connection error on its own is insufficient reason to upgrade |
| 5. Choose **one** route below. For a managed deployment, check **Agents → All agents → Registry** first. For a new listing use **Settings → Integrated apps → Upload custom apps**. Review the package permissions and limit distribution to the pilot. | Correct copy of the agent | Agent missing or wrong copy opened |
| 6. In the agent, ask “List my projects”. Choose **Sign in to Allsite Civil** if prompted. Verify the returned list against the same account in Allsite. | End-to-end verification | A chat reply without live results does not confirm the connection. |

## Check the MCP OAuth registration

Ask the registration owner to open **Teams Developer Portal → Tools → OAuth client registration** and select the registration referenced by the package. For a pilot within the registration owner's tenant, verify both settings in [Microsoft’s MCP OAuth guidance](https://learn.microsoft.com/en-us/plugins/plugin-authentication-oauth).

- **Restrict usage by organization → My organization only** limits the registration to that tenant. If your organisation is in another tenant, contact the publisher before deployment.
- **Restrict usage by Teams app → Any Teams app** is required for MCP. Copilot cannot resolve a specific Teams app ID when calling an MCP server. A registration can save successfully and still fail at runtime.

This lets other Teams apps in the permitted tenant use the registration. Review that scope with IT before changing it. Keep the agent assigned only to pilot users and enforce access to projects in Allsite. Check the configured base URL against the packaged MCP endpoint, then reopen the registration to verify the saved settings. Do not share client secrets or paste registration values into chat.

## Personal upload for an approved pilot user

1. Confirm IT permits personal upload and the registration owner has verified **My organization only** and **Any Teams app** for this pilot.
2. In [Teams on the web](https://teams.microsoft.com), sign in with the work account you use for Allsite. Go to **Apps (Store) → Manage your apps → More options (…) → Upload an app → Upload a custom app**. Choose the original ZIP. Leave the organisation catalogue and submission options alone.
3. Select **Add → Open with Copilot** directly from the success screen. Start a new chat and run check 6. Review any permission prompt before continuing. Stop for IT review if admin consent is requested.
4. For diagnostics, enter `-developer on` before the prompt. In **Agent debug info**, a `U_` prefix indicates a personal upload and `T_` indicates the organisation copy. Look for one executed `list_projects` action and actual project results. Turn diagnostics off with `-developer off`. Keep raw debug data and project names private.

## Updating an existing catalogue entry for a single pilot user

Update the existing **Allsite.ai Dev** entry. The server can change available tools, including writes, without a new ZIP. After an update, check the available actions in a fresh chat and verify a familiar project with a read. An older package can still see new tools.

1. Check the agent's publisher and version in **Details**. Check the registry even if Integrated apps search returns no results.
2. In **Users → Available to**, choose **Specific users or groups**, select the pilot user's exact work account and save. Verify the saved list before publishing the update. Changing availability on an existing shared deployment can affect its current users.
3. Choose **Update in store**, select the intact ZIP and wait for validation. Review permissions and the agent name, then choose **Publish**. Reopen **Details** to verify the new version and recheck **Available to**.
4. Choose **Install → Specific users/groups** and select the same account. Review permissions. Check that **Install the agent to** lists only that account before choosing **Finish installation**. Check **Users → Installed for** after propagation.
5. In Teams on the web, open the organisation's copy in Copilot. If a personal copy also exists, verify which one you opened. Complete the separate Allsite sign-in and run the read check in step 6.

If an installed agent cannot list projects, allow time for access changes to take effect. Reopen the agent from **Built for your org** in a new chat and verify the organisation copy. Record the time and request ID privately for support if the action is still missing. Do not widen access or approve unrelated tools.

## Optional report-only helper

[The helper](../scripts/pilot.ps1) reads Teams setup policies and group assignments from an existing MicrosoftTeams admin session. It prints manual checks and makes no changes. It does not establish effective user policy, consent, billing or group membership. Keep the report private.

```powershell
Connect-MicrosoftTeams -TenantId '<tenant-guid>'
./scripts/pilot.ps1 -TenantId '<tenant-guid>'
```

Skip Graph if IT already checked entitlement. To include one user's licence details, use Microsoft.Graph.Users with a directory reader and approved delegated `LicenseAssignment.Read.All`. That permission covers tenant-wide licence assignments.

```powershell
Connect-MgGraph -TenantId '<tenant-guid>' -Scopes 'LicenseAssignment.Read.All' -ContextScope Process
./scripts/pilot.ps1 -TenantId '<tenant-guid>' -UserId '<pilot-user-upn>'
```

For self-upload only, have IT check inherited pins, effective policy, group membership and rank. Upload permission includes other custom apps. If an earlier setup stopped after policy creation, inspect existing policies and assignments before resuming manually. At pilot end review assignments, unused policies, billing and consent with IT.

Microsoft references cover [policy creation](https://learn.microsoft.com/powershell/module/microsoftteams/new-csteamsappsetuppolicy), [group assignment](https://learn.microsoft.com/powershell/module/microsoftteams/grant-csteamsappsetuppolicy), [consent](https://learn.microsoft.com/en-us/entra/identity/enterprise-apps/grant-admin-consent) and [agent billing](https://learn.microsoft.com/en-us/copilot/manage/manage-agents-copilot-chat).
