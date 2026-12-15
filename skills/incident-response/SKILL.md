---
name: incident-response
description: Run a StatusDrift incident from first alert to postmortem with the StatusDrift MCP tools - acknowledge, investigate, post updates, resolve, write the postmortem. Use when the user says an incident is open, asks to acknowledge, update or resolve one, or wants a postmortem written.
---

# Incident response

## Ground rules

- **Public means public.** An update with `publicOnStatusPage: true`, a status page incident, and a published postmortem are visible to customers, and subscribers are emailed. Show the user the exact text and get a yes before any of them.
- Internal updates (the default) need no confirmation.
- Never delete an incident to close it: `resolve_incident` closes it and keeps the record.

## Steps

1. **See what is open.** `list_incidents` with `status: "open"`; add `unacknowledgedOnly: true` for what nobody has picked up. `get_incident` for the one in question.
2. **Acknowledge.** `acknowledge_incident` marks it as taken by the user and stops on-call escalation. Do it once the user says they are on it.
3. **Investigate.** Follow the investigate-downtime skill for the monitor behind the incident. Record what you find as an internal note with `add_incident_update`.
4. **Tell customers, if they are affected.** Draft a short public update and, after the user approves it, post it with `add_incident_update` and `publicOnStatusPage: true`. If the problem is not tied to a monitor (a manual component on a status page), use `create_incident` with `statusPageId`, `title` and `components`, or `set_component_status`.
5. **Keep updating.** One update when the cause is known, one when a fix is going out. State what is affected, what is being done and when the next update comes.
6. **Resolve.** Confirm recovery with `run_monitor_test` or `get_monitor_events`, then `resolve_incident`. A monitor incident also closes by itself when the monitor recovers. If it was closed too early, `reopen_incident`.
7. **Postmortem.** After resolution, `save_incident_postmortem` with summary, root cause, impact, remediation, timeline and action items, built from `get_incident` and what the user tells you. Keep `published` false until the user has read it and asks to publish.

## Writing public updates

- Say what customers experience, not the internal cause: "Logins are failing for some users", not "Redis failover".
- No blame, no guesses, no promised times you cannot keep.
- Use the usual stages: Investigating, Identified, Monitoring, Resolved.

## Useful checks

- `list_incident_alerts`: who was notified and whether it arrived.
- `get_on_call_overview`: who is on call now.
- `get_incident_stats`: open incidents by priority and mean time to resolve.
