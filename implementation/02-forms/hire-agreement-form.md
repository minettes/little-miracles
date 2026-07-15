# Form: Breast Pump Hire Agreement

Replaces the paper agreement. Completed on a tablet/phone at the bedside when the
parent signs up. (Guide Section 6.)

- **Where:** [forms.office.com](https://forms.office.com) → **New Form** in the shared group
- **Form title:** `Breast Pump Hire Agreement`
- **Description:** `Please complete this agreement to hire a breast pump from Little Miracles Trust.`

## Fields (add in this order)

| # | Question text | Type | Required | Choices / settings |
|---|---------------|------|----------|--------------------|
| 1 | Parent / caregiver first name | Text (short) | ✅ | |
| 2 | Parent / caregiver last name | Text (short) | ✅ | |
| 3 | Contact email | Text (short) | ✅ | Turn on **Restrictions → must be an email**. Drives all comms. |
| 4 | Contact phone | Text (short) | ✅ | Restrictions → number optional |
| 5 | Site | Choice | ✅ | `Auckland` · `Wellington` |
| 6 | Pump ID / serial | Text (short) | ✅ | Staff enter from the physical pump |
| 7 | Hire type | Choice | ✅ | `Weekly $40` · `Monthly $100` |
| 8 | Start date | Date | ✅ | Date of hire |
| 9 | Bond paid ($75) | Choice | ✅ | Single choice: `I confirm the $75 bond has been paid` |
| 10 | Payment reference | Text (short) | ✅ | Lightspeed receipt number |
| 11 | Terms & Conditions | Choice (consent) | ✅ | Single choice: `I have read and agree to the hire Terms & Conditions` |
| 12 | Signature (typed name) | Text (short) | ✅ | Typed full name acts as acknowledgement |

> **Before field 11**, paste the agreed **Terms & Conditions** text and the
> **privacy statement** (from Stage 0). Use a *Section* or the question subtitle so
> parents read them before ticking consent.

> **On signatures.** A typed full name + the consent tick + the automatic timestamp
> is a valid acknowledgement for a hire agreement. No DocuSign / Adobe Sign needed
> for Phase 1.

## Settings (gear icon → Settings)

- **Who can respond:** **Anyone can respond** ← required for bedside/online use.
- **Response options:** leave **one response per person OFF** (anonymous parents).
- **Get email notification of each response:** **ON** (backup copy).
- **Confirmation message:** e.g.
  `Thank you — your breast pump hire is being set up. You'll receive a confirmation email shortly.`

## Choice-value consistency (so Flow 1 maps cleanly)

Keep these **exactly** matching the register's choices:

| Form field | Must match register column |
|------------|----------------------------|
| Site | `Auckland` / `Wellington` |
| Hire type | Register uses `Weekly ($40)` / `Monthly ($100)`. On the form the guide shows `Weekly $40` / `Monthly $100`. **Flow 1 branches on the word "Weekly"**, so either is fine — just don't change the wording after the flow is built. |

## After building

- Test on a tablet to confirm it's quick at the bedside.
- Note the form — **Power Automate Flow 1** ("When a new response is submitted")
  points at it.
