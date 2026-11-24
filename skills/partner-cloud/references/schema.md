# Schema

This file is the single source for learning which features the partner has in a vendor's org (§ Capabilities) and how the org stores a business object: record types, statuses, fields and picklist values. Each domain card in `domains/` says which object it uses and which of these lookups it needs. Do not repeat these rules in a domain card.

## Where the schema comes from

1. **Saved schema.** If `orgs/<alias>.json` exists in this skill's `references` folder and has an entry for the object, use it. The vendor saved it for their partners.
2. **Live lookup.** Otherwise run § Lookups for the parts the task needs, once per chat, and keep the results for the rest of the chat.

Only look up what the task needs. Finding and viewing records needs no lookups. Each domain card lists what each task needs.

A saved schema holds names, never Ids. Before a write, fetch the one Id the write needs (§ Ids before writes). If a write fails because of a field, picklist value, status or record type, stop using the saved schema for the rest of the chat: run the live lookups and tell the partner their vendor's saved setup is out of date.

## Portal-user limits

The partner signs in as a portal user:

- `getObjectSchema` and `getUserInfo` fail with `FUNCTIONALITY_NOT_ENABLED`. Do not call them. Use the SOQL lookups below.
- `UserEntityAccess` and `UserFieldAccess` need View Setup. Do not query them. `ObjectPermissions`, `PermissionSetAssignment` and `EntityDefinition.RunningUserEntityAccess` fail too. For whether they can create a kind of record, use `records.md` § Create rights.
- `FieldDefinition` and `PicklistValueInfo` queries need exactly one `EntityDefinition.QualifiedApiName = '<Object>'` filter each. Do not put `OR` between objects.

## Capabilities

Vendors license Partner Cloud differently, and many features need more than the base partner licence. Joint business plans, for example, need Account Plans for the partner's user. A portal user cannot read licences, editions or org settings, so check by object: a feature is available to this partner when they can read its key object.

| Capability | Key object | Domain card |
|---|---|---|
| Deals | `Lead` | `domains/deals.md` |
| Marketing funds | `PartnerFundAllocation` | `domains/mdf.md` |
| Joint business plans | `AccountPlan` | `domains/joint-business-plans.md` |

Add a row for a feature a vendor or partner can lack, unless its card already handles that in its first query (accounts and opportunities would). Run the check once per chat, right after `connections.md` § Readiness check, with one query per row, all in one turn (unverified):

```
soqlQuery(q: "SELECT Id FROM <Key object> LIMIT 1")
```

- **A row or no rows:** available. No rows only means nothing is shared with them yet.
- **An error** (`INVALID_TYPE`, "sObject type … is not supported"): not available to this partner. The org doesn't have the feature, or their user has no access; the partner can't tell which, and neither can Claude.

Keep the result for the chat. It is per user, so never put it in a saved schema. In the readiness report, add one line naming what they can work with, e.g. "You can work with deals and marketing funds here." Name an unavailable capability only when the partner asks for it. Then read only the first step of its card's access check, which handles this case: give the message it names and stop, without running any of the card's queries. If the card has no such step, say it isn't available to their partner user in this org and suggest asking their channel manager. When a capability is available, the card's own access checks (record types, other objects, create rights) still apply.

## Lookups

All of these have been run as a portal user on `Lead`; record types and fields also on the joint business plan objects. For another object, replace `Lead` and mark the query unverified until it has been run.

**Objects available.** Whether the org has an object and the partner can see it (unverified):

```
soqlQuery(q: "SELECT QualifiedApiName, Label FROM EntityDefinition WHERE QualifiedApiName IN ('<Object>', '<Object>')")
```

An object missing from the result, or an empty § Fields list for it, means the org does not have it or the partner cannot see it. Do not offer tasks on it.

**Record types and their business processes.** A process limits which status values a record type allows. `BusinessProcess.Name` does not work in the record type query; match `BusinessProcessId` to the process `Id`.

```
soqlQuery(q: "SELECT Id, Name, DeveloperName, BusinessProcessId FROM RecordType WHERE SobjectType = 'Lead' AND IsActive = true")
soqlQuery(q: "SELECT Id, Name FROM BusinessProcess WHERE TableEnumOrId = 'Lead' AND IsActive = true")
```

Never use the `Master` record type. A process's list of allowed values cannot be read with SOQL. If saving a status fails as not valid, that value is not in the record's process: say so and offer the others.

**Lead statuses**, in progress order:

```
soqlQuery(q: "SELECT MasterLabel, ApiName, IsDefault, IsConverted, SortOrder FROM LeadStatus ORDER BY SortOrder")
```

**Fields:**

```
soqlQuery(q: "SELECT QualifiedApiName, Label, DataType, IsNillable, IsCalculated FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName = 'Lead' ORDER BY QualifiedApiName")
```

