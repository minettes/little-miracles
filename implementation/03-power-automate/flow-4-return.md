# Flow 4 — Return logged / stop invoicing

When staff mark a pump **Returned - cleaning** in the register, tell Finance to stop
invoicing and email the parent the secure Bond Refund/Donation form.
(Guide Section 8, Flow 4.)

- **Type:** Automated cloud flow
- **Name:** `Pump Hire — Return logged`

## Steps

### 1. Trigger — When an item is created or modified
- **Action:** *SharePoint → When an item is created or modified*
- **Site / List:** shared site / **Breast Pump Hire Register**

### 2. Only continue when Status just became "Returned - cleaning"
- **Action:** *Control → Condition*
  - `Status` **is equal to** `Returned - cleaning`
- Put steps 3–4 in the **If yes** branch.

> **Avoid re-firing:** the trigger runs on every edit. To fire the notification only
> once, either (a) add a Yes/No column `ReturnNotified` and check it's `false` here,
> then set it `true` in step 4; or (b) use *Trigger conditions* on the trigger:
> `@equals(triggerBody()?['Status']?['Value'], 'Returned - cleaning')`.

### 3. Notify Finance to stop invoicing
- **Action:** *Office 365 Outlook → Send an email (V2)*
  - **To:** Finance (e.g. Crystal)
  - **Subject:** `Pump returned — stop invoicing: @{triggerBody()?['Title']}`
  - **Body:** pump ID, parent name, site, return date. "Invoicing can stop."

### 4. Email the parent the Bond Refund/Donation form
- **Action:** *Office 365 Outlook → Send an email (V2)*
  - **To:** `ContactEmail`
  - **Subject:** `Your breast pump has been returned — your $75 bond`
  - **Body:** thank them and include the **share link of the Bond Refund/Donation form**
    (from [02-forms/bond-refund-form.md](../02-forms/bond-refund-form.md)).
- *(If using the `ReturnNotified` approach)* **Update item** → set `ReturnNotified` = `true`.

## Test
Change a test row's **Status** to `Returned - cleaning` → confirm Finance is notified
and the parent gets the bond form link (and it doesn't fire again on further edits).
