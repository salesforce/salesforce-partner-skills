# Connections

This file is the single source for turning a partner portal URL into connector settings, naming connections, choosing the active vendor and diagnosing sign-in problems. Other files refer here; do not repeat these rules elsewhere. `scripts/release.sh` applies the same § URL rules to a vendor's preset at build time.

## What a connection is

One vendor = one alias = one custom connector in Claude, named `pc-<alias>-<server>`. Today that is `pc-<alias>-partner-cloud`, on the vendor's `platform/partner-cloud` MCP server. It serves both reads (`soqlQuery`) and writes (`createSobjectRecord`, `updateSobjectRecord`).

The connector name is the alias mapping. Claude keeps no other state between chats, so never claim to "remember" a connection. Look at which connectors are enabled in this chat.

## Preset

A vendor can build this skill with its own settings. If `references/preset.md` exists, read it first: it gives the vendor's alias, portal URL, client ID, connector name and URL, and whether the connector comes with the plugin. Use those values in the connect flow instead of asking, for the alias and environment in replies, and for portal record links (`records.md` § Saved summary). The preset covers only that vendor; for any other portal URL, run the connect flow as usual.

## Connect flow

First ask for the portal URL. Once it is provided, ask for the Client ID, and then the alias. Do not ask for anything you can derive. Claude adds the connector itself in the browser (§ Register in the browser) and stops at the Connect screen; the partner signs in. Give the manual card (§ Manual fallback) only when no browser is reachable.

**With a preset whose connector comes with the plugin**, skip steps 1–8. Tell the partner: "Your <alias> connector came with this plugin. Open Customize → Plugins → Partner Cloud - <alias> → Connectors and click Connect on pc-<alias>-partner-cloud. Claude asks for an OAuth client: choose Use your own OAuth client, paste this Client ID and leave the secret empty:" Then give the client ID on its own line in a code block so it is easy to copy, and add: "Then sign in with your partner portal username and password." Give the consent note from step 6, then continue at step 9.

**With a preset whose connector does not come with the build**, skip steps 1–5 and continue at step 6 with the preset values.

1. **Portal URL.** Ask: "What URL do you use to sign in to the partner portal?" Any page of the portal works, including the login page.
2. **Parse it** with § URL rules. If it does not match a rule, say which kind of URL is supported and stop. Do not guess a host.
3. **Preset match.** If `preset.md` exists and its portal URL has the same host, use the preset and go back to the top of this section.
4. **Client ID.** Ask: "Your vendor's Salesforce admin gave you a Client ID (also called Consumer Key) for Claude. Please paste it." It is a long string that usually starts with `3MVG`. If the partner does not have one, give them § Message for the vendor admin and stop.
5. **Alias.** Derive it with § Alias rules. Tell the partner which alias you picked and that they can change it. If they already have a connector with that alias, ask before reusing it.
6. **Confirm.** Show what will be added, then the consent note, and wait for a clear "yes":

   ```
   Name:          pc-<alias>-partner-cloud
   Server URL:    <connector URL>
   Client ID:     <client ID>
   ```

   "Once you sign in, Claude works in <alias>'s org as you. It can see what you can see in the portal and create or update records you are allowed to change. It always asks before a change and never deletes. You can disconnect at any time under Customize → Connectors."

   Ask whether to add it, and stop if the partner does not say yes.
7. **Add it** with § Register in the browser.
8. **Hand off sign-in.** Make sure the browser pane is showing (check with `tabs_context`; if hidden, ask the partner to show it: Cmd+Shift+B on Mac, Ctrl+Shift+B on Windows, or the globe icon). Then tell the partner: "The connector pc-<alias>-partner-cloud is added. In the browser pane, click Connect, sign in with your partner portal username and password, and click Allow. Tell me when you're back, or paste any error you see." Never click Connect, sign in, type passwords or approve access for the partner.
9. **Enable for this chat.** ToolSearch for `mcp__pc-<alias>-partner-cloud__`. If no tools appear, ask the partner to open + → Connectors in this chat, turn on `pc-<alias>-partner-cloud` and turn off any other vendor's, then search again.
10. **Verify** with § Readiness check and report the result.

## Register in the browser

Claude fills in Claude's own Add custom connector form at claude.ai. This is the only browser use this skill allows: never use the browser to reach the vendor's org or portal.

