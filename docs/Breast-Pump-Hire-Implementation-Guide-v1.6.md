# Breast Pump Hire — Implementation Guide (Phase 1)

**Prepared for:** Little Miracles Trust — Crystal Middleton-Lunn (Finance) & Justine Brooker (Operations)
**Prepared by:** Minette Steynberg, Senior Cloud Solution Architect — advisory
**Status:** Draft v1.6 — for discussion

> This Markdown mirrors the Word guide v1.6. It is structured so an agent can build the Microsoft **Lists**, **Forms** and **Power Automate** flows directly from the specifications below.

---

## 1. Purpose and scope

- **Goal.** Digitise and stabilise the current breast pump hire workflow — replacing paper agreements, the manual spreadsheet and ad-hoc chasing with a light-touch, automated process that gives real-time visibility, a proper audit trail, and far less admin.
- **Principle.** Use what Little Miracles already pay for, keep it simple, and do not over-engineer. Lightspeed and Xero keep doing what they do well (the sale, the payment, the accounting); Microsoft 365 adds the workflow layer around them.
- **In scope (this guide):** Phase 1 — the in-person hire process at the Auckland and Wellington NICU sites, unified onto one workflow.
- **Out of scope:** national online hire and courier delivery (separate Phase 2 feasibility — see Section 13).

---

## 2. What we are building (target state)

Each part of the process is handled by the tool best suited to it. Nothing new is purchased for the core build.

| Function | Tool | Role in the process |
|---|---|---|
| Digital hire agreement | Microsoft Forms | Capture parent + pump details, hire term, T&Cs and consent on a tablet at the bedside |
| Live pump register | Microsoft Lists (SharePoint) | Single source of truth — status, due dates, bond, across both sites |
| Automation | Power Automate | Store the agreement, email the customer copy, send reminders, flag overdues, notify Finance on return |
| Payment (the sale) | Lightspeed EFTPOS | Bond + first period taken at the point of hire; extension invoices |
| Invoicing & refunds | Xero | Extension invoices with pay-now link, bond refunds, reconciliation |

> **Process flow diagram:** see `breast-pump-hire-process-flow.png` (future-state swimlane). The flow is one continuous loop: sign-up → release → reminders → extend or return → return handling → clean & reissue.

---

## 3. Before you start (prerequisites)

| What to confirm | Why it matters | Owner |
|---|---|---|
| A shared SharePoint / Microsoft 365 Group site exists (or can be created) to hold the register — NOT a personal "My Lists" | Keeps data shared and permissioned across both sites; avoids everything living on one person's account | Justine / IT (Matt) |
| Business Premium users (Crystal, Justine) can create Forms, Lists and Power Automate flows | These come with the licences already assigned | Justine |
| Power Automate standard connectors are available (Outlook, SharePoint, Forms, Lists, Approvals) | All core automations run on standard connectors at no extra cost | Justine |
| Lightspeed admin access | To confirm receipt/payment references can be recorded against a hire | Justine |
| Xero access for invoicing and refunds | Extension invoices and bond refunds continue here | Crystal |
| Agree who owns the build vs run | One owner per stage keeps it moving | All |

> **Costs apply ONLY if you choose to automate text messages.** The entire Phase 1 build — the digital agreement, the live register, automated **email** reminders and all notifications — runs on standard connectors included in Business Premium, at **$0 extra**. The only thing that costs anything is automatically sending text (SMS) reminders (see Section 8). SMS is entirely optional; if email reminders are used, this guide costs nothing extra to run.

---

## 4. Stage 0 — Discovery & design decisions (Week 1)

1. Confirm the hire terms in writing: **$75 bond**; **$100 per month** or **$40 per week**; "a month is a month" with discretion on genuine hardship cases.
2. Confirm ownership: who takes the payment and signs people up (SDT/Admin), who owns reminders and escalation (Finance), and who handles condition assessment and cleaning (Operations).
3. Confirm the reminder cadence (recommended default in Section 12) and who is notified when a pump goes overdue.
4. Agree the updated hire agreement Terms & Conditions text (plain-English wording, privacy statement).
5. Confirm the two sites (Auckland and Wellington) will move onto the one shared process.