This is the only way to get field metadata as a portal user (describe tools are unavailable). The same query shape works for any object — replace `'Lead'` with the target object name — but it is verified only on `Lead` and the joint business plan objects (§ Lookups intro); mark it unverified for any other object until it has been run. Don't say the field list is unavailable without running this query first.

- **Custom fields** are the rows whose `QualifiedApiName` ends in `__c`. A field is required to create a record when `IsNillable` is false, `IsCalculated` is false, and it is not a checkbox, `Id`, `OwnerId`, `IsDeleted`, or a created, last-modified or `SystemModstamp` field. Validation rules can require more; the create call reports those.
- **Compound fields:** the list shows `Name` and `Address` but not their parts. `Salutation`, `FirstName`, `LastName`, `Street`, `City`, `State`, `PostalCode` and `Country` can be set even though the list does not show them.
- **Missing fields:** any other field not in the list does not exist in this org. Do not ask for it.
- **Access:** the list is metadata, not permission. Selecting a field the partner cannot read fails the whole query. If a query fails on one field, drop that field and retry once.
- Add `CurrencyIsoCode` to queries only if the list has it.

**Picklist values**, only for a field you are about to set:

```
soqlQuery(q: "SELECT Value, Label, IsDefaultValue FROM PicklistValueInfo WHERE EntityParticle.EntityDefinition.QualifiedApiName = 'Lead' AND EntityParticle.QualifiedApiName = '<Field>'")
```

Do not write it as `EntityParticleId IN (SELECT …)`; that fails with `MALFORMED_QUERY`. `IsDefaultValue` marks the value the vendor set as the default, if any. No rows means the field has no values the partner can set; leave it out of the write.

**Partner's referral codes**, only for a deal registration, when the field list has `ReferralCode`. `<ContactId>` is the partner's contact from `connections.md` § Readiness check:

```
soqlQuery(q: "SELECT ReferralCode, Promotion.LoyaltyProgram.Name, Promotion.DefaultVoucherDefinition.Type, Promotion.DefaultVoucherDefinition.EffectiveDate, Promotion.DefaultVoucherDefinition.ExpirationType, Promotion.DefaultVoucherDefinition.ExpirationDate, Promotion.DefaultVoucherDefinition.ExpirationPeriod, Promotion.DefaultVoucherDefinition.ExpirationPeriodUnit, Promotion.DefaultVoucherDefinition.FaceValue, Promotion.DefaultVoucherDefinition.DiscountPercent FROM LoyaltyProgramMbrPromotion WHERE LoyaltyProgramMember.ContactId = '<ContactId>' AND ReferralCode != null LIMIT 50")
```

Keep a row only when it has a voucher definition, the voucher's `EffectiveDate` is today or earlier, and it has not expired: a fixed-date voucher expires on `ExpirationDate`; a period voucher expires `ExpirationPeriod` days or months (`ExpirationPeriodUnit`) after `EffectiveDate`. `INVALID_TYPE` or `INVALID_FIELD` means the org has no loyalty referral codes or the partner cannot read them; treat it as no codes, not as an error to report.

## Ids before writes

Fetch the record type Id by its `DeveloperName` just before the write. For `Lead` the `DeveloperName` is always `PartnerDealRegistration` (`domains/deals.md` § Record type). For another object, use its saved or chosen `DeveloperName`; replace `Lead` with the object being created, e.g. `AccountPlan`:

```
soqlQuery(q: "SELECT Id, BusinessProcessId FROM RecordType WHERE SobjectType = 'Lead' AND DeveloperName = '<DeveloperName>' AND IsActive = true")
```

No row means the record type was renamed or turned off: run the live record type lookup.

## Saved schema

A vendor can save its org's schema so partners skip the lookups. The file is `references/orgs/<alias>.json`, one per vendor, added in the vendor's own fork. Never add one to the public repo: it shows the vendor's custom field names.

```json
{
  "alias": "acme",
  "savedOn": "2026-10-14",
  "objects": {
    "Lead": {
      "recordType": "PartnerDealRegistration",
      "businessProcess": "Partner Deal Registration",
      "statuses": [
        { "value": "New", "label": "New", "isDefault": true, "isConverted": false }
      ],
      "customFields": [
        { "name": "Deal_Size__c", "label": "Deal Size", "type": "Currency(18, 0)", "required": true }
      ],
      "picklists": {
        "Industry": [ { "value": "Technology", "label": "Technology" } ]
      },
      "missingFields": [ "ReferralCode" ]
    }
  }
}
```

Every key under an object is optional. Look up live whatever is missing.

**To create one**, when someone asks to save their org's setup: run the lookups for every object in `domains/`, build the file, and give it to them as a download. Tell them:

- run this signed in as a partner user, since it records what partners can see;
- in their fork, add it as `skills/partner-cloud/references/orgs/<alias>.json` and publish a new release;
- create it again after changing record types, statuses or custom fields.
