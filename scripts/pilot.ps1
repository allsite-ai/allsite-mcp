# Report only. Use existing Teams and (optionally) Graph sessions.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][guid]$TenantId,
    [ValidateNotNullOrEmpty()][string]$UserId
)
$ErrorActionPreference = 'Stop'
if ($TenantId -eq [guid]::Empty -or [string](Get-CsTenant).TenantId -ne "$TenantId") {
    throw 'Connect Teams to the specified tenant first.'
}
if ($UserId) {
    if ([string](Get-MgContext).TenantId -ne "$TenantId") {
        throw 'Connect Graph to the same tenant for the optional licence check.'
    }
    $licenses = @(Get-MgUserLicenseDetail -UserId $UserId -All)
    Write-Host "Assigned SKUs for $UserId"
    $licenses | Select-Object SkuPartNumber | Format-Table
    $licenses.ServicePlans | Where-Object ServicePlanName -Match 'COPILOT' |
        Format-Table ServicePlanName,ProvisioningStatus
    if (-not ($licenses.SkuPartNumber -match 'COPILOT')) {
        Write-Host 'No separate Copilot SKU detected. Test project listing with the current plan.'
    }
}
Write-Host "Report only for tenant $TenantId. Keep this output private."
Get-CsTeamsAppSetupPolicy | Format-Table Identity,AllowSideLoading
Get-CsGroupPolicyAssignment -PolicyType TeamsAppSetupPolicy | Format-Table GroupId,PolicyName,Rank
Write-Host '1. Prefer managed deployment of the verified pilot ZIP to approved users.'
Write-Host '2. For self-upload only, review existing policies, pins, group membership and rank with IT.'
Write-Host '3. Upload permission covers other custom apps too. Check for a partially completed setup first.'
Write-Host '4. If approved, IT can configure a pilot setup policy and assign it in Teams admin centre.'
Write-Host '5. Verify effective user policy after propagation, then check consent, billing and a project read.'
