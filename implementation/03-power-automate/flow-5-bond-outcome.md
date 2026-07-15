# Flow 5 — Bond outcome (optional)

When a parent submits the Bond Refund/Donation form, notify Finance securely and
record the outcome on the register. (Guide Section 8, Flow 5.)

- **Type:** Automated cloud flow
- **Name:** `Pump Hire — Bond outcome`

## Steps

### 1. Trigger — Microsoft Forms
- **Action:** *Microsoft Forms → When a new response is submitted*
- **Form Id:** `Bond Refund or Donation`

### 2. Get the answers
- **Action:** *Microsoft Forms → Get response details*
- **Form Id:** `Bond Refund or Donation`
- **Response Id:** trigger's **Response Id**

### 3. Find the matching register row (by Pump ID)
- **Action:** *SharePoint → Get items*
- **Site / List:** shared site / **Breast Pump Hire Register**
- **Filter Query (OData):**
  ```
  Title eq '@{body('Get_response_details')?['<Pump ID answer>']}'
  ```
  (Pick the **Pump ID** dynamic content instead of typing the raw key.)

### 4. Work out the outcome
- **Action:** *Control → Condition*
  - `What would you like to do?` **is equal to** `Refund my $75 bond`
- Use this to set the value written in step 5:
  - **If yes:** outcome = `Refunded`
  - **If no:** outcome = `Donated`
  (e.g. set a string variable `Outcome`, or update the item in each branch.)

### 5. Update the register (inside Apply to each over Get items)
- **Action:** *SharePoint → Update item*
  - **Id:** current item **Id**
  - **Bond outcome:** `Refunded` or `Donated` (from step 4)

### 6. Notify Finance securely
- **Action:** *Office 365 Outlook → Send an email (V2)*
  - **To:** Finance (e.g. Crystal) — **do not** post bank details anywhere shared
  - **Subject:** `Bond outcome — @{body('Get_response_details')?['<Pump ID answer>']}`
  - **Body:** parent name, pump ID, outcome; and **if a refund**, the bank account
    name & number from the form so Finance can process it in Xero.

## Test
Submit a test refund response and a test donation response → confirm the register's
**Bond outcome** updates correctly and Finance receives the secure notification.

## Security
This flow handles bank details. Keep the Finance recipient tight, never CC broadly,
and don't write bank details into the SharePoint list — only the outcome
(`Refunded` / `Donated`) belongs there.
