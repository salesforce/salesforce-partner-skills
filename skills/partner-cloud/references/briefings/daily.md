# Daily briefing

The daily briefing is one read-only page, written in the chat rather than as an artifact or widget, that shows the partner where their attention is needed today, so they don't have to open each area to find out. For example, a deal they registered that the channel manager has reviewed, a fund request that was approved, or a joint business plan the vendor updated. This card says what belongs on the page. How to read each area is in that area's card in `../domains/`; lookups are in `../schema.md`; text formatting and reply standards are in `../design.md`.

## What earns a place

An item earns a place for one of two reasons:

- **The channel manager or vendor moved it.** Something only they do has happened to a record of the partner's, such as a deal approved or rejected, a fund request or claim decided, or a plan they changed, and it last changed within the window (§ How far back). A change the org makes by itself, such as a nightly recalculation, is not a move.
- **It waits on the partner.** The flow can't go on until they act, such as an approved fund request to claim against. A move they may make but needn't, such as retracting a deal, doesn't count.

Use each domain card's § Lifecycle to tell the two apart. Cover every domain card whose § Lifecycle has a stage that only the channel manager or vendor moves, or a stage that waits on the partner, except the campaign cards. A feature with no such card is not on the page.

A last-changed date doesn't say who changed a record. Name the channel manager or vendor only as the one who moves the stage the record is in. Count a plan as moved by them only where its card's history read says so.

## How far back

Chats keep no state, so the page can't know what the partner has already seen. It shows where things stand, not what is new.

- **Moved by the channel manager or vendor:** the last 7 days, or since a date the partner names. Say which window you used, and don't ask first.
- **Waiting on the partner:** for as long as it is true, however old.
- **Dates:** a record's last-changed date also moves when the partner edits it. Write "last changed Nov 28, 2026 (3 days ago)", never "approved yesterday", "new" or "since you last looked", unless a card's history read says when the status changed (`../domains/joint-business-plans.md` § What changed).

## The page

One reply. Each item names the record you read, why it is on the page and when it last changed. A record that earns a place for both reasons appears once, as what waits on the partner. Order the items by who holds the next move: what waits on the partner first, then what the channel manager or vendor moved, each most recently changed first. Open with the first item and say why it is first. If there are more than 10 items, show 10 as `../design.md` § Response blueprint says, with at least one from each area that has any.

## Limits

- **Reads only.** If the partner picks an item to act on, start that item's domain card from its beginning, with that card's checks and confirmation.
- **Capability check first.** If `../schema.md` § Capabilities has not run yet in this chat, run it as that section says before reading any area.
- **Read each area as its card does,** with its access check, scope and record type, adding only a date filter and, where the card's read doesn't return it, the last-changed date. What a card says for no access or no records, such as giving the partner a message and stopping, is for its area, not the page: leave that area out without comment (`../schema.md` § Capabilities).
- **Quiet is not failed.** An area they have that could not be read is named as not checked, never shown as nothing to report. Say nothing needs attention only when every area they have was read, and name them.
- **Don't ask first.** Where any card says to ask before reading, such as which account, plan or period (`../domains/joint-business-plans.md` § Which account and which plan, § What changed), cover every one that is the partner's instead, say which one each item belongs to, and state the window. Any question comes last, as the next step.
