# 03 — Power Automate flows

Five flows do the repetitive work (Guide Section 8). **All use standard connectors —
no extra cost.** Build and test them **one at a time**, in order, at
[make.powerautomate.com](https://make.powerautomate.com).

Build the [List](../01-sharepoint-list/) and [Forms](../02-forms/) first — every flow
references them.

## The flows

| # | Flow | Trigger | Sheet |
|---|------|---------|-------|
| 1 | New hire captured (Form → List) | New Hire Agreement response | [flow-1-new-hire.md](flow-1-new-hire.md) |
| 2 | Reminder before term end | Daily schedule | [flow-2-reminder.md](flow-2-reminder.md) |
| 3 | Overdue escalation | Daily schedule | [flow-3-overdue.md](flow-3-overdue.md) |
| 4 | Return logged / stop invoicing | Register Status → "Returned - cleaning" | [flow-4-return.md](flow-4-return.md) |
| 5 | Bond outcome | New Bond Refund/Donation response | [flow-5-bond-outcome.md](flow-5-bond-outcome.md) |

## Shared setup (applies to all flows)

- **Connections:** the first time you add an Outlook, SharePoint, Forms or Lists
  action, Power Automate asks you to sign in and create a connection. Use a
  **shared service/ops account** where possible so flows don't break when one
  person leaves.
- **Site & list:** in every SharePoint action, pick the **shared site** and the
  **Breast Pump Hire Register** list.
- **Column internal names** (used in filters/expressions — they differ from display names):

  | Display | Internal |
  |---------|----------|
  | Pump ID | `Title` |
  | Status | `Status` |
  | Contact email | `ContactEmail` |
  | First name | `FirstName` |
  | Hire type | `HireType` |
  | Start date | `StartDate` |
  | Due date | `DueDate` |
  | Reminder sent | `ReminderSent` |
  | Bond outcome | `BondOutcome` |

- **Status values** (type them exactly): `Available`, `On hire`, `Overdue`,
  `Returned - cleaning`, `Retired`.

## Recommended reminder cadence (Section 12 default)

- **Flow 2** looks **3 days before** the due date. Adjust the `3` if you want a
  different lead time.
- **Flows 2 & 3** run **daily at 08:00**.
