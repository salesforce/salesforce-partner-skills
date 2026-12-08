# Accounts

Partners see their own partner account and any accounts the vendor shares with them. This card holds what is specific to accounts. Lookups are in `../schema.md`; finding records is in `../records.md`; text formatting and reply standards are in `../design.md`.

Supported: **list**, **find**, **account overview**, **owner** and **recent activity**, all read-only. Not supported: create, update, delete, reassign. For those, point the partner to the portal or their channel manager.

The queries in this card have not yet been run as a portal user.

## Lifecycle

None for partners: accounts are read-only, and the vendor manages them. The vendor's sales team or admin creates an account; the partner never does. The partner sees only their own partner account and the accounts the vendor has shared.

Salesforce has no standard status on an account, so do not report one. A vendor may add its own fields, such as an active or inactive flag, or a custom customer, prospect or competitor picklist; read them from `../schema.md` § Lookups and show them as the org labels them. `Type` (customer, prospect, competitor, partner, reseller and so on) describes the account, not a stage. `LastActivityDate` shows when an activity was last recorded (§ Recent activity).

If the partner asks to change an account's type, owner or details, say the vendor manages accounts and offer a message to their channel manager with the change they want.

## What each task needs

| Task | From `../schema.md` |
|---|---|
| List, find, owner | Nothing |
| Overview, recent activity | Fields, to check for `LastActivityDate`, `Website`, `Phone` and `CurrencyIsoCode` |

If the first Account query fails with an access error such as `INVALID_TYPE`, accounts are not available to them: say so in one line and offer their deals (`deals.md`).

**Owner visibility.** `Owner.Name` can come back empty for a portal user, usually when the owner is a vendor user they can't see. Show an owner only when it comes back. When it is empty, say the owner isn't visible to them; never guess one.

## List

"What accounts can I see" and "list my accounts" mean every account visible to them, so do not add `USING SCOPE mine` unless they say "accounts I own". Find as in `../records.md` § Finding records:

```
soqlQuery(q: "SELECT Id, Name, Type, Industry, BillingCity, BillingCountry, Owner.Name FROM Account ORDER BY Name LIMIT 10")
```

Show name, type, industry, city and country, and the owner where it came back (§ Owner visibility); if no row has one, leave the column out and say once that owners aren't visible to them. Mark their own partner account (`Contact.AccountId` from `../connections.md` § Readiness check) as "your account".

## Owner

"Who owns the Northwind account?": the § List query with `WHERE Name LIKE '%<term>%'`, escaped as in `../records.md` § Finding records. Answer with `Owner.Name` in one sentence. If it is empty, say the account's owner isn't visible to them and suggest asking their channel manager. If several accounts match, list them with their owners, as in § List.

## Recent activity

"Which of my accounts has the most recent activity?":

```
soqlQuery(q: "SELECT Id, Name, LastActivityDate, LastModifiedDate FROM Account ORDER BY LastActivityDate DESC NULLS LAST LIMIT 5")
```

Show only the accounts with a `LastActivityDate`, newest first. Empty dates sort last, so if the first row's is empty, none has one. In that case, or if the field list has no `LastActivityDate` or the query fails on it, run the query again ordered by `LastModifiedDate DESC` and say the list shows the last change, not the last activity; when the dates were empty, also say no activity is logged on their accounts.

## Overview

"Tell me about Acme Robotics": resolve one account by name (§ Owner), then in one turn:

```
soqlQuery(q: "SELECT Id, Name, Type, Industry, Website, Phone, BillingCity, BillingCountry, Owner.Name, LastActivityDate FROM Account WHERE Id = '<id>'")
soqlQuery(q: "SELECT COUNT(Id) n FROM Opportunity WHERE AccountId = '<id>' AND IsClosed = false")
```

Drop from the first query any field the field list doesn't have. If the Opportunity query fails with an access error, skip that line of the answer (`opportunities.md`). Show the account's details, with the owner only if it came back (§ Owner visibility), then one line with the open opportunities visible to them.
