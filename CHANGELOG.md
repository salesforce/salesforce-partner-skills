# Changelog

Each release of the skill is a `partner-cloud-v<version>.zip` built by `scripts/release.sh`. Versions follow these rules:

- **Major** (1.0.0 → 2.0.0): partners must redo part of their setup, for example re-add connectors. The section says what to do.
- **Minor** (0.3.0 → 0.4.0): something new the skill can do.
- **Patch** (0.3.0 → 0.3.1): fixes and wording.

To update, download the new zip and upload it in Claude under Customize → Skills. Connectors stay as they are unless a major version says otherwise.

## 0.6.0

- When you connect, Claude checks which features you can use in this vendor's portal (deals, marketing funds, joint business plans) and tells you. If you ask for one that isn't available to your partner user, Claude says so and tells you who to ask, instead of failing partway through.
- Claude does not save your vendor's data (deals, funds, plans) to Claude's memory between chats.
- Pipeline: see your registered deals information by status.
- Accounts: list the accounts you can see, get an overview of one, see who owns it and which had recent activity.
- Opportunities: see open opportunities and the pipeline by stage, if your vendor shares any. Most partners have none and track deals as registered deals.
- All of these are read-only.
- Claude knows each step of the channel process (deal review, fund requests and claims, joint business plans) and who moves it. It never sets a status your channel manager or vendor decides, such as approving a deal or marking a claim reimbursed, even if asked; it offers a message to your channel manager instead.
- After saving a deal, fund request or claim, Claude adds a link to the record in your portal when it knows the portal's address: always with your vendor's own plugin, otherwise if you gave the address in that chat.
- Registering a deal checks your details the way the vendor's standard deal form does: the required fields (company, website, contact name and phone), a website starting with `http://` or `https://`, whole numbers for employees and revenue, and picklist values. The address is now optional, as it is on the form.
- Deals are always registered under the standard Partner Deal Registration record type that Partner Cloud setup creates. Claude never asks you to choose one.
- Joint business plans: if your partner user can view plans but not create them, Claude says so when you first ask to create a plan, objective or link, and offers to draft it for your channel manager, instead of failing after you confirm.
- Joint business plans: Claude asks for an objective's start date, end date and status before creating it, suggesting the default status, so new objectives no longer show an invalid date on the plan page. If the org has no objective statuses, Claude says so. Objectives saved without dates or a status show them as not set.
- Marketing funds, opportunities and joint business plans: amounts are shown in your vendor's currency without the extra lookups that failed in orgs with one currency, so "summarize my marketing funds" no longer stops on an error. In orgs with several currencies, amounts are totalled per currency and never added across currencies.

## 0.5.0

- The connector is now `pc-<alias>-partner-cloud`, on the `partner-cloud` server. Vendors: rebuild your plugin with `scripts/release.sh`.
- Claude can add the connector for you in Claude's browser. You click Connect and sign in. If no browser is available, Claude gives you the settings to add by hand.
- The site name in your portal URL keeps its capitals as given; sign-in is case-sensitive.
- Claude no longer uses a browser to reach the org or portal; it only adds the connector at claude.ai.

## 0.4.0

- Marketing funds (MDF): see each fund allocation with what is allocated, approved, pending, claimed and reimbursed, and how much is left to request.
- Request funds against an allocation, and submit a claim against an approved request.
- Joint business plans: view your plans with your vendor, their objectives and each measure's progress against its target and the records that count toward a measure. With several plans, or several partner accounts, it asks which one you mean.
- Work the plan: explain what a measure counts and why a deal does or doesn't count, pace and forecast, check whether a target is realistic and draft a counter-proposal for your channel manager, review the plan for gaps, see what changed since a date, and prepare a QBR. It learns from your past plans to propose the next one. With your agreement it can research public context with your other tools, sending only public names.
- With permission from your vendor, create a plan or an objective, update a plan, an objective or a manual measure's progress, and link or unlink records such as opportunities. Targets and objective dates are commitments: the skill drafts a proposal for your channel manager and changes them only once you say they agreed. If you try a change your vendor hasn't allowed, the skill says so and gives you a message to send your channel manager.
- Never deletes plans, objectives, measures or links, and does not create measures or change how a measure is calculated.

## 0.3.0

First release.

- Connect to one or more vendors' partner portals from a portal URL and Client ID, each vendor under its own name, through one connector per vendor.
- Deals: register, view, update and retract. New deals go to the vendor's channel manager for approval, as they do from the portal.
- Shows who is signed in after connecting.
- Checks for an existing registration of the same customer before registering a deal.
- Ships as a skill zip for Claude.ai and as a plugin for Claude Desktop.
- Vendors can preset their portal in `vendor.conf`. Their plugin then brings the connector already set up, and partners only click Connect and sign in.
- Learns each vendor's record types, statuses and custom fields from the org. Vendors can save their setup in their fork so partners skip those lookups.