---

## 5. Stage 1 — Build the live pump register (Microsoft Lists) (Week 3)

The single source of truth that replaces the spreadsheet. Stored as a **SharePoint list** in the shared team site.

**Steps**

1. In the shared SharePoint site, open Microsoft Lists and create a new blank list named **"Breast Pump Hire Register"**.
2. Add the columns below (the "Pump ID" becomes the Title column).
3. Create saved views: All active (Status = On hire), Overdue, Awaiting cleaning, and Available pool.
4. Grant edit access to the SDT/Admin and Finance staff at both sites; keep ownership with the team, not an individual.

**Column specification**

| Column | Type | Notes / choices |
|---|---|---|
| Pump ID (Title) | Single line | Unique asset tag / serial — identifies the physical pump |
| Status | Choice | Available · On hire · Overdue · Returned – cleaning · Retired |
| Site | Choice | Auckland · Wellington |
| First name | Single line | Parent / caregiver (captured separately) |
| Last name | Single line | Parent / caregiver |
| Contact email | Single line | Used by the reminder automation |
| Contact phone | Single line | For manual follow-up / future SMS |
| Hire type | Choice | Weekly ($40) · Monthly ($100) |
| Start date | Date | Date pump released |
| Due date | Date | Auto-set by automation (start + term) |
| Bond held | Currency | Default $75 |
| Amount paid | Currency | First period paid up front |
| Payment reference | Single line | Lightspeed receipt / Xero invoice no. |
| Agreement link | Hyperlink | Link to the stored signed agreement |
| Bond outcome | Choice | Pending · Refunded · Donated |
| Reminder sent | Date | Stamped by the reminder automation |
| Notes | Multiple lines | Free text for exceptions |

---

## 6. Stage 2 — Build the digital hire agreement (Microsoft Forms) (Weeks 2–3)

Replaces the paper agreement. Completed on a tablet or phone at the bedside when the parent signs up.

**Steps**

1. Create a new Microsoft Form named **"Breast Pump Hire Agreement"** in the shared group.
2. Add the fields below; mark the key ones as required.
3. Paste the agreed Terms & Conditions above the consent tick, and include the privacy statement.
4. **Set the response audience to "Anyone can respond"**, so parents can complete it without a Microsoft account (needed for bedside use now and online sign-up later).
5. Set the confirmation message and enable "get email of each response" as a backup.
6. Test on a tablet to confirm it is quick and easy to complete at the bedside.

**Field specification**

| Field | Type | Notes |
|---|---|---|
| Parent / caregiver first name | Text | Required |
| Parent / caregiver last name | Text | Required |
| Contact email | Text | Required — drives all comms |
| Contact phone | Text | Required |
| Site | Choice | Auckland · Wellington |
| Pump ID / serial | Text | Staff enter from the physical pump |
| Hire type | Choice | Weekly $40 · Monthly $100 |
| Start date | Date | Date of hire |
| Bond paid ($75) | Choice | "I confirm the $75 bond has been paid" |
| Payment reference | Text | Lightspeed receipt number |
| Terms & Conditions | Choice (consent) | "I have read and agree to the hire Terms & Conditions" — required |
| Signature (typed name) | Text | Typed full name acts as acknowledgement |

> **On signatures.** A typed full name + a consent tick + the automatic timestamp is a valid acknowledgement for a hire agreement and keeps the build free. A full digital signature product (DocuSign / Adobe Sign) is **not needed** for Phase 1.

