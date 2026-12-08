# Partner Cloud skills for Claude

Lets partner users of a Salesforce Partner Cloud vendor (for example Acme or Globex) work with that vendor's partner portal data from **Claude.ai and Claude Desktop**: connect, then register, view, update and retract deals, check, request and claim marketing development funds (MDF), look up the accounts and opportunities the vendor shares with them, review and update joint business plans, and get a daily briefing of what needs their attention. Uses Salesforce's `partner-cloud` MCP server, reached through the platform gateway. Nothing to install.

A partner who works with several vendors connects each one under its own alias and picks the vendor per chat.

## For partner users

If your vendor gave you its own `partner-cloud-<vendor>` plugin or zip, it already knows your portal and Client ID: install it and skip to step 3. Otherwise you need the URL of your vendor's partner portal and a **Client ID** from your vendor's Salesforce admin.

1. **Turn on skills.** In Claude, open Settings → Capabilities and turn on **Code execution and file creation** and **Skills**. Team and Enterprise members: your Claude admin may need to allow these.
2. **Add the skill.** Download `partner-cloud-v<version>.zip` from this repo's [latest release](../../releases/latest). In Claude, open Customize → Skills → + → Upload a skill and choose the zip. Do not unzip it. Skip this if your Claude admin has already provisioned the skill. In Claude Desktop you can instead install `partner-cloud-v<version>.plugin` from the same release under Customize → Plugins → + Add.
3. **Connect.** Start a new chat and say: *"Connect me to my partner portal."* With your vendor's plugin, the `pc-<vendor>-partner-cloud` connector is already under Customize → Connectors: click Connect, choose Use your own OAuth client when asked, paste the Client ID Claude gives you in the chat (leave the secret empty) and sign in with your partner portal username and password. Otherwise Claude asks for your portal URL and Client ID, then adds the connector for you in Claude's browser and asks you to click Connect and sign in. If no browser is available, it gives you the settings to add under Customize → Connectors.
4. **Work.** Ask, for example: *"Show my open deals"*, *"Register a deal for Northwind, contact Jane Diaz"*, *"What's the status of my Northwind deal?"*, *"Change the phone on my Northwind deal to 555-0199"*, *"Retract the Globex deal"*, *"How much MDF do I have left?"*, *"Request $5,000 from my Q3 allocation for a webinar"*, *"Submit a claim for my webinar request"*, *"How are my registered deals doing?"*, *"Which of my deals haven't moved recently?"*, *"Tell me about Acme"*, *"Show my joint business plan"*, *"Are we on pace to hit our pipeline target?"*, *"Why doesn't the Northwind deal count toward my plan?"*, *"Is this target realistic?"*, *"Prepare our QBR"*, *"Link the Northwind opportunity to my pipeline measure"*, *"What needs my attention today?"*. Claude asks before every change.

**Updating.** New versions are listed in [`CHANGELOG.md`](CHANGELOG.md). Download the new zip from the [latest release](../../releases/latest) and upload it under Customize → Skills the same way. Your connectors stay as they are unless the changelog says otherwise. To see which version you have, ask Claude *"Which version of the Partner Cloud skill is this?"*

For a second vendor, say *"Connect me to another partner portal"*, or install that vendor's plugin. In each chat, turn on only the connector for the vendor you want, under + → Connectors.

Notes:

- The Free plan allows one custom connector, so one vendor at a time.
- On Team plans, only Owners can add custom connectors. Ask an Owner to add it.
- Claude never asks for your password. You sign in on your vendor's own login page.

## For vendor admins (Partner Cloud customers)

Do this once per org before partners connect.

1. **External Client App for Claude.**
   - OAuth scopes: `mcp_api`, `refresh_token, offline_access`
   - Callback URLs: `https://claude.ai/api/mcp/auth_callback` and `https://claude.com/api/mcp/auth_callback`
   - Require PKCE. Turn off "Require secret for web server flow" and "Require secret for refresh token flow": Claude connects as a public client and sends no secret.
   - Pre-authorize partners through a permission set, and assign it to partner users.
   - Copy the **Consumer Key**. That is the Client ID partners need.
