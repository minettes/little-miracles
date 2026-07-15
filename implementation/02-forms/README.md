# 02 — Microsoft Forms build sheets

Microsoft Forms has **no supported import format**, so these two forms are built
by hand in the browser. Each sheet below is exact — sign in at
[forms.office.com](https://forms.office.com) with a Business Premium account and
click through in order.

> Build these in the **shared group**, not your personal Forms, so ownership stays
> with the team.

## Forms in this folder

| Form | Purpose | Triggers |
|------|---------|----------|
| [hire-agreement-form.md](hire-agreement-form.md) | Digital hire agreement, completed at the bedside | Power Automate **Flow 1** |
| [bond-refund-form.md](bond-refund-form.md) | Secure bond refund / donation request | Power Automate **Flow 5** |

## Important tenant setting (do this first)

Parents have **no Little Miracles account**, so the Hire Agreement form must be set
to **"Anyone can respond."** Have a tenant admin confirm external Forms sharing is
left **enabled** in the Microsoft 365 admin centre — it can be switched off org-wide.

- External responses are **anonymous** (Forms won't record who submitted), so the
  name / email / phone fields on the form are what identify the hire.
- "Anyone with the link" is effectively public — fine for a staff-supervised tablet;
  treat any online link as public.
