# Flow 3 — Overdue escalation

Once a hire passes its due date, flags it **Overdue** and emails Finance the list.
Manual follow-up (call/text) and any debt-collection decision stay with a person.
(Guide Section 8, Flow 3.)

- **Type:** Scheduled cloud flow
- **Name:** `Pump Hire — Overdue escalation`

## Steps

### 1. Trigger — Recurrence
- **Action:** *Schedule → Recurrence*
- **Interval:** 1 **Day**, at **08:00** (run after / alongside Flow 2)

### 2. Get the overdue hires
- **Action:** *SharePoint → Get items*
- **Site / List:** shared site / **Breast Pump Hire Register**
- **Filter Query (OData):**
  ```
  Status eq 'On hire' and DueDate lt '@{utcNow('yyyy-MM-dd')}'
  ```
  Still **On hire** but **Due date** is in the past.

### 3. Mark each one Overdue
- **Action:** *Control → Apply to each* → **value** from Get items
- Inside the loop:
  - **Action:** *SharePoint → Update item*
    - **Id:** current item **Id**
    - **Status:** `Overdue`

### 4. Email Finance the overdue list
Build a summary and send **one** email (outside the loop where possible):

- Simple approach: inside the loop, *Append to string variable* `OverdueList` with a
  line per pump, e.g.
  `@{items('Apply_to_each')?['Title']} — @{items('Apply_to_each')?['FirstName']} @{items('Apply_to_each')?['LastName']} — due @{items('Apply_to_each')?['DueDate']}<br>`
  (declare the variable *before* the loop with *Initialize variable*).
- After the loop:
  - **Action:** *Condition* — only send if `length(outputs('Get_items')?['body/value'])` is greater than `0`
  - **Action:** *Office 365 Outlook → Send an email (V2)*
    - **To:** Finance (e.g. Crystal)
    - **Subject:** `Overdue breast pump hires`
    - **Body:** the `OverdueList` variable

## Test
Set a test row **Due date** to yesterday, **Status** = `On hire`, run manually, and
confirm the row flips to **Overdue** and Finance gets the summary email.
