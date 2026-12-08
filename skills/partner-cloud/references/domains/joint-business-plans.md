# Joint business plans

A joint business plan (JBP) is the plan a partner and their vendor's channel manager agree for working together: objectives for a period, a target for each, and progress against them. It is a negotiated commitment, not just a set of records. Help the partner understand the plan, judge it, push back on it and deliver on it. This card holds what the schema can't tell you. Lookups are in `../schema.md`; finding, creating and updating records are in `../records.md`; text formatting and reply standards are in `../design.md`.

Every query in this card has a `LIMIT`. Keep one on any query you add, except a `COUNT()` or `SUM()` without `GROUP BY`: it returns one row, and the org rejects a `LIMIT` on it.

## How a joint business plan works

Read this before any JBP task.

- **The plan is on the partner's own account.** `AccountPlan.AccountId` is the partner company (`IsPartner = true`), not an end customer. End customers appear only as the accounts on records linked to a measure. A partner account can have several plans, e.g. one per fiscal year. Never create one on a non-partner account.
- **The objects:**

  | Object | What it is |
  |---|---|
  | `AccountPlan`, record type `AccountPlans_JointBusinessPlans` | The plan, with seven text sections: Go-to-market strategy, Enablement overview, Enablement goal, Channel marketing overview, Channel marketing goal, Risk, Risk mitigation |
  | `AccountPlanObjective` | A time-boxed objective with an owner (`ObjectiveOwner`) and an auto-link switch (`IsObjMeasRelaAutolnkEnab`) |
  | `AccountPlanObjectiveMeasure` | A measure: a target, a current value, a `ValueType` and `CurrentValueTimestamp`. It is **automatic** when `AccountPlanObjMeasCalcDefId` is set, **manual** otherwise |
  | `AccountPlanObjMeasRela` | One row per record counted toward a measure, with `LinkStatus` `AutoLinked`, `ManuallyLinked` or `ManuallyUnlinked` |
  | `AccountPlanObjMeasCalcDef` | A calculation: the object (`TargetObject`) and field (`TargetField`) an automatic measure adds up |
  | `AccountPlanObjMeasCalcCond` | The calculation's filters: `FieldName`, `Operation`, `Value` |
  | `EnablementPgmAccountSummary` | Enrolled, completed and behind user counts per enablement program and partner account. Maintained nightly; read-only |

- **Calculations shipped with JBP:** Sales Pipeline Value (Opportunity amount), Partner MDF Funds Claimed (fund claim amount) and Enablement Programs Completed (users completed). Vendors add and change their own. Never assume what a measure counts from its name or its calculation's name: read the conditions (§ Explain a measure). The shipped Sales Pipeline Value counts **open** opportunities (`IsClosed = false`, `IsWon = false`), not closed-won revenue.
- **How a value gets there:**
  - Every night the auto-link job looks at objectives that have auto-link on, have both dates, span 90 days or less, and sit on partner accounts.
  - For each automatic measure it links records of the calculation's object that match all its conditions, were last modified within the objective's dates, and can be read by at least one active user of the partner account.
  - It keeps at most 2,500 links per measure. It never touches `ManuallyLinked` or `ManuallyUnlinked` rows, and it removes its own `AutoLinked` rows that no longer qualify.
  - A nightly job then recalculates the values. A manual link or unlink also triggers a recalculation in the background.
  - So an automatic measure's current value is as of its `CurrentValueTimestamp`, normally last night.
- **Who does what:** the channel manager owns the plan. They choose the objectives, turn auto-link on, decide what each measure counts and agree the targets. The partner contributes progress on manual measures, links, the text sections and proposals.

## Lifecycle

A joint business plan is a shared plan between the partner and the channel manager, covering goals, targets and progress. Either of them can create it. Plan and objective `Status` values vary by vendor: take them from `../schema.md` § Lookups and match them to these stages by what they mean.

```
Drafted → agreed with the channel manager → tracked → closed
```

