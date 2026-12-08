# Opportunities

Partners track their deals as registered Leads (`deals.md`). Most partners see no opportunities: the vendor's opportunities are shared with partners only in some orgs, for example after a deal is converted. This card holds what is specific to opportunities. Lookups are in `../schema.md`; finding records is in `../records.md`; text formatting and reply standards are in `../design.md`.

Supported: **list**, **find**, **status** and **pipeline by stage**, all read-only. Not supported: create, update, delete, close, forecast. Never offer to create an opportunity. Forecasts (`ForecastingItem`) are not on the partner license.

The queries in this card have not yet been run as a portal user.

## Lifecycle

Read-only for partners. An opportunity is the vendor's sales record of a chance to close business. The vendor creates it and moves its stages; the partner never does. It usually arrives from a converted deal (`deals.md` § Lifecycle), or the vendor creates it independently for the same customer. The partner sees only the opportunities the vendor has shared, which is why most see none.

```
Prospecting → Qualification → Needs Analysis → Value Proposition → Negotiation/Review → Closed Won or Closed Lost
```

Stages vary by vendor. Take them from the `StageName` picklist (`../schema.md` § Lookups) and group them by `IsClosed` and `IsWon`, not by name. These are the standard Salesforce stages, to explain the ones the org uses by what they mean:

| Stage (standard) | Means |
|---|---|
| Prospecting | Initial contact or lead |
| Qualification | Qualified by the sales team |
| Needs Analysis | Understanding the customer's needs |
| Value Proposition | Showing how the vendor's solution fits |
| Negotiation/Review | Final discussion before closing |
| Closed Won | Closed successfully |
| Closed Lost | Did not close |

From the partner's side an opportunity is an end-customer deal that can count toward their pipeline in a joint business plan. A pipeline measure with auto-link counts it only if it is on an end-customer account (not the partner's own), is open, was modified within the objective's dates, and the partner's company can see it (`joint-business-plans.md` § How a joint business plan works).

If the partner asks to move a stage, close it or change its amount, say the vendor moves opportunities and offer a message to their channel manager with the change they want.

## What each task needs

| Task | From `../schema.md` |
|---|---|
| Any | Fields, to check for `PartnerAccountId` and `CurrencyIsoCode` |

## None visible

If the query returns no rows, or fails with an access error such as `INVALID_TYPE`, say in one or two sentences that no opportunities are visible to them, that partners track their deals as registered deals, and offer to show those (`deals.md` § Pipeline). This is the usual answer. Do not suggest creating one, and do not call it a permission problem.

## List

"Do I have any opportunities?", "show me my open opportunities":

```
soqlQuery(q: "SELECT Id, Name, Account.Name, StageName, Amount, FORMAT(Amount) amountText, CloseDate FROM Opportunity WHERE IsClosed = false ORDER BY CloseDate LIMIT 10")
```

- If the field list has `PartnerAccountId`, add `AND PartnerAccountId = '<AccountId>'` (`Contact.AccountId` from `../connections.md` § Readiness check). It is often not visible to partners; then leave it out.
- "Open" is `IsClosed = false`, "won" is `IsWon = true`, "lost" is `IsClosed = true AND IsWon = false`. Drop the filter for "all".
- Dates they name use SOQL date literals: "closing this quarter" is `CloseDate = THIS_QUARTER`.
- A named stage filters `StageName`. Map their words to the `StageName` picklist values (`../schema.md` § Lookups); if unclear, list the stages and ask.

Show name, account, stage, amount (`amountText`, `../schema.md` § Currency) and close date.

## Status and pipeline by stage

"What's the status of my opps?":

```
soqlQuery(q: "SELECT StageName, COUNT(Id) n, SUM(Amount) total, FORMAT(SUM(Amount)) totalText FROM Opportunity WHERE IsClosed = false GROUP BY StageName")
```

Add the `PartnerAccountId` filter as in § List. Order the rows by the `StageName` picklist order. Start with the total count and amount. Show amounts in their currency as in `../schema.md` § Currency, which also covers orgs with several currencies.
