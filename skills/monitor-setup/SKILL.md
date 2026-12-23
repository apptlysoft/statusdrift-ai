---
name: monitor-setup
description: Set up StatusDrift monitoring for a website, API, server, existing cron job or domain with the StatusDrift MCP tools - pick monitor types, create them, wire alerts, group them. Use when the user wants StatusDrift to monitor something new, wants monitors added to their StatusDrift account, or asks what they should be monitoring in StatusDrift. Do not use when the user asks for their own monitoring script, cron job or code to write and run themselves, or names another monitoring product.
---

# Set up monitoring

## First: does the user want a StatusDrift monitor?

- **Yes**: they name StatusDrift, ask for a monitor, or are already working in their StatusDrift account. Carry on below.
- **No**: they ask for something to write and run themselves ("write me something for cron that checks my site and emails me"). Write it and call no StatusDrift tool: not `list_monitors` to look for their URL, not `get_plan`. Use an obvious placeholder for a value they did not give, such as the address of the site. You may add one sentence saying that StatusDrift can do the same check, and leave it there.
- **Watching a cron job they already have** is a StatusDrift task when they ask StatusDrift to do it: that is a `PUSH` monitor, below.

The checks in the next section, the duplicate check included, come only after that.

## Before creating anything

1. `get_plan`: how many monitors are left and the shortest check interval. Plan the set to fit; say so if it does not. Browser checks have their own limit and their own shortest interval (`features.playwrightMonitorLimit`, 0 when the plan has none, and `features.playwrightMinInterval`).
2. `list_monitors` with a `search` for the host: do not create a second monitor for something already watched.
3. `list_notification_channels`: where alerts can go. A monitor with no channel alerts nobody.
4. `list_locations`: a monitor needs a `region` or `locationIds`. Pick the region closest to the users of the service.

Then propose the set to the user as a short table (name, type, target, interval) and create it after they agree.

## Which monitors

| To watch | Type | Needs |
|---|---|---|
| A website or API endpoint answers | `HTTPS` | `url` |
| The page contains (or lacks) a text | `HTTP_KEYWORD` | `url` and the keyword |
| The TLS certificate is valid and not near expiry | `HTTPS_CERT` | `url` |
| A port accepts connections (database, SMTP, SSH) | `TCP` | `host`, `port` |
| A host answers ping | `PING` | `host` |
| DNS records keep their values | `DNS` | `dnsHostname`, then `add_dns_record` |
| A cron job or worker still runs | `PUSH` | nothing: the job calls the heartbeat URL |
| Page speed (Lighthouse) | `PAGESPEED` | `url`, see `list_pagespeed_regions` |
| A flow works in a real browser (sign in, search, checkout) | `PLAYWRIGHT` | a Playwright script, see "Browser checks" below |
| A provider you depend on (Stripe, AWS, GitHub) | `THIRD_PARTY` | `list_third_party_services` |

A sensible start for one web service: `HTTPS` on the health endpoint or main page, `HTTPS` or `HTTP_KEYWORD` on one page that needs the database, `HTTPS_CERT` for the certificate, and a `PUSH` monitor per important scheduled job. Add a browser check for the one or two flows that earn the money (sign in, checkout) when the plan includes them: a page can answer 200 while its form no longer works.

## Create

- `create_monitor` with a name people will recognise in an alert at 3 a.m.: "Checkout API (prod)", not "monitor 4".
- Monitor a health endpoint that checks dependencies when one exists; a static page stays up while the application is down.
- Put the monitors of one service in a group (`create_monitor_group`, `monitorGroupId`) or under a tag (`create_tag`), so maintenance windows and reports can target them together.
- Set `notificationChannelIds`. If the right channel does not exist, offer `create_notification_channel`. `test_notification_channel` really sends a message: ask first.
- For a `PUSH` monitor, give the user the heartbeat URL from the answer and explain that the job should request it as its last step, only when it succeeded. Treat the URL as a secret.

## Browser checks

A `PLAYWRIGHT` monitor runs one Playwright test file in headless Chromium on StatusDrift's servers, on a schedule, and is down when a test fails.

1. `list_playwright_regions`: the regions, the intervals, the limits of a script and the runtimes (each a pinned Playwright and Node version). The whole run has two minutes. Leave `runtime` out unless the user asks for one: a new check gets the default runtime.
2. Write the script with the user. Ask what the flow is and what proves it worked; do not guess selectors, ask for them or for the page. Wrap each stage in `test.step()`, so a failure names the stage. The `script` field of `create_monitor` says which modules a script may use.
3. Keep logins out of the script: pass them in the `envVars` field with `secret: true`; its description says how the script reads them. Ask the user for a test account made for monitoring, never a person's own login, and do not repeat a secret's value back.
4. `test_playwright_script` runs the script once without saving or alerting. Fix it until it passes; a failed run names the failing step, and `get_playwright_trace_link` gives the user a link to the trace.
5. `create_monitor` with `type: "PLAYWRIGHT"` and `playwright: { script, region, envVars }`. It needs no `region` or `locationIds` of its own.

To change an existing check, read it with `get_monitor`: it has the script and `playwright.runtime`. Try the new script with `test_playwright_script`, giving `monitorId` (the stored secrets are used) and that `runtime`, then save it with `update_monitor`. A check stays on its runtime until someone changes it.

When `get_monitor` shows a date in `playwright.runtimeEndOfLife`, the check's runtime is deprecated: after that day the check moves to the default runtime on its own, with a script nobody tried there. Tell the user. Try the script on the default runtime (`runtime` in `list_playwright_regions`) with `test_playwright_script`, fix what fails, and with the user's go-ahead move the check: `update_monitor` with `playwright: { runtime }`. Until that day it can be moved back the same way.

A check must not change real data each run: no real orders, no new accounts every five minutes. Stop before the step that commits, or use a test mode.

## Verify

`run_monitor_test` on each new monitor (`run_playwright_check` for a browser check, which counts like a scheduled run and can alert). A monitor that fails its first check is usually misconfigured (wrong URL, a redirect, authentication, a firewall): fix it with `update_monitor` before leaving it to alert.

## Offer next

- A status page showing the new monitors (see the status-page-update skill).
- An on-call schedule and escalation policy, if the plan has on-call (`get_on_call_overview`).
