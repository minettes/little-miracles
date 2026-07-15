# 01 — Breast Pump Hire Register (Microsoft Lists)

Automates Section 5 of the guide: creates the **Breast Pump Hire Register** list
with all 17 columns and the 4 saved views, in your shared SharePoint site.

## What the script does

- Creates the list **Breast Pump Hire Register** (if it doesn't already exist).
- Renames the built-in **Title** column to **Pump ID**.
- Adds the 16 other columns with the correct types and choices.
- Sets defaults: Status = `Available`, Bond held = `75`, Bond outcome = `Pending`; dates show date-only.
- Creates 4 views: **All active**, **Overdue**, **Awaiting cleaning**, **Available pool**.
- Is **idempotent** — safe to re-run; existing columns/views are skipped.

## Prerequisites

1. **PowerShell 7+** (the script offers to install the module for you).
2. **PnP.PowerShell** module — the script installs it on first run if missing.
3. The **shared SharePoint site already exists** and you can edit it.
4. A one-time **Entra app registration** for interactive sign-in (PnP.PowerShell 2.x requirement).

### One-time: register the sign-in app

Run this once per tenant (an admin may need to consent):

```powershell
Register-PnPEntraIDAppForInteractiveLogin `
  -ApplicationName "PnP PowerShell" `
  -Tenant yourtenant.onmicrosoft.com `
  -Interactive
```

Copy the **Client ID** it prints — you'll pass it as `-ClientId`.

## Run it

```powershell
./Deploy-PumpHireRegister.ps1 `
  -SiteUrl "https://littlemiracles.sharepoint.com/sites/BreastPumpHire" `
  -ClientId "<the client id from the step above>"
```

A browser window opens for sign-in. Use a Business Premium account with edit
rights on the site.

## After it runs

- Grant **SDT/Admin** and **Finance** staff at **both sites** edit access to the list
  (guide Section 5, step 4). Keep ownership with the team, not one person.
- Note the list name/URL — you'll point **Power Automate Flow 1** at it.

## Column reference (what gets created)

| Display name | Internal name | Type | Choices / default |
|---|---|---|---|
| Pump ID | Title | Single line | (unique asset tag / serial) |
| Status | Status | Choice | Available · On hire · Overdue · Returned - cleaning · Retired — default **Available** |
| Site | Site | Choice | Auckland · Wellington |
| First name | FirstName | Single line | |
| Last name | LastName | Single line | |
| Contact email | ContactEmail | Single line | |
| Contact phone | ContactPhone | Single line | |
| Hire type | HireType | Choice | Weekly ($40) · Monthly ($100) |
| Start date | StartDate | Date | date-only |
| Due date | DueDate | Date | date-only (set by Flow 1) |
| Bond held | BondHeld | Currency | default **75** |
| Amount paid | AmountPaid | Currency | |
| Payment reference | PaymentReference | Single line | |
| Agreement link | AgreementLink | Hyperlink | |
| Bond outcome | BondOutcome | Choice | Pending · Refunded · Donated — default **Pending** |
| Reminder sent | ReminderSent | Date | date-only (set by Flow 2) |
| Notes | Notes | Multiple lines | |

> **Note on choice punctuation:** the guide shows "Returned – cleaning" with an en-dash.
> The script uses a plain hyphen "Returned - cleaning" so it's easy to type in flow
> filters and CAML queries. Keep this consistent everywhere (List, Forms, Flows).
