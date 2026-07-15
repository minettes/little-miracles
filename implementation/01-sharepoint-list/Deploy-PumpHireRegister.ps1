<#
.SYNOPSIS
    Creates the "Breast Pump Hire Register" SharePoint list (columns + views)
    described in the Breast Pump Hire Implementation Guide v1.6, Section 5.

.DESCRIPTION
    Idempotent: safe to run more than once. Existing columns/views are skipped,
    not duplicated. Uses the PnP.PowerShell module.

.PARAMETER SiteUrl
    URL of the SHARED SharePoint/M365 Group site that will hold the register.
    Example: https://littlemiracles.sharepoint.com/sites/BreastPumpHire

.PARAMETER ListName
    List display name. Defaults to "Breast Pump Hire Register".

.PARAMETER ClientId
    Entra (Azure AD) app client ID used for interactive sign-in. PnP.PowerShell
    2.x requires this. If you don't have one, run once:
        Register-PnPEntraIDAppForInteractiveLogin -ApplicationName "PnP Rocks" -Tenant yourtenant.onmicrosoft.com -Interactive
    then use the client ID it prints. See README.md in this folder.

.EXAMPLE
    ./Deploy-PumpHireRegister.ps1 -SiteUrl "https://littlemiracles.sharepoint.com/sites/BreastPumpHire" -ClientId "00000000-0000-0000-0000-000000000000"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$SiteUrl,

    [Parameter(Mandatory = $false)]
    [string]$ListName = "Breast Pump Hire Register",

    [Parameter(Mandatory = $false)]
    [string]$ClientId
)

$ErrorActionPreference = "Stop"

# --- 0. Ensure PnP.PowerShell is available -----------------------------------
if (-not (Get-Module -ListAvailable -Name PnP.PowerShell)) {
    Write-Host "PnP.PowerShell module is not installed." -ForegroundColor Yellow
    $answer = Read-Host "Install it now for the current user? (Y/N)"
    if ($answer -match '^(y|yes)$') {
        Install-Module PnP.PowerShell -Scope CurrentUser -Force -AllowClobber
    }
    else {
        Write-Host "Cannot continue without PnP.PowerShell. Exiting." -ForegroundColor Red
        return
    }
}
Import-Module PnP.PowerShell -ErrorAction Stop

# --- 1. Connect --------------------------------------------------------------
Write-Host "Connecting to $SiteUrl ..." -ForegroundColor Cyan
if ($ClientId) {
    Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId
}
else {
    Write-Host "No -ClientId supplied; attempting interactive login with the built-in app." -ForegroundColor Yellow
    Connect-PnPOnline -Url $SiteUrl -Interactive
}

# --- 2. Create the list ------------------------------------------------------
$list = Get-PnPList -Identity $ListName -ErrorAction SilentlyContinue
if (-not $list) {
    Write-Host "Creating list '$ListName' ..." -ForegroundColor Cyan
    $list = New-PnPList -Title $ListName -Template GenericList -OnQuickLaunch
}
else {
    Write-Host "List '$ListName' already exists — reusing it." -ForegroundColor Green
}

# Rename the built-in Title column to "Pump ID"
$titleField = Get-PnPField -List $ListName -Identity "Title"
if ($titleField.Title -ne "Pump ID") {
    Set-PnPField -List $ListName -Identity "Title" -Values @{ Title = "Pump ID" }
    Write-Host "  Renamed Title -> 'Pump ID'" -ForegroundColor Green
}

# --- 3. Helper: add a field only if it doesn't already exist -----------------
function Add-FieldIfMissing {
    param(
        [string]$InternalName,
        [string]$DisplayName,
        [string]$Type,
        [string[]]$Choices,
        [switch]$Required
    )
    $existing = Get-PnPField -List $ListName -Identity $InternalName -ErrorAction SilentlyContinue
    if ($existing) {
        Write-Host "  Column '$DisplayName' already exists — skipped." -ForegroundColor DarkGray
        return
    }
    $params = @{
        List         = $ListName
        InternalName = $InternalName
        DisplayName  = $DisplayName
        Type         = $Type
        AddToDefaultView = $true
    }
    if ($Choices) { $params["Choices"] = $Choices }
    if ($Required) { $params["Required"] = $true }
    Add-PnPField @params | Out-Null
    Write-Host "  Added column '$DisplayName' ($Type)" -ForegroundColor Green
}

# --- 4. Columns (Section 5 spec) --------------------------------------------
Write-Host "Adding columns ..." -ForegroundColor Cyan

