# Form: Bond Refund or Donation

Replaces collecting bank details by text/email (a privacy risk). A short, secure
form so bank details are captured properly and stored in M365. (Guide Section 7.)

- **Where:** [forms.office.com](https://forms.office.com) → **New Form** in the shared group
- **Form title:** `Bond Refund or Donation`
- **Description:** `Your breast pump has been returned. Please tell us what to do with your $75 bond.`

## Fields (add in this order)

| # | Question text | Type | Required | Choices / settings |
|---|---------------|------|----------|--------------------|
| 1 | First name | Text (short) | ✅ | |
| 2 | Last name | Text (short) | ✅ | |
| 3 | Pump ID | Text (short) | ✅ | So Finance can match it to the hire |
| 4 | What would you like to do? | Choice | ✅ | `Refund my $75 bond` · `Donate my $75 to the Trust` |
| 5 | Bank account name | Text (short) | ➖ | Show only if refund (see branching) |
| 6 | Bank account number | Text (short) | ➖ | Show only if refund (see branching) |

### Branching (so donors don't see bank fields)

On question 4, open the **⋯ menu → Add branching**:

- `Refund my $75 bond` → go to **Bank account name** (Q5)
- `Donate my $75 to the Trust` → go to **End of form / Submit**

## Settings (gear icon → Settings)

- **Who can respond:** **Anyone can respond** (parents have no account).
- **One response per person:** **ON** (guide: "restrict to one response").
- **Responses visible to:** keep to **Finance only** — share the form's edit/results
  access with Finance staff only. Do not add it to a broadly-shared group.

## Security note

Bank details are sensitive. Keep results access tight (Finance only), and make sure
this form's **link is only sent by Flow 4** when a pump is marked returned — not
posted anywhere public.

## After building

- Copy the form's **share link** — you'll paste it into **Power Automate Flow 4**
  (the email that goes to the parent when the pump is returned).
- **Flow 5** ("When a new response is submitted") points at this form to record the
  bond outcome back on the register.
