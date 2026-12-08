# Marketing funds (MDF)

Marketing Development Funds in Partner Cloud are four standard Channel Management objects. The vendor gives a **budget** (`PartnerMarketingBudget`) and **allocates** part of it to the partner account (`PartnerFundAllocation`). The partner **requests** funds against an allocation for an activity (`PartnerFundRequest`). After the vendor approves the request, the partner **claims** what was spent (`PartnerFundClaim`), and the vendor reimburses it. This card holds what is specific to MDF. Lookups are in `../schema.md`; finding, creating and write errors are in `../records.md`; text formatting and reply standards are in `../design.md`.

Supported: **view the fund position**, **request funds**, **submit a claim**. Not supported: changing budgets or allocations (the vendor owns them), editing, submitting or deleting an existing request or claim, setting a status, approving anything, and uploading proof of performance. For those, point the partner to the portal or their channel manager.

## What each task needs

| Task | From `../schema.md` |
|---|---|
| Any | Objects available, once per chat (§ Access check) |
| View | Nothing more, unless they name a status: picklist values for `Status` of that object |
| Request funds | Fields of `PartnerFundRequest`; picklist values for the fields being set |
| Submit a claim | Fields of `PartnerFundClaim`; picklist values for the fields being set |

## Lifecycle

Funds move from allocation to request to claim. Statuses vary by vendor, so match the org's `Status` values (`../schema.md` § Lookups) to these stages by what they mean; the values below are the standard ones.