Run end to end on Claude.ai with Chrome; the built-in browser path and the hidden-pane hand-off are not yet run. If any step does not match what you see, stop and use § Manual fallback.

1. Read the `built-in-browser` skill, then load the browser tools in one ToolSearch call. Prefer the built-in browser; fall back to Claude in Chrome. If neither is reachable, use § Manual fallback.
2. If claude.ai is not yet allowed, request access to `https://claude.ai`.
3. Open the form directly with `preview_start` (or `navigate` in an open tab): `https://claude.ai/new?modal=add-custom-connector#customize/connectors`. If the form does not appear, fall back to Customize → Connectors → **+ Add** → **Add custom connector**.
4. **Page 1.** One `read_page` with `filter: "interactive"` for the refs of the Name field, the MCP server URL field and the submit button (`type="submit"`, may show no label). Then one `browser_batch`: click Name, type `pc-<alias>-partner-cloud`, click MCP server URL, type the connector URL, click Continue. Click and type rather than setting values, so the app registers them. Never click another unlabeled button near the form: it can be Cancel.
5. **Page 2.** Leave Authentication on **Sign in now**. `find` "Use your own OAuth client" and click it, wait a second, `find` "OAuth client ID", click it and type the client ID. Leave the client secret empty and Advanced settings alone.
6. **Check** the three inputs (placeholders `Name`, `MCP server URL`, `OAuth client ID`) against the confirmed values, by reading them back with `read_page`, and fix any mismatch.
7. Click the dialog's **Add** button (the last button labelled exactly "Add" inside the dialog, not the page's "+ Add" menu).
8. Confirm the page shows "You're not connected to pc-<alias>-partner-cloud yet" with a **Connect** button. If something else appears, read it and report it in plain words; use § Errors if it matches.

## Manual fallback

Only when no browser is reachable. Give the consent note from step 6, then:

```
Customize → Connectors → + → Add custom connector
  Name:                    pc-<alias>-partner-cloud
  Remote MCP server URL:   <connector URL>
  Authentication:          Use your own OAuth client
    Client ID:             <client ID>
    Client secret:         (leave empty)
Then click Add, click Connect, and sign in with your partner portal username and password.
```

Then continue at step 9.

## URL rules

Take the host and the first path segment of the portal URL. The first path segment is the **site**: `https://acme.my.site.com/partners/s/login` → site `partners`. Keep the site segment's case exactly as the admin gave it: sign-in is case-sensitive, and a site path with the wrong case falls through to `/lp/login`, which rejects partners. Lowercase only the host. If the first segment is `s`, or there is none, the site is served at the domain root, which is not supported yet (see below); ask the partner for the full URL from their browser's address bar after they sign in, and if it still starts with `/s/`, stop.

The connector URL has the form `https://<api-host>/platform/mcp/v1/p/<my-domain>/<org-type>/<site>/platform/partner-cloud`. For production orgs, drop the `<org-type>/` segment.

| Portal host pattern | Environment | `<my-domain>` | `<org-type>` | `<api-host>` |
|---|---|---|---|---|
| `<md>.my.site.com` | production | `<md>` | (none) | `api.salesforce.com` |
| `<md>--<sbx>.sandbox.my.site.com` | sandbox (unverified) | `<md>--<sbx>` | `sandbox` (unverified) | `test.api.salesforce.com` (unverified) |

Worked example, production:

```
Portal:     https://acme.my.site.com/partners/s/
Connector:  https://api.salesforce.com/platform/mcp/v1/p/acme/partners/platform/partner-cloud
```

Not supported yet: custom domains (e.g. `partners.acme.com`), `force.com` sites, and sites served at the domain root. Tell the partner to ask the vendor admin for the portal's `my.site.com` address.

## Alias rules

Use the first that applies:

1. The preset alias.
2. A name the partner gives.
3. The `<md>` label in lowercase, with `-<sbx>` appended for a sandbox, e.g. `acme`, `acme-uat`.

Aliases use only `a-z`, `0-9` and `-`: lowercase the name and replace anything else with `-`.

## Active vendor

At the start of a Partner Cloud task in a chat, look at the tools available to you:

