# StatusDrift for Claude

[StatusDrift](https://statusdrift.com) monitors websites, APIs, servers, scheduled jobs and domains, runs status pages and manages incidents. This plugin connects Claude to your StatusDrift account and adds seven skills for the common workflows.

## What it contains

- **A connection to the StatusDrift MCP server**, hosted at `https://mcp.statusdrift.com/mcp`. This is the only address the plugin contacts.
- **Seven skills**, as Markdown: procedures Claude follows for a task.

The plugin contains no code. Nothing runs on your computer, nothing is downloaded or installed, and there are no hooks.

## Skills

| Skill | Use it for |
|---|---|
| `investigate-downtime` | Why a monitor is down, slow or flapping |
| `incident-response` | An incident from acknowledgement to postmortem |
| `deploy-maintenance` | Silencing alerts around a deploy or planned work |
| `uptime-report` | Uptime and SLA reports for a period |
| `monitor-setup` | StatusDrift monitors for a new website, API, server, job or domain |
| `status-page-update` | Announcements, component status and public updates |
| `alert-delivery-check` | Why a StatusDrift alert did not arrive, and reviewing alert routing and on-call |

## Install

In Claude Code:

```
/plugin install statusdrift --marketplace apptlysoft/statusdrift-ai
```

Then sign in to StatusDrift when Claude asks.

## What you need

- A StatusDrift account. Sign in when Claude asks: sign-in is OAuth in the browser, with no API key to create or paste.
- During sign-in you choose the organization and approve the permissions. You can revoke the connection in StatusDrift at any time.
- Some tools need features your StatusDrift plan includes, such as on-call schedules or SLA reporting.

## What is sent and where

Claude calls the StatusDrift MCP server with your sign-in. What it reads and changes there is the data of your StatusDrift organization: monitors, incidents, status pages, maintenance windows, on-call schedules, notification channels and the audit log. It acts as you, within the permissions you approved and your role in the organization. The plugin sends nothing anywhere else.

## Confirmation

Claude asks before anything your customers can see (status pages, public incident updates), anything that reaches people (test notifications, on-call changes) and anything that deletes.

The plugin works only with what is kept in StatusDrift. It does not read other monitoring or paging products.

## Examples

- "Which of my StatusDrift monitors are down, and why?"
- "Acknowledge the open StatusDrift incident and draft a status page update."
- "Schedule StatusDrift maintenance for the payments group tonight, 22:00 to 23:00 UTC."
- "Give me last month's uptime report from StatusDrift."

## More

- About the MCP server: https://statusdrift.com/features/integrations/mcp-server/
- Source and other agents (Cursor, Codex): https://github.com/apptlysoft/statusdrift-ai
- Support: https://statusdrift.com/contact/
- Privacy: https://statusdrift.com/privacy/

MIT license.
