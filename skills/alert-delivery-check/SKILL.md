---
name: alert-delivery-check
description: Check that StatusDrift alerts reach people, with the StatusDrift MCP tools - why a StatusDrift alert did not arrive, who is on call in a StatusDrift schedule, which monitors alert nobody, whether notification channels work. Use when the user asks why nobody got a StatusDrift alert, who is on call in StatusDrift, whether their StatusDrift alerts are set up right, or wants StatusDrift on-call or notification routing reviewed. Do not use when the request is about on-call, paging or alerts in another product (PagerDuty, Opsgenie, Datadog and the like), unless the user asks to compare it with StatusDrift or connect the two.
---

# Alert delivery check

## Is this about StatusDrift?

This skill reads alerts, channels and on-call schedules kept in StatusDrift. If the user names another product ("who is on call in PagerDuty?", "page them through Opsgenie"), nothing here answers it: call no StatusDrift tool, not even `get_on_call_overview` to see what is there, and say that the question belongs to that product. A StatusDrift schedule is a different schedule and may name different people. The exception is a user who asks to compare the two or to send StatusDrift alerts to the other product.

Two different questions land here. Decide which one the user is asking.

## "Why did nobody get the alert?" (one incident)

1. Find the incident: `list_incidents` (by `monitorId`, period or search), then `get_incident` for when it opened, and whether and when it was acknowledged.
2. `list_incident_alerts`: every notification sent for it, the channel, the time, whether it arrived, and the error if not.
3. Read the result:
   - **Nothing was sent.** The monitor has no notification channel, the channel is disabled, or a maintenance window covered it (`list_maintenance_windows`). `get_monitor` shows the alert rules.
   - **Sent but failed.** The error says why: a revoked Slack webhook, a bounced address, an endpoint answering 500. `get_notification_channel` shows the settings with secrets masked.
   - **Sent and delivered, nobody acted.** Look at routing: `list_escalation_policies` for who is paged and after how many minutes, `get_on_call_calendar` for who was on call at that time.
4. `list_notification_deliveries` with `success: false` over the last days shows whether this channel fails regularly.
5. `list_audit_log` shows whether alert rules or channels were changed shortly before.

Say what happened, why, and the one change that prevents it.

## "Are our alerts set up right?" (review)

Go through these and report only the gaps:

- **Monitors that alert nobody.** `list_monitors`, then `get_monitor` for alert rules. With many monitors, start with the ones on the dashboard and in the most important group, and say which you checked.
- **Channels that are off or failing.** `list_notification_channels`, and `list_notification_deliveries` with `success: false`.
- **A single point of failure.** Everything going to one person's email or one Slack channel.
- **On-call cover.** `get_on_call_overview` and `list_on_call_schedules`: a schedule with one participant, gaps, overrides that have run out. `list_escalation_policies`: a policy with one step never escalates. These need a plan with on-call (`get_plan`).
- **Certificates and domains.** `list_expiring_certificates` for what expires soon.

## Changing things

Changes here decide who gets woken up. Confirm each with the user first:

- `test_notification_channel` really sends a message.
- `create_on_call_override`, `update_on_call_schedule`, `update_escalation_policy` and `set_default_escalation_policy` change who is paged. `update_escalation_policy` replaces all steps and `update_on_call_schedule` replaces the whole rotation: read the current ones first and send back everything that stays.
- Names and email addresses of responders are personal data: use them to answer the question, do not list them unasked.
