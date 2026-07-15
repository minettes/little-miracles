# Flow 2 — Reminder before term end

Emails the parent a few days before their hire ends: "extend or return?" and stamps
**Reminder sent** so they aren't emailed twice. (Guide Section 8, Flow 2.)

- **Type:** Scheduled cloud flow
- **Name:** `Pump Hire — Term-end reminder`

## Steps

### 1. Trigger — Recurrence
- **Action:** *Schedule → Recurrence*
- **Interval:** 1 **Day**, at **08:00** (local time zone)

### 2. Get the hires due soon
- **Action:** *SharePoint → Get items*
- **Site / List:** shared site / **Breast Pump Hire Register**
- **Filter Query (OData):**
  ```
  Status eq 'On hire' and DueDate le '@{addDays(utcNow(),3,'yyyy-MM-dd')}' and DueDate ge '@{utcNow('yyyy-MM-dd')}'
  ```
  This returns hires still **On hire** whose **Due date** is within the next 3 days.
- **Optional — avoid double-sends:** add `and ReminderSent eq null` to the filter, or
  check it inside the loop.

### 3. For each hire, email the parent
- **Action:** *Control → Apply to each* → **value** from Get items
- Inside the loop:
  - **Action:** *Office 365 Outlook → Send an email (V2)*
    - **To:** `ContactEmail`
    - **Subject:** `Your Little Miracles pump hire ends soon`
    - **Body:** e.g.
      `Hi @{items('Apply_to_each')?['FirstName']}, your breast pump hire ends on @{items('Apply_to_each')?['DueDate']}. Would you like to extend or return it? Reply to this email or contact us.`
  - **Action:** *SharePoint → Update item*
    - **Id:** current item **Id**
    - **Reminder sent:** `@{utcNow()}`

## Test
Temporarily set a test row's **Due date** to tomorrow and **Status** = `On hire`, run
the flow manually, and confirm the email sends and **Reminder sent** is stamped.

## Tunable
- Change the `3` in step 2 to adjust the lead time (Section 12 cadence).