> **External sharing — important for a bedside / online form.** Parents have no Little Miracles account, so the form must be set to **"Anyone can respond."** Have a tenant admin confirm external Forms sharing is left enabled in the Microsoft 365 admin centre — it can be switched off org-wide. External responses are **anonymous** (Forms won't record who submitted), so the name, email and phone fields on the form are what identify the hire and give you the address to email the agreement copy. "Anyone with the link" is effectively public: fine for a staff-supervised tablet; treat any online link as public.

---

## 7. Stage 3 — Build the secure bond-refund form

Today bank details are collected by text or email (a privacy risk). Replace with a short, secure Microsoft Form so bank details are captured properly and stored in M365 — not in a text thread.

**Steps**

1. Create a Form named **"Bond Refund or Donation"**.
2. Fields: **First name; Last name; Pump ID**; choice of "Refund my $75 bond" or "Donate my $75 to the Trust"; and (if refund) bank account name and number.
3. Restrict the form to one response and keep responses visible only to Finance.
4. This form link is sent automatically when a pump is marked returned (see Stage 4, Flow 4).

---

## 8. Stage 4 — Configure the automations (Power Automate) (Week 4)

Five flows do the repetitive work. **All use standard connectors (no extra cost).** Build and test them one at a time.

### Flow 1 — New hire captured (Form → SharePoint list)

This flow consolidates each form submission into a single row in the live register. Microsoft Forms does not write to a SharePoint list on its own — this flow is the bridge.

1. **Trigger** — Microsoft Forms → "When a new response is submitted"; select the Breast Pump Hire Agreement form.
2. **Get the answers** — add Microsoft Forms → "Get response details"; set the form, and set Response Id to the trigger's Response Id. (The trigger passes only an ID; this action retrieves the actual answers.)
3. **Calculate the due date** — add a Compose / expression: Start date + term — e.g. `addDays(Start date, 7)` for weekly or `addDays(Start date, 30)` for monthly (branch on Hire type with a Condition).
4. **Create the register row** — add SharePoint → "Create item"; choose the site and the Breast Pump Hire Register, then map each answer to its column (see mapping below); set Status = "On hire" and Bond held = $75.
5. **Email the parent a copy** — add Office 365 Outlook → "Send an email (V2)"; send to the email captured on the form, confirming the hire and attaching or linking the agreement copy.
6. **Notify staff (optional)** — add a Teams or email alert so site staff know a new hire is active.
7. **Save & test** — submit a test response and confirm a new row appears in the register and the confirmation email arrives.

**Field mapping — form answer → register column**

| Form field | Register column | Notes |
|---|---|---|
| Parent / caregiver first name | First name | Personalises reminder emails |
| Parent / caregiver last name | Last name | — |
| Contact email | Contact email | Also the address for the confirmation email |
| Contact phone | Contact phone | — |
| Site | Site | Auckland / Wellington |
| Pump ID / serial | Pump ID (Title) | Identifies the physical pump |
| Hire type | Hire type | Weekly ($40) / Monthly ($100) |
| Start date | Start date | — |
| (calculated in the flow) | Due date | Start date + term (addDays 7 or 30) |
| (fixed value) | Bond held | $75 |
| Payment reference | Payment reference | Lightspeed receipt number |
| (set by the flow) | Status | "On hire" |
| Consent tick + typed name + submit time | Agreement record | Stored with the response as the signed proof |

### Flow 2 — Reminder before term end
- **Trigger:** Scheduled — runs once daily (e.g. 8:00am).
- **Actions:** Get register items where Status = On hire and Due date is within the reminder window → email the parent ("your hire ends on \<date\> — extend or return?") → stamp "Reminder sent".

### Flow 3 — Overdue escalation
- **Trigger:** Scheduled — runs once daily.
- **Actions:** Get items where Status = On hire and Due date is in the past → set Status = Overdue → email Finance the overdue list. Manual follow-up (call/text) and any debt-collection decision stay with a person.

### Flow 4 — Return logged / stop invoicing
- **Trigger:** When a register item's Status changes to "Returned – cleaning".
- **Actions:** Notify Finance that the pump is back and invoicing should stop → email the parent the Bond Refund/Donation form link.

### Flow 5 — Bond outcome (optional)
- **Trigger:** When a Bond Refund/Donation form response is submitted.
- **Actions:** Notify Finance securely with the details → update the register's Bond outcome (Refunded / Donated).

**Automation summary**

| Flow | Trigger | What it does | Tier |
|---|---|---|---|
| 1 | New form response | Creates the hire record, stores + emails the agreement | Standard |
| 2 | Daily schedule | Sends term-end reminders | Standard |
| 3 | Daily schedule | Flags overdue, alerts Finance | Standard |
| 4 | Status = returned | Stops invoicing, sends bond form | Standard |
| 5 | Bond form response | Records refund/donation outcome | Standard |

### Optional add-on — automated SMS reminders (indicative cost)

**The costs below apply ONLY if Little Miracles choose to automatically send text (SMS) reminders.** With the recommended free **email** reminders, there is no cost in this section at all.

To automate texts, Power Automate must use the Twilio connector — a **premium connector**. Switching it on requires one paid Power Automate licence, plus pay-as-you-go Twilio charges:

| Item | Provider | Indicative cost | Source |
|---|---|---|---|
| Power Automate Premium — one user / service account (required to use the Twilio premium connector) | Microsoft | US$15.00 per user / month (billed annually) | [Microsoft pricing](https://www.microsoft.com/en-us/power-platform/products/power-automate/pricing) |
| Outbound SMS to NZ mobiles | Twilio | ~US$0.105 per message segment | [Twilio NZ pricing](https://www.twilio.com/en-us/sms/pricing/nz) |
| Sending phone number (international) | Twilio | from ~US$1.15 / month | [Twilio NZ pricing](https://www.twilio.com/en-us/sms/pricing/nz) |

**Indicative total at Little Miracles' volume:** roughly **US$21–27 per month** (≈ NZ$35–45, approximate, before GST) using an international sending number. Most of this is the fixed Power Automate licence — the texts are only cents each.

**New Zealand-specific considerations** (SMS is more restricted here than in most countries):

- Twilio **can** send SMS to NZ mobiles (two-way messaging supported), so it is usable — but the sender options are limited.
- Branded **alphanumeric sender IDs are not available in New Zealand**, and Twilio does not offer domestic NZ numbers — so texts would arrive from an **international (overseas) number**, which lowers recipient trust and deliverability.
- NZ carriers mandate **dedicated short codes** for compliant bulk messaging (typically US$1,000+ per quarter — not viable at this scale) and require a "Reply to this SMS will be charged" line on every message. See [Twilio's NZ SMS guidelines](https://www.twilio.com/en-us/guidelines/nz/sms).
- If SMS later becomes a priority, also compare **New Zealand-based SMS providers** (see Appendix A), which may be cheaper and more compliant for local sending than Twilio.

> **The one paid licence you'll need for SMS.** The core hire process (digital agreement, live register, **email** reminders, notifications) needs **no paid licence**. A **single Power Automate Premium licence** (~US$15/user/month) is required **only** to switch on automated SMS. Recommendation: launch with free email reminders, and revisit SMS later (evaluating NZ-local options) only if email alone isn't getting pumps back on time.
>
> *Prices are USD list prices, verified from the linked pages as at July 2026, and may change; NZD amounts are approximate and exclude GST.*

---

## 9. Stage 5 — Payments (Lightspeed + Xero) — keep as-is

No change to the money rails — they already work; the rule is simply enforced in the workflow.

- **At sign-up:** bond + first period taken in Lightspeed (EFTPOS). No pump is released until this is paid and the agreement is signed.
- **Extensions:** raise the invoice with a pay-now link (via Lightspeed or Xero) — it flows through to Xero as it does today.
- **Refunds:** bond refunded (less any damage cost) or donated, processed in Xero.

> **Why not run it all in Lightspeed?** Lightspeed is a point-of-sale and inventory system, not a hire/workflow tool — it cannot natively manage hire periods, reminders and returns. Native rental capability requires a separate paid product or add-on. Keeping Lightspeed for the sale and payment, and running the hire workflow in Microsoft 365, is the lowest-cost, best-fit approach.

---

## 10. Stages 6–8 — Pilot, go live, and review

**Stage 6 — Pilot at one site (Week 5)**
1. Run the full process live at Auckland only, for real hires.
2. Tune the reminder wording and timing based on how parents respond.
3. Check the register stays accurate and the agreement copies arrive.

**Stage 7 — Go live at both sites (Week 6)**
1. Bring Wellington onto the same form, register and flows — unifying the two sites.
2. Retire the spreadsheet; brief all staff on the new process.

**Stage 8 — Review & optimise (Week 8)**
1. Review: overdue rate, admin time saved, data quality, and any gaps.
2. Decide whether any small paid add-on (e.g. SMS reminders) is worth it.
3. Open the Phase 2 conversation — national online hire + courier (separate feasibility).

---

## 11. Roles and responsibilities

| Activity | SDT / Admin | Finance | Operations |
|---|---|---|---|
| Take payment & sign up parent | Owns | – | – |
| Maintain the live register | Owns | Views | Oversees |
| Reminders & customer comms | System (auto) | System (auto) | – |
| Overdue escalation / debt collection | Supports | Owns | – |
| Extension approval | Supports | Approves | – |
| Return, condition check & cleaning | Owns | – | Oversees |
| Bond refund / donation | – | Owns | – |

---

## 12. Open decisions to confirm

| Decision | Recommended default | Confirm with |
|---|---|---|
| Reminder cadence | 5 days before due date, on the due date, then +3 days if overdue | Crystal |
| Overdue escalation owner | Finance (Crystal) | Crystal |
| Early return / pro-rata | "A month is a month"; discretion on genuine hardship | Crystal / Justine |
| Payment types at the NICU | EFTPOS (confirm whether cash is accepted) | Justine |
| SMS vs email reminders | Email first (free); add SMS later if needed (small cost) | Crystal |
| Lightspeed product / version | Confirm X-Series in the admin console | Justine |

---

## 13. Out of scope — Phase 2 (future)

Deliberately excluded from this build; consider later once the core process is stable:

- National online hire with courier delivery and returns
- Website / e-commerce integration for online sign-up and payment
- Smart waitlist and demand forecasting
- SMS and AI-assisted customer communications

Because the online sign-up is essentially the same form and flow with delivery added, Phase 1 lays the foundation for Phase 2 with very little rework.

---

## Appendix A — New Zealand SMS gateway options (if SMS is added later)

If Little Miracles decide to automate text reminders later, these NZ-focused gateways work with Power Automate and are a better fit for NZ than Twilio. **Important: whichever provider is chosen, automated SMS still needs the one Power Automate Premium licence** (~US$15/user/month) — the built-in SMS connectors are all classified "premium", and providers that connect via the HTTP action require that same premium licence. So the licence cost is unavoidable; the real choice below is about NZ sender quality, local support and per-text price.

| Provider | NZ-based | Connects via | Indicative pricing (NZD) |
|---|---|---|---|
| [TNZ Group](https://www.tnz.co.nz/Solutions/Integrations/Power-Automate/) | Yes — local support | HTTP action + TNZ REST API | ~$20 / month platform + from ~10c per text; NZ short codes; two-way SMS |
| [SMS Everyone](https://www.smseveryone.co.nz/powerautomate) | Yes | HTTP action | Pay-as-you-go per text (request current rates) |
| [ClickSend](https://help.clicksend.com/en/articles/43924-new-zealand-64) | No — AU (Sinch) | Native certified connector | Needs a dedicated NZ short code: from ~$65 setup + ~$65/mo (6-digit) up to $600 + $350/mo (4-digit); 4–6 weeks to provision |
| [Sinch MessageMedia](https://support.messagemedia.com/hc/en-us/articles/11784399111055-Power-Automate-Receive-SMS-MMS-or-RCS-in-your-Power-Automate-workflows) | No — AU | Native "Sinch" connector | Needs a NZ short code; pricing on request |

> **Recommendation.** For a lean NZ charity, **TNZ Group** is the strongest local fit — New Zealand-based with local support, NZD billing (no currency conversion), NZ-compliant sending, and the lowest ongoing cost (~$20/month plus a few cents per text). It connects through Power Automate's HTTP action. **ClickSend** or **Sinch MessageMedia** offer a slicker drag-and-drop connector, but compliant NZ sending needs a dedicated short code, which adds monthly cost and a 4–6 week setup. Either way, the one Power Automate Premium licence is still required — so adding SMS really means taking on that licence plus a per-text cost. Free email reminders remain the Phase 1 default.
>
> *Pricing is indicative, in NZD unless noted, gathered from provider pages as at July 2026; confirm current rates directly with each provider.*