| Stage | Status (match the org's by role) | Who moves it | Claude |
|---|---|---|---|
| Allocation | none | Vendor | Read-only. Shows what is left to request (§ View) |
| Request: draft | Draft | Partner (§ Request funds) | Creates it; says they submit it in the portal |
| Request: submitted | Submitted | Partner, in the portal | Can't submit or edit it from here |
| Request: approved or rejected | Approved, Rejected | Channel manager | Shows it. An approved request can be claimed against (§ Submit a claim) |
| Claim: draft and submitted | Draft, Submitted | Partner (§ Submit a claim), then in the portal with proof of performance | Creates it; says they attach proof and submit it in the portal |
| Claim: approved or rejected | Approved, Rejected | Channel manager | Shows it |
| Claim: reimbursed | the org's paid status | Vendor | Read-only |

Never set a status, whatever the partner asks (§ Limits).

## Access check

If `../schema.md` § Capabilities found marketing funds not available, say MDF isn't available to their partner user in this org, give the § Access message and stop. Otherwise run this once per chat, before the first MDF task of any kind, and keep the result for the rest of the chat. Later MDF tasks in the same chat use the kept result and do not run it again. Partners cannot read their own object permissions (`../schema.md` § Portal-user limits), so read access is checked up front and create access is learned from the first create.

1. **Objects.** Run `../schema.md` § Lookups, objects available, for `PartnerMarketingBudget`, `PartnerFundAllocation`, `PartnerFundRequest` and `PartnerFundClaim`.
2. **Read.** For each object it returns, run in one turn:

   ```
   soqlQuery(q: "SELECT Id FROM <Object> LIMIT 1")
   ```

   This checks access, not records. A row means they can read it. No rows also means they can read it: either none exist or none are shared with them, which is not a permission problem; never give the § Access message for it. Only an error (such as `INVALID_TYPE`) means they cannot read it; keep the error.
3. **Result.**

   | Not returned or not readable | What the partner can do | Tell them |
   |---|---|---|
   | Allocation or Request | No MDF tasks | MDF isn't available to them in this org, then the § Access message. Stop |
   | Claim | View and request, not claim | The § Access message, once, when they first ask about claims |
   | Budget | Everything; leave `Budget.Title` out of § View | Nothing |
   | Nothing | Everything | Nothing; do not mention the check |

4. **Create.** Not known until the first create. If it fails with `INSUFFICIENT_ACCESS_OR_READONLY` or another access error (`../records.md` § Write errors), keep that for the chat: do not offer that create again in this chat, and say it once with the § Access message. If they ask again, remind them in one line instead of retrying.

Updating MDF records needs no check; this card never updates them.

**Access message.** Tell the partner in plain words what their user isn't allowed to do, for example "Your partner user doesn't have permission to create fund requests." Then nudge them to contact their vendor's Salesforce admin, who manages partner access to the portal, and give a request to forward that lists only the missing access. With nothing readable, for example:

> Please give my partner user access to Marketing Development Funds in the partner portal: Read on Partner Marketing Budget and Partner Fund Allocation, and Read and Create on Partner Fund Request and Partner Fund Claim.

## Standard fields

The name field of all four objects is `Title`. Every vendor can add required custom fields or change the `Status` values, so confirm against the field list before a write.

| Object | Fields |
|---|---|
| Allocation | `Amount` (allocated), `BudgetId`, `ChannelPartnerId`, `TotalApprovedFrs` (approved requests), `TotalApprovedFcs` (approved claims), `TotalReimbursedFcs` (reimbursed claims) |
| Request | `AllocationId`, `BudgetId`, `ChannelPartnerId`, `CampaignId`, `RequestedAmount`, `Amount` (approved amount), `Status` (Draft, Submitted, Approved, Rejected) |
| Claim | `RequestId`, `AllocationId`, `BudgetId`, `ChannelPartnerId`, `Amount`, `Status` |

The `Total…` fields are rollups the org calculates. Never send them.

Partners cannot set some fields on create; the vendor or the org sets them:

| Object | Never send | Why |
|---|---|---|
| Request | `BudgetId`, `Status`, `Amount` | `BudgetId` is read-only on the layout; `Status` is blocked by field-level security; `Amount` is set on approval |
| Claim | `AllocationId`, `BudgetId`, `ChannelPartnerId`, `Status` | Blocked by field-level security; the org fills in the allocation, budget and channel partner from the request |

A new request or claim gets the org's default status, usually Draft, and the partner submits it in the portal.

## Field metadata

Before any create, get the object's real fields: run `../schema.md` § Lookups → **Fields** (the `FieldDefinition` query) for `PartnerFundRequest` or `PartnerFundClaim`, and the picklist query for any field you set. Set only fields the metadata returns **and** the partner may set — § Standard fields names the never-send field per object (`AllocationId` and `ChannelPartnerId`, for instance, are sent on a request but filled in by the org on a claim). Never invent a field or ask the partner for one that isn't in the returned metadata; if a value the partner must provide has no matching field, stop and ask them to check with their admin rather than guessing a field name.

## View

Answer only what the partner asked. Run only the queries that answer needs, and show no extra lists about the other objects. Ask the user about any related next action that they might want to do. Or ask if they want to complete any task related to other MDF requests.

| They ask about | Run | Show |
|---|---|---|
| Their allocations, how much MDF is left, one allocation | Allocations, Pending | § Allocation table |
| Their fund requests, or one request | Requests | Requests |
| Their claims, or one claim | Claims | Claims |
| Their MDF in general ("show my MDF", "where do I stand") | All four | § Allocation table, then open requests and claims |

For one named allocation, request or claim, add `AND Title LIKE '%<term>%'` to that query, escaped as in `../records.md` § Finding records, and show only that record. When they name a status ("open claims", "reimbursed claims", "approved requests"), filter the Requests or Claims query as in `../records.md` § Filtering by status, with these groups:

| Word | Requests | Claims |
|---|---|---|
| Open, pending, in progress | Not yet decided: Draft, Submitted | Not yet paid: Draft, Submitted, Approved |
| Closed, done | Approved, Rejected | Paid (or the vendor's paid status), Rejected |

A request is done once decided; a claim is done once paid or rejected. Vendor-added statuses join the group their label means; if unclear, ask. "Reimbursed" and "paid" mean the claim's paid status; if the org has no paid claim value, or several might be, ask which status means paid. Example first line: "Open claims (Draft, Submitted, Approved):".

`<AccountId>` is the partner account from `../connections.md` § Readiness check; allocations, requests and claims are filed for it in `ChannelPartnerId`. Run the chosen queries together:

```
Allocations: soqlQuery(q: "SELECT Id, Title, Amount, FORMAT(Amount) amountText, BudgetId, Budget.Title, TotalApprovedFrs, TotalApprovedFcs, TotalReimbursedFcs FROM PartnerFundAllocation WHERE ChannelPartnerId = '<AccountId>'")
Pending:     soqlQuery(q: "SELECT AllocationId, SUM(RequestedAmount) pending, FORMAT(SUM(RequestedAmount)) pendingText FROM PartnerFundRequest WHERE ChannelPartnerId = '<AccountId>' AND Status IN ('Draft', 'Submitted') GROUP BY AllocationId")
Requests:    soqlQuery(q: "SELECT Id, Title, RequestedAmount, FORMAT(RequestedAmount) requestedText, Amount, FORMAT(Amount) amountText, Status, Allocation.Title, CreatedDate FROM PartnerFundRequest WHERE ChannelPartnerId = '<AccountId>' ORDER BY CreatedDate DESC LIMIT 20")
Claims:      soqlQuery(q: "SELECT Id, Title, Amount, FORMAT(Amount) amountText, Status, Request.Title, CreatedDate FROM PartnerFundClaim WHERE ChannelPartnerId = '<AccountId>' ORDER BY CreatedDate DESC LIMIT 20")
```

The `…Text` columns give the currency of each amount (`../schema.md` § Currency). The allocation's rollups (`TotalApprovedFrs`, `TotalApprovedFcs`, `TotalReimbursedFcs`) and Available are in the allocation's currency: show them with the symbol from its `amountText`. Do not run another query to find the currency. If the field lists have `CurrencyIsoCode`, add it to each query and to Pending's grouping, as in `../schema.md` § Currency. Pending feeds only the Available column; do not list the requests behind it. If a query returns nothing, retry it once without the `ChannelPartnerId` filter; sharing limits it to what the partner can see. If there is still nothing, say so as in `../records.md` § Finding records.

**Allocation table.** Start with one sentence: the total available to request, across the allocations shown (one total per currency if they differ). Then one row per allocation:

| Column | Value |
|---|---|
| Allocation | `Title`, and the budget's title |
| Allocated | `Amount` |
| Approved Requests | `TotalApprovedFrs` |
| Pending Requests | Pending's sum for the allocation, or 0 |
| Approved Claims | `TotalApprovedFcs` |
| Reimbursed | `TotalReimbursedFcs` |
| Available to Request | Allocated − approved requests − pending requests |

**Requests and claims** show title, amount, status, the allocation or request it belongs to, and created date. In the general view, list only open ones, as defined above, filtered in the query.

## Request funds

Follow `../records.md` § Create for `PartnerFundRequest`. In addition, follow § Field metadata first.

1. **Allocation.** Use the one the partner names. If several have money available and they did not name one, list them with the available amount and ask. If no allocation is visible, or none has money available, say so and stop: funds are allocated by the vendor, so they ask their channel manager. This is not a permission problem.
2. **Values.** Ask for the title, the requested amount and every other required field, such as dates, activity or description, and wait for the answers. Never make them up (`../records.md` § Create step 1).
3. **Campaign.** If the field list has `CampaignId`, it is a lookup: offer the campaigns the partner can see, by name. Run the query before asking, and say none are visible only after it returns no rows; a query error is an error, not "none". The campaign is optional unless the field list makes it required. Query:

   ```
   soqlQuery(q: "SELECT Id, Name, Status, StartDate, EndDate FROM Campaign ORDER BY StartDate DESC NULLS LAST LIMIT 20")
   ```

   If the partner names a campaign, add `WHERE Name LIKE '%<term>%'`, escaped as in `../records.md` § Finding records. Twenty results: there may be more; ask them to narrow it by name.
4. **Over the limit.** If the amount is more than the allocation's available amount, warn that the vendor may reject it. Do not block.
5. **Confirm.** The table lists Allocation and Requested Amount first, then every other field to be written, the campaign by name. Stop and wait for yes. On "edit", show the whole table again (`../records.md` § Create step 2).
6. **Create body:** `Title`, `AllocationId`, `RequestedAmount`, `ChannelPartnerId` (the partner account) if the field list has it, and the other confirmed fields. Never send the request's never-send fields (§ Standard fields).
7. **Saved summary** (`../records.md` § Saved summary). Re-read with the written fields and those the org fills in (leave out `Budget.Title` if the budget isn't readable, § Access check):

   ```
   soqlQuery(q: "SELECT Id, Title, Allocation.Title, RequestedAmount, FORMAT(RequestedAmount) requestedText, Campaign.Name, Status, Budget.Title, <other written fields> FROM PartnerFundRequest WHERE Id = '<id>'")
   ```

   Show Title, Allocation, Requested Amount, Campaign (if set), every other written field, then Status and Budget, then the record Id and portal link. Say it is saved with that status, and that they submit it to the channel manager in the portal.

## Submit a claim

Follow `../records.md` § Create for `PartnerFundClaim`. In addition, follow § Field metadata first.

1. **Request.** Claims go against an approved request. List the partner's requests with status Approved and ask which one, unless they named it. If none is approved, or none is visible, say so and stop; this is not a permission problem.
2. **Values.** Ask for the title, the claim amount and every other required field, and wait for the answers. Never make them up (`../records.md` § Create step 1).
3. **Over the limit.** If the amount is more than the request's approved `Amount` minus earlier claims on it, warn. Do not block.
4. **Confirm.** The table lists Request and Amount first, then every other field to be written. Stop and wait for yes. On "edit", show the whole table again (`../records.md` § Create step 2).
5. **Create body:** only `Title`, `RequestId`, `Amount` and the confirmed custom fields. Never send the claim's never-send fields (§ Standard fields).
6. **Saved summary** (`../records.md` § Saved summary). Re-read (leave out `Budget.Title` if the budget isn't readable):

   ```
   soqlQuery(q: "SELECT Id, Title, Request.Title, Amount, FORMAT(Amount) amountText, Status, Allocation.Title, Budget.Title, <other written fields> FROM PartnerFundClaim WHERE Id = '<id>'")
   ```

   Show Title, Request, Amount, every other written field, then Status and the Allocation and Budget the org filled in from the request, then the record Id and portal link. Tell the partner to attach proof of performance (receipts, photos) to the claim in the portal; it cannot be uploaded from here.

## Limits

- Never set a status, and never update an existing request or claim. To change or withdraw one, the partner uses the portal or asks the channel manager.
- One request or claim per confirmation.
