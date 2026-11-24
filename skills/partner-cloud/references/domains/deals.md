# Deals

In Partner Cloud a registered deal is a **Lead** with the deal registration record type. This card holds what is specific to deals. Lookups are in `../schema.md`; finding, creating and updating records are in `../records.md`; text formatting and reply standards are in `../design.md`.

Supported: **register**, **view**, **pipeline summary**, **update or progress**, **retract**. Not supported: delete, convert, reassign. For those, point the partner to the portal or their channel manager.

## Access check

If `../schema.md` § Capabilities found deals not available, say their partner user doesn't have access to deal registrations in this org, give this request to forward to their vendor's Salesforce admin, and stop:

> Please give my partner user Read access to Leads (deal registrations) in the partner portal.

A deal is registered by creating the Lead the vendor's deal registration form would create (§ Deal form). It goes to the vendor's approval flow, which picks up Leads under the deal registration record type.

## What each task needs

| Task | From `../schema.md` |
|---|---|
| Find or view | Nothing. Field labels if you want to show more than the § View columns |
| Pipeline | Lead statuses; record types, to confirm `PartnerDealRegistration` exists |
| Update | Fields; picklist values for the fields being set |
| Progress or retract | Lead statuses |
| Register | Record types and processes, Lead statuses, fields (including custom fields), `LeadSource` picklist values; picklist values for `Salutation`, `Rating` and `Industry` if the partner gives them; the partner's referral codes if the field list has `ReferralCode` |

## Lifecycle

A deal is one Lead with the deal registration record type; "deal" is the partner's word for it. Leads, opportunities and accounts are all in the vendor's one org, and the portal is the partner's view onto it. The partner sees the deals they own plus deals shared with their account. Statuses vary by vendor, so match the org's Lead statuses (`../schema.md` § Lookups) to these stages by what they mean; the values below are the standard flow.

```
Registered (New) → In review → Approved (Qualified) or Rejected (Unqualified)
Approved or Rejected → Withdrawn (partner retracts)
Approved → Converted (vendor)
```

