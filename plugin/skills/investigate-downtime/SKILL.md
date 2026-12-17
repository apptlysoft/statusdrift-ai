---
name: investigate-downtime
description: Find out why a StatusDrift monitor is down, slow or flapping, using the StatusDrift MCP tools. Use when the user asks why something StatusDrift monitors is down, slow or flapping, what happened to their monitors last night, or wants the cause of a StatusDrift alert or incident. Do not use for general questions about what an error or status code means, which are answered without reading the account.
---

# Investigate downtime

Work from the evidence StatusDrift recorded to a cause the user can act on. Everything here reads; nothing changes.

## Steps

1. **Find the monitor.** If the user named it, `search` turns the name into an ID. If they did not ("what's broken?"), start with `get_dashboard`, then `list_monitors` with `statuses: ["down", "warning"]`. For "what happened last night?" use `list_events` across all monitors with `statuses: ["down"]` and the period.
2. **Find when it failed.** `list_incidents` with `monitorId` gives each outage with its start (`createdAt`), duration and the error (`rootCause`). That is the quickest way to the time to look at.
3. **Read what the checks saw.** `get_monitor_events` gives the monitor's events with the error (`rootCause`), the check location and timings. A busy monitor has thousands of events and there is no filter by status, so always pass `startDate` and `endDate` a few minutes either side of the failure instead of paging from the newest. Note whether it failed from every location or only some: one location failing points at the network path, all of them at the service.
4. **Look at the response itself.** For an event with `hasResponseBody: true`, `get_event_response` returns what the server answered: an error page, a maintenance page, a WAF block, a wrong redirect.
5. **Check whether it got slow first.** `get_monitor_response_times` splits time into DNS, connect, TLS and time to first byte, per location. A rising time to first byte before the failure means the application or its database; a DNS or TLS step failing means infrastructure or a certificate.
6. **Check what changed.** `list_audit_log` shows changes to the monitor shortly before the failure (URL, expected status, keyword, timeout). A monitor that "went down" right after its settings changed is usually a monitoring change, not an outage. `get_monitor` shows the current settings and certificate and domain expiry.
7. **Confirm the present state.** `run_monitor_test` runs one check now without touching the monitor's status. Use it to tell "still down" from "recovered".
8. **If there is an incident,** `get_incident` has its timeline, and `list_incident_alerts` says who was told and whether the alerts arrived.

## Report

Give the user, in this order:

- **What is wrong now**: up or down, since when, from where.
- **Most likely cause**, with the evidence for it (the error text, the step that failed, the change in the audit log). Say when the evidence is thin instead of guessing.
- **What to check next** on their side.

Quote error messages exactly. Give times with their timezone.

## Notes

- A PUSH (heartbeat) monitor is down because no heartbeat arrived, not because a check failed: the job did not run or could not reach StatusDrift.
- A THIRD_PARTY monitor reflects the provider's own status page; `get_third_party_service` shows which of its components are affected.
- For a DNS monitor, `list_dns_records` shows the expected and the found values.
- A PLAYWRIGHT monitor (browser check) is down because a test of its script failed twice, the second time from another region. `list_playwright_runs` shows when it started failing and whether every run fails; `get_playwright_run` has the failing step and the error; `get_playwright_trace_link` gives the user a link to the trace of a failed run. A timeout on one step usually means a slow or changed page, a missing element a changed page or a failed login. `run_monitor_test` is not for these: `run_playwright_check` runs the script now, and counts like a scheduled run. A check whose runs kept timing out before it ever passed is paused by StatusDrift; `get_monitor` says so. Each run names its `runtime` (a pinned Playwright and Node version): failures that begin with the first run on another runtime point at the new versions, not at the site. `list_playwright_regions` lists the runtimes; while the earlier one is still listed, `update_monitor` with `playwright: { runtime }` puts the check back on it while the script is fixed. Ask the user first.
