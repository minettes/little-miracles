# Flow 1 — New hire captured (Form → SharePoint list)

Consolidates each Hire Agreement submission into one row in the live register.
Forms can't write to a list on its own — this flow is the bridge. (Guide Section 8, Flow 1.)

- **Type:** Automated cloud flow
- **Name:** `Pump Hire — New hire captured`

## Steps

### 1. Trigger — Microsoft Forms
- **Action:** *Microsoft Forms → When a new response is submitted*
- **Form Id:** `Breast Pump Hire Agreement`

### 2. Get the answers
- **Action:** *Microsoft Forms → Get response details*
- **Form Id:** `Breast Pump Hire Agreement`
- **Response Id:** trigger's **Response Id** (the trigger passes only an ID; this retrieves the answers)

### 3. Branch on hire type to set the due date
- **Action:** *Control → Condition*
- **Left:** `Get response details → Hire type`   **is equal to**   `Weekly $40`
  - (matching on the word *Weekly* is what matters — see note)

**If yes (weekly):**
- **Action:** *Data Operation → Compose*, name it `DueDate`
- **Inputs (expression):**
  ```
  addDays(body('Get_response_details')?['<StartDate answer>'], 7, 'yyyy-MM-dd')
  ```

**If no (monthly):**
- **Action:** *Data Operation → Compose*, name it `DueDate`
- **Inputs (expression):**
  ```
  addDays(body('Get_response_details')?['<StartDate answer>'], 30, 'yyyy-MM-dd')
  ```

> Replace `<StartDate answer>` by picking the **Start date** dynamic content instead
> of typing the raw key. "A month is a month" → 30 days is the simple default; adjust
> if you prefer calendar-month logic.

### 4. Create the register row
- **Action:** *SharePoint → Create item*
- **Site / List:** shared site / **Breast Pump Hire Register**
- **Field mapping:**

  | Register column | Value (dynamic content) |
  |-----------------|--------------------------|
  | Pump ID (Title) | Pump ID / serial |
  | First name | Parent / caregiver first name |
  | Last name | Parent / caregiver last name |
  | Contact email | Contact email |
  | Contact phone | Contact phone |
  | Site | Site |
  | Hire type | Hire type |
  | Start date | Start date |
  | Due date | **Outputs of `DueDate` Compose** |
  | Bond held | `75` (fixed) |
  | Payment reference | Payment reference |
  | Status | `On hire` (fixed) |

### 5. Email the parent a copy
- **Action:** *Office 365 Outlook → Send an email (V2)*
- **To:** Contact email (from the form)
- **Subject:** `Your Little Miracles breast pump hire — confirmed`
- **Body:** confirm the hire (name, pump ID, hire type, start & due date) and include
  the agreement details. Optionally link the stored response.

### 6. Notify staff (optional)
- **Action:** *Post a message (Teams)* **or** *Send an email (V2)* to site staff so
  they know a new hire is active.

## Test
Submit a test response → confirm a new **On hire** row appears in the register with the
correct **Due date**, and the confirmation email arrives.

## Note — matching the Hire type value
The register stores `Weekly ($40)` / `Monthly ($100)`; the form may show `Weekly $40` /
`Monthly $100`. The Condition in step 3 keys on **Weekly**, so both work. If you change
the wording later, update this Condition to match.