2. **Partner profile:** API Enabled.
3. **MCP for the portal:** make sure platform MCP access is enabled for your Experience Cloud site.
4. **Deal registration:** set it up through Partner Cloud setup, and let the partner profile create Leads with the deal registration record type. Claude creates the same Lead your deal registration form creates: deal registration record type, Lead source Partner, status New. It doesn't run the form, so rules that only the form checks (for example a field the form requires but the Lead doesn't) don't apply.
5. **Marketing funds (optional):** to let partners request and claim MDF from Claude, turn on Channel Management MDF and share budgets and fund allocations with partner accounts, as for the portal. The partner profile or a permission set needs Read on Partner Marketing Budget and Partner Fund Allocation, and Read and Create on Partner Fund Request and Partner Fund Claim. Required custom fields and validation rules on fund requests and claims apply as in the portal; Claude asks partners for them.
6. **Joint business plans (optional):** partners can view them with the Account Plans with Partners permission set, which is read-only. To let partners create and update plans, objectives, targets and linked records from Claude, also assign a permission set with Read, Create and Edit on Account Plan, Account Plan Objective, Account Plan Objective Measure and Account Plan Objective Measure Relationship. Claude treats targets and objective dates as commitments: it drafts a proposal for the channel manager and changes them only once the partner says the channel manager agreed.
7. **Accounts (optional, read-only):** share the accounts partners should see, as for the portal. Partners see your opportunities only if you share them; most partners track their deals as registered deals.
8. **Give partners** the portal URL and the Consumer Key, or fork this repo and build a preset plugin (below) so they don't have to type either.
9. **Claude Team or Enterprise (optional):** provision the skill for everyone, and add the connector for your users.

Supported portal URLs: `*.my.site.com` (production) and `*.sandbox.my.site.com` (sandbox, not yet verified). The site must have a URL path such as `/partners`. Custom domains and sites at the domain root are not supported yet.

### Forking to preset your portal

Copy [`vendor.conf.example`](vendor.conf.example) to `vendor.conf` at the root of your fork and fill in your alias, portal URL and Consumer Key. If you already have the connector URL, for example because your portal uses a custom domain, set `MCP_URL` as well: it is used as given instead of the URL worked out from the portal URL, and the portal URL becomes optional. Remove the `vendor.conf` line from `.gitignore` so you can commit it. `scripts/release.sh` then builds:

- `dist/partner-cloud-<alias>-v<version>.plugin` for Claude Desktop. It brings your `pc-<alias>-partner-cloud` connector with the URL filled in. Claude Desktop does not take the Client ID from a plugin, so partners still paste it once when they click Connect; Claude gives it to them in the chat.
- `dist/partner-cloud-<alias>-v<version>.zip` for Claude.ai. Claude adds the connector for the partner in Claude's browser and stops at the Connect screen; the partner signs in. If no browser is reachable, Claude gives them the settings to add by hand.

Without `vendor.conf`, the build is the generic one and Claude asks partners for the portal URL and Client ID.

**Running the build.** `scripts/release.sh` is a bash script that needs `bash`, `git`, `zip`, `sed` and `awk`. Run it from the root of your fork:

- **macOS:** works as is.
- **Linux:** install `zip` if it is missing.
- **Windows:** use WSL (Windows Subsystem for Linux). Open a WSL terminal, run `sudo apt install zip` once, then go to your fork and run `scripts/release.sh`. A `vendor.conf` saved in Notepad works. PowerShell and cmd can't run it. Git Bash lacks `zip` and is untested.

The files appear in `dist/`. Share the `.plugin` (Claude Desktop) or the `.zip` (Claude.ai) with your partners; they don't need any of these tools.

Optionally, save your org's schema so partners skip the lookups Claude otherwise runs at the start of a task. Sign in to Claude as a partner user with the skill installed and ask it to save your org's setup. Add the file it gives you as `skills/partner-cloud/references/orgs/<alias>.json`. Create it again after you change record types, Lead statuses, MDF statuses or custom fields. It lists your custom field names, so keep it out of public forks if that matters to you.

