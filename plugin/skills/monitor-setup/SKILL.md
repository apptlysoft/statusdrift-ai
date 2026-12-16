---
name: monitor-setup
description: Set up StatusDrift monitoring for a website, API, server, existing cron job or domain with the StatusDrift MCP tools - pick monitor types, create them, wire alerts, group them. Use when the user wants StatusDrift to monitor something new, wants monitors added to their StatusDrift account, or asks what they should be monitoring in StatusDrift. Do not use when the user asks for their own monitoring script, cron job or code to write and run themselves, or names another monitoring product.
---

# Set up monitoring

## First: does the user want a StatusDrift monitor?

- **Yes**: they name StatusDrift, ask for a monitor, or are already working in their StatusDrift account. Carry on below.
- **No**: they ask for something to write and run themselves ("write a bash script for cron that curls my site and emails me"). Write it and call no StatusDrift tool: not `list_monitors` to look for their URL, not `get_plan`. Use a placeholder such as `https://example.com` for a value they did not give. You may add one sentence saying that StatusDrift can do the same check, and leave it there.
- **Watching a cron job they already have** is a StatusDrift task when they ask StatusDrift to do it: that is a `PUSH` monitor, below.

The checks in the next section, the duplicate check included, come only after that.

## Before creating anything

1. `get_plan`: how many monitors are left and the shortest check interval. Plan the set to fit; say so if it does not.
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
| A provider you depend on (Stripe, AWS, GitHub) | `THIRD_PARTY` | `list_third_party_services` |

A sensible start for one web service: `HTTPS` on the health endpoint or main page, `HTTPS` or `HTTP_KEYWORD` on one page that needs the database, `HTTPS_CERT` for the certificate, and a `PUSH` monitor per important scheduled job.

## Create

- `create_monitor` with a name people will recognise in an alert at 3 a.m.: "Checkout API (prod)", not "monitor 4".
- Monitor a health endpoint that checks dependencies when one exists; a static page stays up while the application is down.
- Put the monitors of one service in a group (`create_monitor_group`, `monitorGroupId`) or under a tag (`create_tag`), so maintenance windows and reports can target them together.
- Set `notificationChannelIds`. If the right channel does not exist, offer `create_notification_channel`. `test_notification_channel` really sends a message: ask first.
- For a `PUSH` monitor, give the user the heartbeat URL from the answer and a one-line example for their job, such as `curl -fsS <heartbeatUrl>` as its last step. Treat the URL as a secret.

## Verify

`run_monitor_test` on each new monitor. A monitor that fails its first check is usually misconfigured (wrong URL, a redirect, authentication, a firewall): fix it with `update_monitor` before leaving it to alert.

## Offer next

- A status page showing the new monitors (see the status-page-update skill).
- An on-call schedule and escalation policy, if the plan has on-call (`get_on_call_overview`).
