# Records

This file is the single source for finding, creating and changing records of any object. Domain cards in `domains/` say which object and fields to use and add their own rules; they refer here for the mechanics. The examples use `Lead`; replace it with the domain's object.

## Finding records

Escape the partner's search term before using it in a query: `\` → `\\`, `'` → `\'`, and inside `LIKE` also `%` → `\%`, `_` → `\_`.

```
soqlQuery(q: "SELECT Id, Name, Company, Status, LastModifiedDate FROM Lead USING SCOPE mine WHERE Company LIKE '%<term>%' OR Name LIKE '%<term>%' ORDER BY LastModifiedDate DESC LIMIT 10")
```

- "Mine" is `USING SCOPE mine`.
- No term: drop the `WHERE` and show the ten most recent.
- No match: retry once without `USING SCOPE mine` and add `Owner.Name`. Say when a match is owned by someone else. If there is still no match, say no matching records are visible to them, not that none exist.
- Ten results: there may be more. Ask them to narrow the search.
- Several matches for a change: list them and ask which. Never pick one.

### Filtering by status

When the partner names a status, or a word for a group of statuses such as "open" or "closed", the list shows only records in it. No status named means no status filter.

1. **Map the words to values.** Get the object's status values (`schema.md`: Lead statuses for `Lead`, otherwise picklist values for the status field the domain card names). A word that matches one label is that value. A group word uses the domain card's definition; if the card has none, list the statuses and ask. A synonym counts only if exactly one value fits; the domain card may list the usual ones. If none fits or several might, list the statuses and ask; never fall back to showing everything.
2. **Filter in the query,** not in the reply: add `AND Status IN ('<value>', …)` with the values (`ApiName` for Lead statuses, `Value` for picklists), not the labels. Filtering after `LIMIT` would miss records.
3. **Say what the list covers** in the first line, by label: "<Group or status> <records> (<labels>):". If nothing matches, say no records with those statuses are visible to them.

## Edit rights

```
soqlQuery(q: "SELECT Id, UserRecordAccess.HasEditAccess FROM Lead WHERE Id = '<id>'")
```

If it is `false`, say the record is read-only for them and stop. It does not detect approval locks; the write reports those.

## Create rights

Whether their user can create this kind of record at all. There is no record to check yet, so ask about one field of the object: `IsCreatable` is `true` only when their user can create the object and set that field. Use the object and field the domain card names, and keep the result for the chat.

```
soqlQuery(q: "SELECT IsCreatable FROM EntityParticle WHERE EntityDefinition.QualifiedApiName = 'Lead' AND QualifiedApiName = 'LastName'")
```

- `false`: their user can't create this kind of record. Say so, give the domain card's access message, and do not ask for values or propose the create.
- `true`, no row, or an error: go on. The write can still be refused, for example by field-level security or a validation rule; § Write errors handles that.

The field must be one the partner can always set when they can create the record, such as a required name field. A compound name (`Name` on Lead) or an auto-number name is always `false`; never use one.

## Create

1. If the domain card names an object and field for § Create rights, check it first, before asking for any values.
2. Ask for the values as in `design.md` § Asking for details, and wait for the partner's answers. Offer picklist values as choices. Never invent a value: "create a request" with no details means ask, not fill in. Use sample values only when the partner asks for them, and mark them as samples in the confirmation. Expand amounts ("$150k" → 150,000) without changing the currency.
3. Confirm with a table of every field to be written, headed `[alias] <action> in <alias> (<environment>)?` and ending `(yes / edit / cancel)`. On "edit", apply the change and show the whole table again, not only the changed row, and wait for a new yes. Every edit needs its own yes.
4. On yes, fetch the Ids the write needs (`schema.md` § Ids before writes), then call `createSobjectRecord(sobject-name: "<Object>", body: {…})` with the confirmed fields only.
5. Re-read the new record by Id: every field written, plus the fields the domain card says the org fills in. Report it as § Saved summary.

## Update

