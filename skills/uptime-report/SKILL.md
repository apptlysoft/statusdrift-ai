---
name: uptime-report
description: Produce an uptime or SLA report from StatusDrift data with the StatusDrift MCP tools - availability, downtime, incidents, response times and SLA targets for a period. Use when the user asks for an uptime report, SLA report, monthly or weekly availability summary, or how reliable a service has been.
---

# Uptime and SLA report

## Settle the scope first

- **Which monitors**: one, a group, a tag, or all. Resolve names with `search`, `list_monitor_groups`, `list_tags`, then `list_monitors`.
- **Which period**: give exact `from` and `to` in ISO 8601. "Last month" means the previous calendar month in the user's timezone; ask if unsure.
- **For whom**: an internal review wants causes and trends; a customer-facing report wants availability against the target and little else.

## Gather

| Question | Tool |
|---|---|
| Uptime %, checks, average response time, per location | `get_monitor_performance` (`from`, `to`) |
| Up/down/warning checks per day (per hour for a short period) | `get_monitor_daily_history` |
| Each downtime with its cause, and response time series | `get_monitor_response_times` |
| Incidents in the period | `list_incidents` (`from`, `to`, `monitorId`) |
| SLA targets, uptime reached, budget used, compliant or breached | `get_sla_overview` |
| Error budget of one monitor | `get_monitor_sla` |
| Mean time to resolve, trend | `get_incident_stats` |

`get_sla_overview` and `get_monitor_sla` need a plan with SLA reporting. If they are refused, report measured uptime without targets and say why; `get_plan` shows what the plan includes.

## Compute carefully

- Take uptime percentages from the tools: maintenance and paused time are handled by StatusDrift.
- **Check that the figure covers the period you asked for.** In the answer of `get_monitor_performance`, compare the checks counted per location (`totalChecks`) with the period and the check interval: a month at one check a minute is about 43,000 per location. If `uptimePercentage` is missing, or the checks cover far less than the period, the detailed data does not reach that far back. Then use the up and down counts of `get_monitor_daily_history` for the period, and say in the report which figures come from where.
- A check that failed from one location while another still reached the monitor is a partial outage (`partialDownChecks`): it does not lower the uptime percentage. Mention it when the number is large.
- SLA policies have their own window (`windowType`: calendar week, month or year), which need not be the report's period. Quote the SLA figures with their window.
- Downtime in minutes for a period = (1 - uptime) x minutes in the period. Show both the percentage and the minutes: 99.9% of a 30-day month is about 43 minutes.
- For several monitors, list each one. An average across monitors hides the one that was down; if a single number is wanted, say that it is an unweighted average.
- Do not round 99.95 up to 100.

## Write

1. One line: period, scope, overall result against the target.
2. Table: monitor, uptime %, downtime, incidents, average response time, SLA target and met or missed.
3. Incidents: date, duration, what happened, cause if known (from the incident or its postmortem, `get_incident_postmortem`).
4. Trends worth a sentence: a monitor getting slower, a location that fails more than the others.
5. For an internal report, what to do about it.

State plainly anything the data does not cover, such as a monitor created partway through the period.