- **No Partner Cloud tools** (no `soqlQuery`): the partner is not connected in this chat.
  - **A connector may already exist** — they have connected before, or a preset's connector came with the plugin: tell them "No connector found for Partner Cloud. If you have one imported (usually `pc-<alias>-partner-cloud` or similar), enable it under + → Connectors (and click Connect first if you never have), then tell me its name." Wait for the name, then skip to step 9 of § Connect flow. Don't ask for a portal URL or Client ID just to enable a connector that already exists.
  - **No connector has ever been set up:** run the § Connect flow, which gathers the portal URL and Client ID needed to add one.
- **One vendor's tools:** that is the active vendor. Take the alias from `preset.md`, else from the connector or tool names (`pc-<alias>-…`), else from the connect flow in this chat. If none gives it, ask the partner once per chat which vendor this is, and use their answer as in § Alias rules. Never stop a task or report an error because the alias is unknown: if they don't say, use `vendor` and carry on. Leave out "(<environment>)" wherever it is not known.
- **More than one vendor's tools:** ask which vendor they mean, and suggest enabling only that vendor's connector for this chat so nothing is written to the wrong org.

**Switching vendor** ("now Globex"): ask the partner to turn off the current vendor's connector and turn on the other's under + → Connectors, or to start a new chat. Then run the readiness check again. Prefix replies with the new alias.

## Readiness check

Find out who is signed in:

```
soqlQuery(q: "SELECT Id, Name, ContactId, Contact.AccountId, Contact.Account.Name, LastLoginDate FROM User WHERE ContactId != null ORDER BY LastLoginDate DESC NULLS LAST LIMIT 5")
```

A successful response proves that the connector, sign-in and portal access work. A portal user normally sees only themselves. If several rows come back, take the most recent login and say it is the most likely match. Report: "Connected to <alias> (<environment>) as <Name>, partner at <Account name>." Run it once per chat, before the first real task. Keep the user's `Id`, their contact's Id (`ContactId`) and their partner account's Id (`Contact.AccountId`) for the rest of the chat; domain cards use them to find the partner's records. `Contact.AccountId` has not yet been run as a portal user. Then run `schema.md` § Capabilities and add its line to the report.

## Errors

| Symptom | Meaning | Tell the partner |
|---|---|---|
| Connect fails before the sign-in page, or `redirect_uri` mismatch on the sign-in page | Claude's callback is not registered on the vendor's app | § Message for the vendor admin |
| Sign-in page says the app is blocked, or "OAuth_APP_ACCESS_DENIED" | The partner's user is not pre-authorized for the app | § Message for the vendor admin |
| `OAUTH_APPROVAL_ERROR`, "user is not approved" | The partner's user is not allowed to use the app | § Message for the vendor admin |
| `invalid_scope` | The app is missing a scope | § Message for the vendor admin |
| `invalid_client_id` / "client identifier invalid" | The client ID is wrong or belongs to another org | Re-check the client ID with the vendor admin, then edit the connector |
| `401`, `JWT Token is required`, `Invalid token` on a tool call | Sign-in expired | Customize → Connectors → the connector → Disconnect, then Connect again |
| `API_CURRENTLY_DISABLED`, "API is disabled for this User" | The partner profile lacks API Enabled | § Message for the vendor admin |
| `404`, or "not found" from the connector URL | Wrong URL, or MCP is not enabled for the vendor's portal | Re-check the portal URL. If it is right, § Message for the vendor admin |
| `FUNCTIONALITY_NOT_ENABLED` from `getObjectSchema` or `getUserInfo` | Expected. Those tools do not work for portal users | Nothing. Use SOQL instead |

## Message for the vendor admin

Give the partner this to forward, with the values filled in:

> I'm connecting Claude to our partner portal (`<portal URL>`). Please check that:
> 1. There is an External Client App for Claude with OAuth scopes `mcp_api` and `refresh_token, offline_access`, PKCE required, the client secret not required for the web server and refresh token flows, and the callback URLs `https://claude.ai/api/mcp/auth_callback` and `https://claude.com/api/mcp/auth_callback`.
> 2. My partner user is pre-authorized for that app (for example through a permission set) and my profile has API Enabled.
> 3. MCP access is enabled for the portal.
> 4. You send me the app's Consumer Key (Client ID).