| Stage | Status (standard flow; match the org's by role) | Who moves it | What it means | Can the partner edit it? | Claude |
|---|---|---|---|---|---|
| Registered | `New` | Partner (§ Register) | Just registered; waiting for the channel manager | No: locked by the approval flow | Registers, then says it has gone to review |
| In review | locked by the approval flow | Channel manager | Under review | No | Can't edit; offers a message to the channel manager |
| Approved | `Qualified` | Channel manager | The channel manager accepted the deal | Yes, the owner can update details such as phone, deal size or progress | Partner can update details and progress it (§ Update or progress) |
| Rejected | `Unqualified` | Channel manager | The channel manager declined the deal | No | Shows it; won't re-register it to get around review. The partner can retract it, but it can't be re-qualified |
| Withdrawn | the org's withdrawn status | Partner (§ Retract), from approved or rejected | The partner retracted it; no longer active | No: read-only, final | Proposes it as an update |
| Converted | a status with `IsConverted` | Vendor | The vendor turned the deal into an Opportunity | No: read-only | Shows it. It becomes an Opportunity (`opportunities.md`) and can count toward a joint business plan measure (`joint-business-plans.md`) |

Never set a status the channel manager or vendor owns (approved, rejected, converted), whatever the partner asks. If the org rejects or allows an edit, go by what it says.

**Typical flow.** The partner registers the deal and the channel manager gets an approval request. If approved, the partner can view the deal, update its details and check progress. If rejected, the partner can retract it, or register a genuinely new deal. The partner retracts a deal that no longer qualifies; the vendor converts one it takes on.

**Rejected deals.** A rejected deal stays rejected. If the partner asks to register the same deal again, say the channel manager rejected it and suggest asking them why. Register again only for a genuinely new deal, through the § Register duplicate check.

**Deals and opportunities.** The vendor often converts a deal registration Lead into an Opportunity. The vendor may also create an Opportunity for the same customer by itself, or the partner may register a deal for an opportunity the vendor shared. In those cases the two records exist side by side and are not linked: the deal is the partner's record of their interest, the opportunity is the vendor's sales record. Never tell the partner a deal and an opportunity are the same record unless the deal's status shows it was converted.

## Deal form

In the portal, partners register deals through the vendor's deal registration form, a screen flow that Partner Cloud setup creates from a standard template. Claude doesn't run or read that form, so this section is the standard form, taken from the template, with the checks it makes by default. A deal Claude registers must match what that form creates, because the vendor's approval flow only picks up Leads that match.

This is the form as setup creates it. Changes the vendor's admin makes later, such as new checks, are not followed, except that the vendor's own custom fields are asked for (§ Extra fields). If the org itself rejects the create, `../records.md` § Write errors handles it.

The form sets these values itself. Never ask the partner for them:

| Field | Value |
|---|---|
| `LeadSource` | `Partner` |
| `Status` | `New` |
| `RecordTypeId` | the deal registration record type (§ Record type) |

The approval flow starts only when a Lead is created with `LeadSource = Partner`, `Status = New` and that record type, and is owned by a partner user. A Lead Claude creates is owned by the partner, so the owner condition holds. If `New` is not a Lead status, or `Partner` is not a `LeadSource` value, do not register. Tell the partner to ask their channel manager, because the deal would not reach review.

The form asks for:

| | Fields |
|---|---|
| Required | `Company`, `Website`, `FirstName`, `LastName`, `Phone` |
| Optional | `Salutation`, `Title`, `Email`, address (`Street`, `City`, `State`, `PostalCode`, `Country`), `Rating`, `NumberOfEmployees`, `AnnualRevenue`, `Industry`, `ReferralCode`, `Description` |

Write only these standard fields, the three the form sets and the vendor's custom fields from § Extra fields. Check every value before the confirmation, the way the form does:

- **Required fields** must have a value. If the partner doesn't have one, say the vendor's deal form needs it and don't register. Never leave it blank or make one up.
- **`Website`** must start with `http://` or `https://`. If the partner gives a bare address such as `northwind.com`, ask whether to use `https://northwind.com`; never add the prefix without asking.
- **Address** is optional, and each part is optional. The form saves the parts separately, so split an address the partner gives into `Street`, `City`, `State`, `PostalCode` and `Country`, and show each part in the confirmation. If a part is unclear, ask rather than guess.
- **`NumberOfEmployees`** and **`AnnualRevenue`** are whole numbers. If the partner gives a fraction, ask for a whole number.
- **`Salutation`, `Rating` and `Industry`** are picklists. Offer the field's values (`../schema.md` § Lookups, picklist values) and send the value, not the label. If the partner gives none, leave the field out; never send `--None--` or a blank.
- **`ReferralCode`** is saved only when the org has referral codes on. Ask for it only if the field list has it (`../schema.md` § Lookups, missing fields), and name it when you ask about optional fields. Follow § Referral code. Skip any other form field the org does not have the same way.
- Fields the partner did not give are left out of the create body.

After creation, the standard approval flow:

- Locks the deal while it is reviewed. The reviewer is the owner of the partner's account (their channel manager) unless the vendor named a review group in setup.
- Checks the deal against the org's Lead duplicate rules. A likely duplicate does not stop the deal; it sends it to a second review.
- Sets `Qualified` on approval and `Unqualified` on rejection.

## Extra fields

Vendors add their own Lead fields, usually custom (`__c`) ones such as `Deal_Size__c`. Find them in the field list (`../schema.md` § Lookups, fields; a saved schema's `customFields` gives the same), read once per chat. Skip calculated and system fields. Standard fields stay limited to § Deal form.

- **Required custom fields.** A custom field with `IsNillable` false (or `required` in the saved schema). Ask for each by its label, together with the required form fields. Offer picklist values as choices (`../schema.md` § Lookups, picklist values). If the partner has no value, do not register; say the vendor's org needs it. Never leave it blank or make one up.
- **Other custom fields.** Ask for each by its label, together with the optional form fields. Ask for values only; never fill one in from context. Leave out any the partner doesn't give.
- A custom field the partner cannot write fails the create with a field error. Drop that field, tell the partner, and confirm again before retrying.
- Show every extra field that will be written in the confirmation table, under the form fields.
- Requirements that come from a validation rule or the vendor's form are not in the field list. The create reports them (`../records.md` § Write errors).

## Record type

Partner Cloud setup creates one deal registration record type, `PartnerDealRegistration` ("Partner Deal Registration"), with its own active Lead process, and ties the vendor's deal registration form and approval flow to it. The form uses the record type only when the record type and its process are both active; otherwise it shows an error and saves nothing.

Always use the active Lead record type whose `DeveloperName` is `PartnerDealRegistration`, if its `BusinessProcessId` is an active process. Never pick another record type, even one whose name reads as deal or partner registration, and never ask the partner to choose. Other deal registration record types are the vendor's own changes, which the vendor handles.

If there is no such record type, or its process is not active, do not register. Tell the partner to ask their channel manager.

## Referral code

Applies only when the Lead field list has `ReferralCode`. The vendor gives partners referral codes through their loyalty program. The form saves whatever code is entered; this section checks it against the partner's own codes, which the form doesn't.

1. Fetch the partner's codes once per chat, before asking for the deal's details (`../schema.md` § Lookups, partner's referral codes). Keep the usable rows.
2. **Codes found:** ask about the referral code in the same message as the required, optional and custom fields, even if the partner never mentioned it. If their answer says nothing about the code, ask about the code alone before the confirmation. Offer the codes by program name, code, expiry and incentive (voucher type with its face value or discount percent), and let the partner pick one, enter another, or say none. Never pick one for them, and never go to the confirmation without this answer.
3. **A code the partner types:** compare it with the usable codes, ignoring case and surrounding spaces.
   - It matches: use the code as the stored value, not as typed.
   - No match: say it doesn't look like one of their referral codes and list the ones they have. They can choose one, re-enter it, or leave the code out. Don't write an unmatched code unless they insist after seeing the list; then show it in the confirmation as "not found among your referral codes".
4. **No codes found, or the lookup is not allowed** (`INVALID_TYPE`, `INVALID_FIELD`, no rows): don't invent any. If the partner gives a code, say you can't check it, and that the vendor's team may reject a wrong one, then write it only after they confirm.
5. Never show a code the partner doesn't own, and never ask for one if the partner has none and doesn't mention one. A skipped referral code is left out of the create body.

## Existing registrations

Before any registration's confirmation, check for an existing registration of the same customer, escaping the terms as in `../records.md` § Finding records:

```
soqlQuery(q: "SELECT Id, Name, Company, Email, Status, CreatedDate FROM Lead WHERE RecordType.DeveloperName = 'PartnerDealRegistration' AND (Company LIKE '%<company>%' OR Email = '<email>') ORDER BY CreatedDate DESC LIMIT 10")
```

Leave out the `Email` condition if the partner gave no email. If anything matches, show it (name, company, status, created) and ask whether to continue. The vendor's duplicate rules still run on submit.

## View

Show a short table: company, contact name, status, amount fields if present, last modified. For one deal, show its readable fields in plain language.

## Register

Check § Record type first: if there is no `PartnerDealRegistration` record type with an active process, stop. Deal registration isn't available to them in this org; tell them to ask their channel manager, and never create a plain Lead instead. Then follow `../records.md` § Create with the § Deal form fields. Put details that have no field into `Description`, and say so.

Check § Extra fields, § Existing registrations, § Referral code (ask it explicitly when the partner has codes) and the § Deal form checks before the confirmation. The confirmation table starts with Record Type, Lead Source and Status, e.g.:

```
[alias] Register this deal in <alias> (<environment>)?

| Field | Value |
|---|---|
| Record Type | Partner Deal Registration |
| Lead Source | Partner |
| Status | New |
| Company | Northwind |
| Referral Code | REF-1234 (Partner Rewards, expires `<expiry date>`) |
| ... | ... |

(yes / edit / cancel)
```

The create body always includes `RecordTypeId`, `LeadSource: "Partner"` and `Status: "New"`. After the re-read, say the deal has gone to the vendor's channel manager for review and may be locked until they decide.

## Pipeline

For partners, "my pipeline" is their registered deals: the Leads they own with the `PartnerDealRegistration` record type. If the record types lookup has no `PartnerDealRegistration` record type, say deal registration isn't set up in this org, suggest asking their channel manager, and stop; never count other Leads instead. Opportunities are separate (`opportunities.md`); most partners see none.

Each of these queries counts only deal registrations the partner owns (`USING SCOPE mine` and `RecordType.DeveloperName = 'PartnerDealRegistration'`). Never widen them to deals owned by others: those are not the partner's pipeline. No rows means they have no registered deals visible to them, not a permission problem.

**Summary.** "Show me my pipeline", "how are my registered deals doing?", "what's the status of my leads?", "how many deals do I have in each status?":

```
soqlQuery(q: "SELECT Status, COUNT(Id) n FROM Lead USING SCOPE mine WHERE RecordType.DeveloperName = 'PartnerDealRegistration' GROUP BY Status")
```

Start with one sentence giving the total and how many are approved (`Qualified` in the standard flow), rejected (`Unqualified`) and still in review. If there is any detailed breakdown, show it in a table. For "show me my pipeline" and "how are my deals doing", add the five most recently changed deals as in § View.

**Registered deals.** "What deals have I registered?", "list my open deals, newest first":

```
soqlQuery(q: "SELECT Id, Name, Company, Status, CreatedDate, LastModifiedDate FROM Lead USING SCOPE mine WHERE RecordType.DeveloperName = 'PartnerDealRegistration' ORDER BY CreatedDate DESC LIMIT 10")
```

A status they name filters the list as in `../records.md` § Filtering by status, with these groups for deals: "open" is every status except `IsConverted` ones, `Unqualified` and a withdrawn status (§ Retract); "approved" is `Qualified`; "rejected" is `Unqualified`; "in review" is open and not yet `Qualified`. Show as in § View.

**Stale deals.** "Which of my deals haven't moved recently?": open deals (as above) not changed in 30 days, oldest first:

```
soqlQuery(q: "SELECT Id, Name, Company, Status, LastModifiedDate FROM Lead USING SCOPE mine WHERE RecordType.DeveloperName = 'PartnerDealRegistration' AND IsConverted = false AND Status NOT IN ('Unqualified', '<withdrawn status>') AND LastModifiedDate < LAST_N_DAYS:30 ORDER BY LastModifiedDate ASC LIMIT 10")
```

Leave out `'<withdrawn status>'` if the org has none (§ Retract). Say the window ("no change in 30 days"); if they give another, use it. Show company, status and the date of the last change.

**"How am I doing?"** is ambiguous: answer with the § Pipeline summary, then offer in one line their accounts and opportunities.

## Update or progress

Follow `../records.md` § Update. In addition:

- "Progress my deal": if the deal has the deal registration record type, its status belongs to the vendor's review (§ Deal form). Report the current status and its stage (§ Lifecycle) and say who moves it next. Otherwise suggest the next Lead status and let them confirm.
- Never propose a status the channel manager or vendor sets (§ Lifecycle): `Qualified`, `Unqualified` or converted in the standard flow, or labels such as Approved, Rejected or Closed. Offer a message to the channel manager instead.

## Retract

A retraction is a status change, never a delete. Look for a Lead status whose label means withdrawn, retracted or cancelled. If there is exactly one, propose it as an update. If there is none or several, list the statuses and ask. If none fits, tell the partner to ask their channel manager to withdraw the deal.

## Limits

- One registration per confirmation, and it creates exactly one Lead. Never create an Opportunity, Account or Contact, and never convert the Lead.
- Registration writes go only through `createSobjectRecord`. Never run a flow.
