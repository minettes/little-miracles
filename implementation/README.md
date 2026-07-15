# Breast Pump Hire — Phase 1 build artifacts

Deployable artifacts for the three things specified in
[Breast-Pump-Hire-Implementation-Guide-v1.6.md](../docs/Breast-Pump-Hire-Implementation-Guide-v1.6.md):

| # | What | How it's built | Folder |
|---|------|----------------|--------|
| 1 | **Breast Pump Hire Register** (Microsoft Lists) | Automated — PnP PowerShell script | [01-sharepoint-list](01-sharepoint-list/) |
| 2 | **Hire Agreement** + **Bond Refund/Donation** (Microsoft Forms) | Guided — build sheets (Forms has no import format) | [02-forms](02-forms/) |
| 3 | **5 Power Automate flows** | Guided — build sheets with exact triggers, actions & expressions | [03-power-automate](03-power-automate/) |

## Why some parts are scripts and some are build sheets

- **SharePoint Lists** have a supported provisioning API, so the register is created for you by a script — repeatable and version-controlled.
- **Microsoft Forms** has **no supported import/provisioning format**. The two forms must be built in the browser, but the build sheets give the exact fields, types, choices and settings so it takes a few minutes each.
- **Power Automate** flows *can* be exported/imported as solution packages, but hand-authored packages are fragile and tenant-specific. The build sheets specify every trigger, action, filter and expression precisely so they can be built reliably in the flow designer.

## Build order (matches the guide)

1. **List first** (`01-sharepoint-list`) — the flows and forms reference its columns.
2. **Forms** (`02-forms`) — Flow 1 and Flow 5 trigger off these.
3. **Flows** (`03-power-automate`) — build and test one at a time.

## What tooling you need

| Task | Tool | Notes |
|------|------|-------|
| Deploy the List | **PnP.PowerShell** module + PowerShell 7 | The script checks for the module and offers to install it. See [01-sharepoint-list/README.md](01-sharepoint-list/README.md). |
| Build the Forms | A browser | Sign in at [forms.office.com](https://forms.office.com) as a Business Premium user. |
| Build the Flows | A browser | Sign in at [make.powerautomate.com](https://make.powerautomate.com). |

You do **not** need Power Platform CLI or any paid licence for Phase 1 (email reminders).
Everything runs on standard connectors included in Business Premium.

## Prerequisites (from Section 3 of the guide)

- A **shared** SharePoint / Microsoft 365 Group site to hold the register (not a personal "My Lists").
- Business Premium users who can create Forms, Lists and Power Automate flows.
- External Forms sharing left enabled in the M365 admin centre (so parents without an account can complete the Hire Agreement — "Anyone can respond").
