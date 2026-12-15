# StatusDrift for AI agents

StatusDrift monitors websites and services, runs status pages and manages incidents. Agents reach it through its MCP server.

- **MCP server**: `https://mcp.statusdrift.com/mcp` (Streamable HTTP)
- **Sign-in**: OAuth in the browser, or an API key as `Authorization: Bearer sdk_...` (StatusDrift, Account settings, API keys)
- **Fewer tools**: `?toolsets=monitors,incidents` offers only those groups (`monitors`, `incidents`, `status-pages`, `maintenance`, `on-call`, `notifications`, `sla`, `audit`); `?readonly=true` leaves out every tool that changes something
- **About the server**: https://mcp.statusdrift.com/

## Working with the tools

- Start with `get_dashboard` or `list_monitors`. `search` turns a name into an ID.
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
| `monitor-setup` | Monitoring a new website, API, server, job or domain |
| `status-page-update` | Announcements, component status and public updates |
| `alert-delivery-check` | Why an alert did not arrive, and reviewing alert routing |