| Stage | Status (standard; match the org's by role) | Who moves it | What it means | Claude |
|---|---|---|---|---|
| Drafted | Not Started | Partner or channel manager (§ Create a plan) | The plan exists but its start date hasn't arrived | Proposes the plan from past plans; creates what the partner confirms |
| Agreed with the channel manager | Not Started or Active | Channel manager | Targets, dates and scope are commitments (§ Commitments) | Drafts proposals for targets, dates and scope; writes one only when the partner says the channel manager agreed |
| Tracked | Active | Partner for manual measures, links and text sections; the nightly jobs for automatic measures | The plan is current, within its date range | Updates progress (§ Update a measure, § Link and unlink); explains, paces and forecasts it |
| Closed | Closed | Channel manager | The plan has ended; kept for reference | Reads it to compare final values with targets and plan the next period (§ Learn from past plans) |


**A plan's contents.** Objectives (goals such as Pipeline or Training, with dates and an owner) and, for each, measures (a target and a current value). A measure is **manual** (the partner or channel manager sets the value, e.g. Training = 8 of 20) or **automatic** (the org calculates it from linked records, e.g. Pipeline = the sum of open opportunity amounts). The fields are in § Fields.

**A measure's flow.** The target is set (a commitment) → the current value is tracked, by hand or by linked records → at the plan's end the final value is recorded and compared with the target.

**Example.** A Pipeline measure with auto-link on, on an objective running Jan 1 to Mar 31. An opportunity for Acme worth $100k is open, on an end-customer account and was last modified Jan 15, so the nightly job links it and it counts toward the measure. Whether it counts depends on the measure's conditions and the dates (§ Explain a measure), not on how the opportunity relates to a deal (`deals.md` § Lifecycle).

**Typical flow.**

1. Create the plan, e.g. "FY27 Plan" for Jan 1 to Dec 31.
2. Add objectives, e.g. Pipeline (auto-link on) and Training (manual).
3. Agree the targets with the channel manager, e.g. Pipeline $500k and Training 20.
4. Track progress: the partner updates Training; opportunities auto-link to Pipeline.
5. Review progress: target against current value against time elapsed.
6. At the end the plan is closed and the final values are compared with the targets.
7. Create the next period's plan and carry forward what ended unfinished.

## Supported

- **Understand and view:** plans, objectives, measures, what each measure counts and linked records.
- **Work the plan:** explain the numbers (§ Explain the numbers), pace and forecast, whether a target is realistic and how to push back, plan quality, what changed since a date, a QBR pack, next steps, and learning from past plans.
- **Change, with the vendor's permission:** create a plan or an objective; update a plan's or objective's fields, a manual measure's current value, and link or unlink records. Targets, objective dates and removing scope are commitments (§ Commitments).

Not supported: delete anything, create a measure, change a calculation, or turn auto-link on or off. For those, point the partner to their channel manager.

## Availability, once per chat

JBP needs Partner Cloud with Account Plans, and Account Plans for the partner's user. Portal users can't read licences, so check the objects.

- If `../schema.md` § Capabilities found joint business plans not available (an error on `AccountPlan`), they aren't turned on for their user. Say so, suggest asking the channel manager, and stop.
- Otherwise, before the first JBP task in a chat, check that the org has the joint business plan record type:

  ```
  soqlQuery(q: "SELECT Id FROM RecordType WHERE SobjectType = 'AccountPlan' AND DeveloperName = 'AccountPlans_JointBusinessPlans' AND IsActive = true LIMIT 1")
  ```

  No row: the org doesn't have joint business plans. Say so and stop. A row: JBP is available. Keep the result for the chat and do not run it again.

## Access

Every partner with JBP can view their plans. Creating or changing them needs permission from the vendor. Raise access only when the partner asks to create or change something and the org says no. Do not mention it when showing plans, in analysis, or in a create or update confirmation.

- For an update, check `../records.md` § Edit rights once the partner has asked for the change, before proposing it. Without edit rights, say they can view the record but not change it, and give § Message for the channel manager. Do not propose the change.
- A commitment (§ Commitments) starts as a proposal for the channel manager, which needs no edit rights. Draft it whatever the partner's access, and check edit rights only when the partner asks to write a change the channel manager has agreed.
- For a create, check `../records.md` § Create rights once the partner has asked for it, in the same turn as the first reads, before asking for any values: `AccountPlan` with `Name` for a plan, `AccountPlanObjective` with `Name` for an objective, `AccountPlanObjMeasRela` with `AccountPlanObjectiveMeasureId` for a link. If it is `false`, say in that reply that they can view plans but not create them, and give § Message for the channel manager. Do not show a confirmation. For a plan, offer the proposal as a draft for the channel manager instead (§ Create a plan).
- When a create or update fails with `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY` or an `INSUFFICIENT_ACCESS_*` code, say nothing was saved, and give § Message for the channel manager.

### Message for the channel manager

> I'd like to update our joint business plan, but my partner user can only view it. Could your Salesforce admin give me Create and Edit access to Account Plans, Account Plan Objectives, Account Plan Objective Measures and Account Plan Objective Measure Relationships, with edit access to the fields involved?

## Which account and which plan

**The partner's accounts** start from `Contact.AccountId` in `../connections.md` § Readiness check. A contact can also be related to other accounts:

```
soqlQuery(q: "SELECT AccountId, Account.Name FROM AccountContactRelation WHERE ContactId = '<ContactId>' AND IsActive = true AND Account.IsPartner = true LIMIT 20")
```

`INVALID_TYPE` means the org doesn't relate contacts to several accounts: use `Contact.AccountId` only. Only these accounts are theirs. Never read or create a plan on any other account, even one the partner can see, such as a customer account or another partner's.

**Several accounts:** ask which account the partner means, listing the names, before showing, creating or changing anything. Skip the question when the partner has already named one, or when only one account has plans and they are viewing. Keep the choice for the chat until they name another account.

**Several plans:** on the chosen account, ask which plan before showing details or analysis, and before any create or update in a plan. List each plan's name, status and dates. Do not pick the most recently changed one, and do not merge plans into one answer unless the partner asks for all of them or the task compares plans (§ Learn from past plans). Skip the question when there is one plan, or when the partner's words match exactly one plan's name; if they match several, list just those. Keep the choice for the chat until they name another plan.

## Fields

Take fields from `../schema.md` § Lookups, fields, for each object you read or write, once per chat. In the queries below, `<custom fields>` means the object's `__c` fields from that list; show them with the standard ones, by label. On create, ask for the required custom fields, as `../schema.md` defines them. If a field is missing from the list, leave it out of the query.

| Task | From `../schema.md` |
|---|---|
| View or analyse | Fields of `AccountPlan`, `AccountPlanObjective` and `AccountPlanObjectiveMeasure` |
| Create plan | The record type Id for `AccountPlan` (§ Ids before writes); `AccountPlan` fields; picklist values for the fields being set |
| Create objective | `AccountPlanObjective` fields; picklist values for the fields being set |
| Link | The `DataType` of `AccountPlanObjMeasRela.ReferenceRecordId`, which lists the kinds of records a measure can count |
| Update | Fields; picklist values for the fields being set |
| Plan or objective status, in a review | Picklist values for `Status` |

## Reading the data

- **Values:** the value pair to read is the one for `ValueType`: `TargetCurrencyValue` and `CurrentCurrencyValue`, `TargetNumberValue` and `CurrentNumberValue`, or `TargetPercentValue` and `CurrentPercentValue`. If both are empty, no values are set yet. For currency values, show `targetText` and `currentText` (`../schema.md` § Currency).
- **Automatic or manual:** `AccountPlanObjMeasCalcDefId` set means automatic; linked records drive the current value. Manual means the partner or channel manager sets it.
- **When:** `CurrentValueTimestamp` is when the current value was last calculated or set.
- **Text sections** are rich text: the values contain HTML.
- **Missing dates or status:** the org saves a plan or objective without dates or `Status`; for an objective, the plan page then shows an invalid date. Show those values as "not set"; never guess them.
- **Owners:** `Owner.Name` on a plan or objective comes back empty, so do not select it. `ObjectiveOwner`, `CreatedBy` and `LastModifiedBy` come back empty when the user is one the partner can't see, usually a vendor user: say "someone at the vendor", not who.
- **Linked records:** the kind of record (Opportunity, Case, …) is the `type` in `ReferenceRecord`'s `attributes`. Do not select `ReferenceRecord.Type`: for an opportunity that is the opportunity's own Type field. A row whose `ReferenceRecord` comes back empty links a record the partner can't see, such as a vendor-owned opportunity: count those ("and 3 records you can't see") and never show their Ids. `ManuallyUnlinked` rows don't count; leave them out unless the partner asks.

Choose the presentation from the question.

## View

**Plans** on the chosen accounts:

```
soqlQuery(q: "SELECT Id, Name, Status, StartDate, EndDate, AccountId, Account.Name, LastModifiedDate FROM AccountPlan WHERE AccountId IN ('<accountId>', …) AND RecordType.DeveloperName = 'AccountPlans_JointBusinessPlans' ORDER BY StartDate DESC NULLS LAST LIMIT 20")
```

No rows: say there is no joint business plan for their account yet, or none shared with them, and suggest asking the channel manager. Do not describe a plan you have not read.

**One plan**, with its objectives and their measures:

```
soqlQuery(q: "SELECT Id, Name, Status, StartDate, EndDate, GoToMarketStrategy, EnablementOverview, EnablementGoal, ChannelMarketingOverview, ChannelMarketingGoal, Risk, RiskMitigation, LastModifiedDate, <custom fields> FROM AccountPlan WHERE Id = '<planId>' LIMIT 1")
soqlQuery(q: "SELECT Id, Name, Status, StartDate, EndDate, Description, ObjectiveOwner.Name, IsObjMeasRelaAutolnkEnab, <custom fields>, (SELECT Id, Name, ValueType, TargetCurrencyValue, FORMAT(TargetCurrencyValue) targetText, CurrentCurrencyValue, FORMAT(CurrentCurrencyValue) currentText, TargetNumberValue, CurrentNumberValue, TargetPercentValue, CurrentPercentValue, CurrentValueTimestamp, AccountPlanObjMeasCalcDefId, <custom fields> FROM AccountPlanObjectiveMeasures LIMIT 20) FROM AccountPlanObjective WHERE AccountPlanId = '<planId>' ORDER BY StartDate LIMIT 50")
```

`targetText` and `currentText` show currency values in their currency (`../schema.md` § Currency). Add `CurrencyIsoCode` to the measures subquery only if the field list has it.

**Records linked to a measure:**

```
soqlQuery(q: "SELECT Id, ReferenceRecordId, ReferenceRecord.Name, LinkStatus, CreatedDate, LastModifiedDate, LastModifiedBy.Name FROM AccountPlanObjMeasRela WHERE AccountPlanObjectiveMeasureId = '<measureId>' ORDER BY LastModifiedDate DESC LIMIT 50")
```

Fifty rows: there may be more. Say so, and count them with `SELECT LinkStatus, COUNT(Id) n FROM AccountPlanObjMeasRela WHERE AccountPlanObjectiveMeasureId = '<measureId>' GROUP BY LinkStatus LIMIT 5`.

## Explain a measure

For an automatic measure the partner asks about, or before explaining its numbers, read its calculation and conditions:

```
soqlQuery(q: "SELECT MasterLabel, TargetObject, TargetField, RollupType FROM AccountPlanObjMeasCalcDef WHERE Id = '<AccountPlanObjMeasCalcDefId>' LIMIT 1")
soqlQuery(q: "SELECT FieldName, Operation, Value FROM AccountPlanObjMeasCalcCond WHERE AccountPlanObjMeasCalcDefId = '<AccountPlanObjMeasCalcDefId>' LIMIT 20")
```

Explain it in plain words from these and the objective's dates and auto-link switch, e.g. "adds up the amount of open opportunities, last changed between `<start date>` and `<end date>`, that someone at your company can see". All conditions must match. When the explanation and the measure's name disagree, say so plainly; the channel manager can change the calculation.

## Explain the numbers

The usual question is "the plan says $250k but we've done $400k". Go record by record.

1. Read the measure (§ View), its calculation (§ Explain a measure) and its linked records.
2. Find the candidates: the records the partner has in mind, found by name (`../records.md` § Finding records), and the other records of the calculation's `TargetObject` they can see that match its conditions: query that object with the conditions as the filter. For opportunities: `SELECT Id, Name, StageName, Amount, IsClosed, IsWon, CloseDate, LastModifiedDate, Account.Name FROM Opportunity WHERE <conditions> ORDER BY LastModifiedDate DESC LIMIT 50`. The org returns only what the partner can see, which is close to what auto-link counts: records someone at the partner's company can read.
3. Tell the partner if a record is manually linked, automatically linked, manually unlinked, or automatically unlinked. For each candidate, say whether it is:
   - **linked**, and how (`AutoLinked` or `ManuallyLinked`);
   - **excluded**, with the reason: last modified outside the objective's dates; doesn't match a condition (name it); `ManuallyUnlinked`, and by whom if `LastModifiedBy` is visible; the measure is at 2,500 links; the objective has auto-link off, spans more than 90 days, or is missing a date;
   - **not linked yet:** it qualifies but changed after the last nightly run (`LastModifiedDate` after `CurrentValueTimestamp`).
4. **Records the partner can't see:** linked rows with an empty `ReferenceRecord` count toward the value too. When there are some, the records they can see won't add up to the current value. Say that plainly, with the count.
5. End with what the partner can do: link a record manually (§ Link and unlink), fix the record so it qualifies, or ask the channel manager to change the conditions or the objective's dates.

## Pace and forecast

"Behind target" alone is not enough. For each measure with a target, on an objective with dates:

- progress against time: the share of the target reached against the share of the period gone, e.g. "40% of target with 70% of the period gone";
- the projected end value at the current run rate;
- what is needed per week or month from now to hit the target;
- **pipeline coverage**, for measures whose calculation adds up opportunities (`TargetObject` is `Opportunity`): the partner's open opportunities that the measure doesn't count yet and that could close the gap, unweighted, and how much of the gap they cover. Use the candidate query in § Explain the numbers. Say which basis the number uses, since a measure counts only what its conditions match and what the partner's company can read.

Keep the method visible ("at your current pace…"). A projection is an estimate, not a fact. With no dates or no target, say what is missing instead of projecting.

## Is the target realistic?

When the partner reviews a new or changed plan, help them reason about it. Do not simply accept the numbers, and do not simply argue against them.

**Evidence the partner can read:**

- **Past attainment:** the same measures on earlier plans (§ Learn from past plans), final current value against target.
- **History:** closed-won opportunities by quarter, among those the partner can see: `SELECT CALENDAR_YEAR(CloseDate) y, CALENDAR_QUARTER(CloseDate) q, SUM(Amount) total, COUNT(Id) n FROM Opportunity WHERE IsWon = true GROUP BY CALENDAR_YEAR(CloseDate), CALENDAR_QUARTER(CloseDate) ORDER BY CALENDAR_YEAR(CloseDate), CALENDAR_QUARTER(CloseDate) LIMIT 20`. To count only deals their company owns, add `Owner.AccountId IN (<accounts>)`. Say which basis the numbers use. If the aggregate fails, sum the rows of `SELECT Amount, CloseDate FROM Opportunity WHERE IsWon = true ORDER BY CloseDate DESC LIMIT 200` instead.
- **Pipeline coverage:** from § Pace and forecast.
- **Capacity**: enablement completion against the enablement goal, `SELECT EnablementProgram.Name, TotalEnrolledCount, TotalCompletedCount, TotalBehindCount FROM EnablementPgmAccountSummary WHERE AccountId = '<chosen accountId>' LIMIT 20`.
- **Funds:** MDF left against the channel marketing goal, from the MDF card.

**Verdict:** compare the target with the evidence and say plainly what it takes, with the numbers, e.g. "this target needs about 2.3× your best quarter, and your open pipeline covers 0.6× the gap". Say what would make it achievable. Name what the partner's data can't show: vendor-owned records, the vendor's own targets, market changes.

**Options:** accept; counter-propose a number with the reasoning; or accept with conditions ("we can commit to $X with $Y MDF, two co-sell sessions and lead sharing in segment Z"). Also offer a change of scope: other dates, splitting an objective, or a different measure, which only the channel manager can create.

**Draft the response** for the partner to send: the evidence first, then the proposal, then the asks, in a collaborative tone. The skill has no messaging tool.

## Commitments

A target, an objective's dates, and removing an objective or its scope are commitments on a joint plan. Even with edit rights, do not change one on the partner's say-so alone. By default, draft the proposal for the channel manager (§ Is the target realistic?); this needs no edit rights (§ Access). Write it only when the partner says the channel manager has agreed, and say so in the confirmation and the saved summary, e.g. "Target 300,000 → 250,000, agreed with your channel manager".

Progress on manual measures, links, unlinks and the partner's own text sections are direct writes, confirmed as usual.

## Is it a good plan?

For "is this a good plan?" or "what's missing?", check:

- All seven text sections are filled in, and each goal is specific, not "grow the business".
- Every goal has a measure that tracks it: an enablement goal needs an enablement measure, a channel marketing goal an MDF or campaign measure.
- Every objective has both dates, within the plan's dates, and an owner. Objectives with auto-link on span 90 days or less.
- Every measure has a target. A manual measure whose `CurrentValueTimestamp` is more than about 30 days old is stale.
- No objective is past its end date and still open (read the `Status` values from `../schema.md`).
- Every risk has a mitigation.
- With past plans: where this plan departs from the usual pattern (§ Learn from past plans), such as a recurring objective missing, an unusual cadence, a target far above the trend, or a section much thinner than usual. Ask whether that is intended rather than calling it wrong.

Report the gaps in priority order, each with a suggested fix and who can make it: the partner, or the channel manager.

## What changed

Before a check-in or QBR, the partner may ask what changed: a new objective, a raised target, an unlinked deal. Offer it; it is not part of every view.

- **Since when:** chats keep no state, and `LastLoginDate` is the current sign-in. Ask "since when? Your last review?" and default to 30 days.
- **Compare against that date**, with `CreatedDate`, `LastModifiedDate` and `LastModifiedBy.Name` on the plan, objectives and measures (add them to the § View queries), and on links with § View, linked records, filtered by `LastModifiedDate >= <date>`:
  - new or changed objectives and measures;
  - measure values that moved (`CurrentValueTimestamp`);
  - links created or unlinked;
  - text sections that changed.
- **Before and after values** come only from field history, where the vendor tracks the field: `SELECT Field, OldValue, NewValue, CreatedDate, CreatedBy.Name FROM AccountPlanHistory WHERE AccountPlanId = '<planId>' AND CreatedDate >= <date> ORDER BY CreatedDate DESC LIMIT 50`, and `AccountPlanObjectiveMeasureHistory` with `AccountPlanObjectiveMeasureId`. Rows with `Field = 'created'` only mark the creation. Without history, say *what* changed, not from what.
- **Who:** say whether the partner's company or the vendor made each change. A target the channel manager raised is a conversation to have (§ Is the target realistic?).

## Learn from past plans

A partner account usually has a series of plans: FY26, FY27, FY28. They show how this vendor and partner organise their work. Learn from them in each chat that needs them, instead of inventing a structure.

**Read** the plans on the chosen account, any status, oldest first:

```
soqlQuery(q: "SELECT Id, Name, Status, StartDate, EndDate, LastModifiedBy.Name FROM AccountPlan WHERE AccountId = '<chosen accountId>' AND RecordType.DeveloperName = 'AccountPlans_JointBusinessPlans' ORDER BY StartDate ASC NULLS LAST LIMIT 10")
```

For the last one or two, also read their objectives and measures (§ View, one plan). Only the partner's own accounts.

**Infer**, from the data, never as the vendor's rule:

- **Cadence and calendar:** annual, half-year or quarterly plans, and the fiscal year's start month, from the plans' dates.
- **Naming:** the plan and objective name patterns, e.g. "<Partner> FY27 JBP", "Q1 Pipeline".
- **Structure:** which objectives recur, how they are split (one per quarter fits the 90-day auto-link limit), which measures each has and which have auto-link on.
- **Who does what:** which objectives and sections the channel manager owns and which the partner owns, from `ObjectiveOwner` and last-modified users where visible.
- **Targets over time:** each recurring measure's target and final value per period: growth and attainment.
- **Status lifecycle:** which `Status` values past plans and objectives end in, using the picklist values from `../schema.md` rather than assuming them.
- **Section style:** how long and specific the text sections usually are.

**Use it:**

- **Creating a plan:** § Create a plan.
- **Reviewing a plan:** flag departures from the pattern (§ Is it a good plan?).
- **Pushback:** past plans are the main evidence for § Is the target realistic?
- **Year on year:** "how did we do against last year's plan?" compares the same measures across periods.
- **Text sections:** use earlier sections as context when drafting. Never copy them across without the partner reviewing the exact text, and don't present last year's risks as this year's without asking.

Do not put plan contents in a saved schema (`../schema.md` § Saved schema): it is org data, and saved schemas hold setup only.

**No past plans:** say so, and use § Is it a good plan? as the guide.

## QBR pack

For a quarterly business review, bring the plan together with the other cards:

- **Progress** per objective (§ Pace and forecast).
- **Wins:** closed and linked deals.
- **Misses, with reasons** (§ Explain the numbers).
- **Funds:** MDF used and left against the channel marketing goal (MDF card).
- **Enablement** against the enablement goal.
- **Plan gaps** (§ Is it a good plan?).
- **The partner's asks** (§ Is the target realistic?).
- **Likely channel manager questions,** with suggested answers.

Use whatever format the partner asks for.

## Next steps

End analysis with concrete next steps through the existing cards, each proposed and confirmed as usual: register these deals (deals card), request MDF for the campaign behind an objective (MDF card), link these opportunities to a measure, update a manual measure, draft the risk mitigation text.

## Research

Account and market context often comes from outside the vendor's org: the end customers on linked and open opportunities, the segment or region in the go-to-market strategy, the vendor's public priorities, the partner's own public profile. **Offer** research when it would help; do not do it unasked.

- **Web search,** where it is turned on.
- **The partner's own connectors,** such as their CRM or files. These help most in § Explain the numbers, to compare the vendor's numbers with the partner's own records.
- **Neither:** say what research would help and let the partner paste what they find.

Follow SKILL.md § Rules that always apply on outside tools.

## Create a plan

Read past plans first (§ Learn from past plans), and check create rights for a plan in the same turn (§ Access). Propose the next period's plan in the same shape: the next name in the pattern, dates that follow the cadence, and the recurring objectives with their usual measures. Carry forward objectives that ended unfinished, and say which. Suggest targets from history (the last target, its attainment and the growth), labelled as suggestions: targets are agreed with the channel manager (§ Commitments), and measures can't be created from here, so say the channel manager adds them. Then ask only for what differs. If the partner can't create plans (§ Access), make the same proposal as a draft for the channel manager instead, with no confirmation and no write. With no past plans, ask for `Name`, then the required fields, then offer the dates, `Status` and text sections, for the draft too.

Show the whole proposal before any write, and create only what the partner confirms. Follow `../records.md` § Create. The plan body always has `RecordTypeId` (the `AccountPlans_JointBusinessPlans` record type) and `AccountId` (the account chosen in § Which account and which plan). Create the confirmed objectives after the plan, each as in § Create an objective.

## Create an objective

Check create rights for an objective first (§ Access). Follow `../records.md` § Create, with `AccountPlanId` set to the chosen plan. Ask for `Name`, `StartDate`, `EndDate` and `Status`, then offer `Description` and the custom fields. Auto-link starts off. The org does not require the dates or `Status`, but the objective form on the plan page needs the dates, so treat all three as required.

**Status:** take the picklist values for `Status` (`../schema.md` § Lookups) and ask for it with the dates. Suggest the default value (`IsDefaultValue`), or the value for Drafted (§ Lifecycle) if none is the default; if neither fits, list the values and ask. The confirmation always has a Status row. If the picklist has no values, `Status` can't be set: show it as not set in the confirmation, say the channel manager can ask their admin to add objective statuses, and leave it out of the write. Never guess a value.

The org saves any dates it is sent, including none, so check them before proposing. Do not create or update an objective when:

- either date is missing or being cleared. Ask for it, even when the partner says to skip it;
- the picklist has values and no `Status` is chosen, or it is being cleared. If the partner says to skip it, use the suggested value and say so;
- the start date is after the end date;
- either date is outside the plan's dates. If the plan is missing a date, check against the one it has;
- auto-link is on and the dates are more than 90 days apart. The nightly auto-link skips such objectives.

## Update a measure

A measure has no fields of its own to change except its values. An objective has no values: when the partner names an objective, use its measure, and ask which if there are several.

Write values through `TargetValue` and `CurrentValue`, the number as a string, e.g. `{"CurrentValue": "12"}`. The org stores it in the typed field for the measure's `ValueType`. Never write the typed fields: the org rejects them with `INVALID_FIELD_FOR_INSERT_UPDATE`.

- **Target:** a commitment (§ Commitments).
- **Current value, manual measure:** write `CurrentValue`.
- **Current value, automatic measure:** do not propose it. Say linked records drive it, and offer to link or unlink records instead. The org rejects the write with `INVALID_INPUT`.
- "We hit 80%": ask whether 80 is the value, or 80% of the target.

Propose as Current → New in the measure's own units. After the write, re-read the measure and report what the org saved.

## Link and unlink

Linked records drive only an automatic measure's current value. A manual measure accepts links, but its value stays what was set; say so before linking to one.

**Link** a record to a measure:

1. Find the record (`../records.md` § Finding records). It must be one the partner can see; otherwise the org answers `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY`. It must be a kind of record a measure can count (§ Fields). If it doesn't match the measure's conditions (§ Explain a measure), say so before proposing: a manual link still counts it.
2. Check § View, linked records, for an existing row for that record. If one exists with `ManuallyUnlinked`, relink by updating its `LinkStatus` to `ManuallyLinked`. If one is already linked, say so. A measure takes each record once; a second row fails with `DUPLICATE_VALUE`.
3. Otherwise check create rights for a link (§ Access), then create the link:

```
createSobjectRecord(sobject-name: "AccountPlanObjMeasRela", body: {"AccountPlanObjectiveMeasureId": "<measureId>", "ReferenceRecordId": "<recordId>", "LinkStatus": "ManuallyLinked"})
```

**Unlink:** update the row's `LinkStatus` to `ManuallyUnlinked`. Never delete it. An unlinked record no longer counts, and the nightly auto-link does not add it back.

After a link, relink or unlink, re-read the measure and report its current value. The org recalculates in the background, so the value can take a few minutes to change; say so if it hasn't changed yet.

## Update a plan or objective

Follow `../records.md` § Update. Never change `AccountId`, `RecordTypeId`, `AccountPlanId` or `IsObjMeasRelaAutolnkEnab`.

- **Dates:** a commitment (§ Commitments). The end date must be after the start date. For a plan the org rejects it with `INVALID_INPUT` on `EndDate`; for an objective it does not, so apply § Create an objective.
- **Text sections** are rich text, and the org stores exactly what is sent. Write HTML so the paragraphs show on the portal: each paragraph in `<p>…</p>`, with `&`, `<` and `>` in the partner's words escaped. To **add to** a section, read its current HTML, append the new `<p>` paragraphs, and write the whole field back. To **replace** it, write only the new paragraphs. Ask which, unless it is clear.
- **Researched or drafted text:** propose the exact text for the partner to review before writing it.