To release, set the version in `skills/partner-cloud/SKILL.md` (`metadata.version`) and in `.claude-plugin/plugin.json`, add a section for it to `CHANGELOG.md`, commit, and run `scripts/release.sh --tag` (on Windows, in WSL). It checks that the versions match, builds the skill zip, the Claude Desktop plugin and the release notes in `dist/`, and tags the commit. Give both files to your partners, for example by attaching them to a release with those notes. To pick up upstream changes, merge them into your fork and release again. The Consumer Key is not a secret, but if your fork is public, anyone can see which org it belongs to.

## For Claude

If someone gives you this repository, read [`skills/partner-cloud/SKILL.md`](skills/partner-cloud/SKILL.md) and follow it. Connection rules, including how a portal URL becomes the connector URLs, are in [`references/connections.md`](skills/partner-cloud/references/connections.md). How Claude learns a vendor's fields and statuses is in [`references/schema.md`](skills/partner-cloud/references/schema.md), record mechanics are in [`references/records.md`](skills/partner-cloud/references/records.md), how replies look is in [`references/design.md`](skills/partner-cloud/references/design.md), deal rules are in [`references/domains/deals.md`](skills/partner-cloud/references/domains/deals.md), marketing fund rules are in [`references/domains/mdf.md`](skills/partner-cloud/references/domains/mdf.md), joint business plan rules are in [`references/domains/joint-business-plans.md`](skills/partner-cloud/references/domains/joint-business-plans.md), and the read-only cards are [`accounts.md`](skills/partner-cloud/references/domains/accounts.md) and [`opportunities.md`](skills/partner-cloud/references/domains/opportunities.md). The daily briefing, a read-only page across the domain cards, is [`references/briefings/daily.md`](skills/partner-cloud/references/briefings/daily.md). If the skill is not installed, walk the user through "For partner users" above.

## How it works

```
Partner portal URL ──► Claude (or release.sh) derives ──► pc-<alias>-partner-cloud  https://api.salesforce.com/platform/mcp/v1/p/<my-domain>/<site>/platform/partner-cloud
 + Client ID
```

- Claude.ai calls these MCP servers from Anthropic's cloud.
- The portal is the OAuth sign-in page, so partners sign in as themselves, and the vendor's sharing rules apply to everything Claude sees or changes.
- Claude.ai stores and refreshes the tokens. Nothing is stored in this repo or on the partner's machine.

## Layout

```
skills/partner-cloud/
├── SKILL.md                  entry point and always-on rules
└── references/
    ├── connections.md        URL → connector rules, aliases, readiness check, errors
    ├── schema.md             how Claude learns record types, statuses, fields, picklists
    ├── records.md            find, create, update, write errors (any object)
    ├── design.md             how replies look: formatting, asking, confirming, success and failure
    ├── domains/
    │   ├── deals.md          deal registration: standard form, register, view, update, retract
    │   ├── joint-business-plans.md  JBPs: how values are calculated, view, explain, forecast, review, QBR, create, update, link
    │   ├── mdf.md            marketing funds: fund position, fund requests, fund claims
    │   ├── accounts.md       accounts: list, overview, owner, recent activity (read-only)
    │   └── opportunities.md  opportunities: list, status by stage (read-only)
    ├── briefings/
    │   └── daily.md          one page of what needs the partner's attention across the domain cards (read-only)
    ├── orgs/                 optional saved schemas, only in vendor forks
    └── preset.md             only in a vendor build: written by release.sh from vendor.conf
scripts/release.sh            checks versions, builds the zip and .plugin in dist/, tags
vendor.conf.example           template for a vendor fork's vendor.conf
CHANGELOG.md                  one section per version; becomes the release notes
```

## Status

Pre-release, not yet tested end to end in Claude. Not yet verified: production and sandbox portals, multiple vendors in one Claude account, marketing funds (fund requests and claims), the pipeline summary, accounts and opportunities, and the daily briefing.
