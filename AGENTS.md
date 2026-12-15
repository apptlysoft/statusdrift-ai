# StatusDrift for AI agents

StatusDrift monitors websites and services, runs status pages and manages incidents. Agents reach it through its MCP server.

- **MCP server**: `https://mcp.statusdrift.com/mcp` (Streamable HTTP)
- **Sign-in**: OAuth in the browser, or an API key as `Authorization: Bearer sdk_...` (StatusDrift, Account settings, API keys)
- **Fewer tools**: `?toolsets=monitors,incidents` offers only those groups (`monitors`, `incidents`, `status-pages`, `maintenance`, `on-call`, `notifications`, `sla`, `audit`); `?readonly=true` leaves out every tool that changes something
- **About the server**: https://mcp.statusdrift.com/

## When to use StatusDrift

- Use the StatusDrift tools when the user names StatusDrift, refers to something in their StatusDrift account (a monitor, incident, status page, maintenance window, on-call schedule), or continues a StatusDrift task already under way.
- When a request names another product (PagerDuty, Opsgenie, Datadog and the like), the StatusDrift tools have nothing to read or change there. Do not call them, not even to look, unless the user asks to compare it with StatusDrift or to connect the two.
- For general explanations (what an HTTP error means) and for code or scripts the user wants to run themselves, answer without calling a tool. Write a placeholder for a value you do not have; do not read the account to find a URL, a name or an address.

## Working with the tools

- For a StatusDrift task, start with `get_dashboard` or `list_monitors`. `search` turns a name into an ID.
- For "why is it down?": `get_monitor_events`, `get_event_response`, `get_monitor_response_times`, `list_audit_log`, `list_incident_alerts`.
- Status pages, their components, announcements and public incident updates are visible to customers. On-call overrides and test notifications reach people. Confirm with the user before creating or changing them.
- Always confirm before a delete or remove tool: it cannot be undone.
- Update tools change only the fields given. A few replace a whole list (escalation policy steps, on-call participants, a monitor's tags): read the current value first.
- Times are ISO 8601. Ask for the timezone when the user gives a bare time.

## Skills in this repository

| Skill | Use it for |
|---|---|
| `investigate-downtime` | Why a monitor is down, slow or flapping |
| `incident-response` | An incident from acknowledgement to postmortem |
| `deploy-maintenance` | Silencing alerts around a deploy or planned work |
| `uptime-report` | Uptime and SLA reports for a period |
| `monitor-setup` | StatusDrift monitors for a new website, API, server, job or domain |
| `status-page-update` | Announcements, component status and public updates |
| `alert-delivery-check` | Why a StatusDrift alert did not arrive, and reviewing alert routing and on-call |