1. Resolve exactly one record (§ Finding records) and check § Edit rights.
2. Read the current values of the fields being changed, plus `LastModifiedDate`.
3. Map the partner's words to fields by `Label`. If more than one fits, or none, ask. For long text such as `Description`, ask whether to replace the text or add to it, unless that is clear.
4. Propose only the changing fields as Current → New, prefixed with `[alias]` and the environment. Warn when:
   - a status moves backward, or to an `IsConverted` status;
   - a number changes by more than 25%;
   - a number changes by 10× or more. Ask them to retype it in that case.
5. On yes, re-read `LastModifiedDate`. If it changed, someone else edited the record: show the new current values and ask again. If it has changed again at the next check, stop and let the partner decide; do not loop. Otherwise call `updateSobjectRecord(sobject-name: "<Object>", id: "<id>", body: {…})` with only the confirmed fields.
6. Re-read and report Current → Saved, then the record Id and portal link as in § Saved summary. If automation saved a different value, say so.

Keep the previous values. "Undo" proposes them as a new update and needs its own yes.

Several records ("move all my deals to Contacted"): list them with a count, then take them one at a time, each with its own proposal and yes.

## Saved summary

After a create, show what the org saved, not what was sent:

- a table of every written field by label with its saved value, lookups by record name (allocation, campaign, account), and then the fields the org filled in;
- the **Record Id**, at the end of the table, and a **portal link** when the portal URL is known: from `preset.md`, or the portal URL the partner gave in this chat's connect flow. The link is `https://<portal host>/<site>/s/detail/<Id>` (`connections.md` § URL rules gives host and site), e.g. `https://acme.my.site.com/partners/s/detail/<Id>`. If the portal URL is not known, give the Id only and say they can find the record in the portal; do not ask for the URL just for the link. This link form has not yet been checked on a portal;
- a note for any value that differs from what the partner confirmed, e.g. changed by the vendor's automation.

## Write errors

Tell the partner what the error is in plain language. If there is any error code, include it as part of the message you show, for example `INSUFFICIENT_ACCESS_OR_READONLY`. Do not retry with guessed values.

| Code | Meaning |
|---|---|
| `INSUFFICIENT_ACCESS_OR_READONLY`, `INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY` | They cannot create or edit this record or field. If the domain card has an access message, give it |
| A field the partner cannot set: field-level security, or "read-only in the Lightning UI (layout or Dynamic Forms)" | Nothing was saved. Do not drop the field and retry on your own. Say which field the vendor does not let them set, propose the write without it, and wait for a new yes. If the domain card lists that field, the card is wrong; say so |
| `CANNOT_INSERT_UPDATE_ACTIVATE_ENTITY`, "entity type cannot be inserted" or "… updated" | Their user cannot create or edit this kind of record at all. Give the domain card's access message, if it has one |
| `INVALID_TYPE`, "sObject type … is not supported" | Their user cannot see this kind of record at all, on reads too. Give the domain card's access message, if it has one |
| `FUNCTIONALITY_NOT_ENABLED`, "… is not supported for entity type …" | This connection cannot write this kind of record, whatever their permissions. Nothing was saved. Say so, do not retry, and do not propose writes to that kind of record again in the chat |
| `DUPLICATE_VALUE` | A record with the same unique values already exists. Find it and offer to update it instead |
| `INVALID_OR_NULL_FOR_RESTRICTED_PICKLIST` | Not a valid value. Offer the valid ones; that is a new proposal |
| `FIELD_CUSTOM_VALIDATION_EXCEPTION`, `REQUIRED_FIELD_MISSING`, `INVALID_INPUT` with a validation message | The vendor's rule. Show the message, ask for what is missing, and confirm again before retrying |
| `DUPLICATES_DETECTED` | The vendor's duplicate rules matched an existing record. Show what it matched and stop; do not work around it |
| `ENTITY_IS_LOCKED` | The record is in approval. The channel manager can unlock it |
| `UNABLE_TO_LOCK_ROW` | Busy. Nothing was saved. Try again in a minute |
| `401`, `JWT Token is required`, `Invalid token` | Sign-in expired. See `connections.md` § Errors. Nothing was saved |

A field, picklist, status or record type error also means a saved schema may be stale; see `schema.md` § Where the schema comes from.