Add-FieldIfMissing -InternalName "Status"           -DisplayName "Status"            -Type Choice `
    -Choices @("Available", "On hire", "Overdue", "Returned - cleaning", "Retired")
Add-FieldIfMissing -InternalName "Site"             -DisplayName "Site"              -Type Choice `
    -Choices @("Auckland", "Wellington")
Add-FieldIfMissing -InternalName "FirstName"        -DisplayName "First name"        -Type Text
Add-FieldIfMissing -InternalName "LastName"         -DisplayName "Last name"         -Type Text
Add-FieldIfMissing -InternalName "ContactEmail"     -DisplayName "Contact email"     -Type Text
Add-FieldIfMissing -InternalName "ContactPhone"     -DisplayName "Contact phone"     -Type Text
Add-FieldIfMissing -InternalName "HireType"         -DisplayName "Hire type"         -Type Choice `
    -Choices @("Weekly (`$40)", "Monthly (`$100)")
Add-FieldIfMissing -InternalName "StartDate"        -DisplayName "Start date"        -Type DateTime
Add-FieldIfMissing -InternalName "DueDate"          -DisplayName "Due date"          -Type DateTime
Add-FieldIfMissing -InternalName "BondHeld"         -DisplayName "Bond held"         -Type Currency
Add-FieldIfMissing -InternalName "AmountPaid"       -DisplayName "Amount paid"       -Type Currency
Add-FieldIfMissing -InternalName "PaymentReference" -DisplayName "Payment reference" -Type Text
Add-FieldIfMissing -InternalName "AgreementLink"    -DisplayName "Agreement link"    -Type URL
Add-FieldIfMissing -InternalName "BondOutcome"      -DisplayName "Bond outcome"      -Type Choice `
    -Choices @("Pending", "Refunded", "Donated")
Add-FieldIfMissing -InternalName "ReminderSent"     -DisplayName "Reminder sent"     -Type DateTime
Add-FieldIfMissing -InternalName "Notes"            -DisplayName "Notes"             -Type Note

# --- 5. Defaults (show date-only, set bond/status/outcome defaults) ----------
Write-Host "Setting defaults & formats ..." -ForegroundColor Cyan
# Date-only display for the three date columns
foreach ($d in @("StartDate", "DueDate", "ReminderSent")) {
    Set-PnPField -List $ListName -Identity $d -Values @{ DisplayFormat = 0 } -ErrorAction SilentlyContinue
}
# Sensible default values
Set-PnPField -List $ListName -Identity "Status"      -Values @{ DefaultValue = "Available" } -ErrorAction SilentlyContinue
Set-PnPField -List $ListName -Identity "BondHeld"    -Values @{ DefaultValue = "75" }        -ErrorAction SilentlyContinue
Set-PnPField -List $ListName -Identity "BondOutcome" -Values @{ DefaultValue = "Pending" }   -ErrorAction SilentlyContinue

# --- 6. Saved views (Section 5, step 3) -------------------------------------
Write-Host "Creating saved views ..." -ForegroundColor Cyan
$viewFields = @("Title", "Status", "Site", "FirstName", "LastName", "HireType", "StartDate", "DueDate", "BondHeld", "PaymentReference")

function Add-ViewIfMissing {
    param([string]$Title, [string]$StatusValue)
    if (Get-PnPView -List $ListName -Identity $Title -ErrorAction SilentlyContinue) {
        Write-Host "  View '$Title' already exists — skipped." -ForegroundColor DarkGray
        return
    }
    $caml = "<Where><Eq><FieldRef Name='Status'/><Value Type='Choice'>$StatusValue</Value></Eq></Where><OrderBy><FieldRef Name='DueDate'/></OrderBy>"
    Add-PnPView -List $ListName -Title $Title -Fields $viewFields -Query $caml | Out-Null
    Write-Host "  Added view '$Title'" -ForegroundColor Green
}

Add-ViewIfMissing -Title "All active"        -StatusValue "On hire"
Add-ViewIfMissing -Title "Overdue"           -StatusValue "Overdue"
Add-ViewIfMissing -Title "Awaiting cleaning" -StatusValue "Returned - cleaning"
Add-ViewIfMissing -Title "Available pool"    -StatusValue "Available"

Write-Host ""
Write-Host "Done. Register '$ListName' is ready at:" -ForegroundColor Green
Write-Host "  $SiteUrl/Lists/$($ListName -replace ' ','')" -ForegroundColor Green
Write-Host "Next: grant SDT/Admin + Finance edit access at both sites (Section 5, step 4)." -ForegroundColor Cyan

Disconnect-PnPOnline
