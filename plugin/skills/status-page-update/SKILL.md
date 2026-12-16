---
name: status-page-update
description: Publish to a StatusDrift status page with the StatusDrift MCP tools - announcements, component status, public incident updates, new components and subscribers. Use when the user wants to post to their status page, announce maintenance, mark a component degraded or operational, or change what the page shows.
---

# Status page updates

Everything here is seen by customers, and subscribers may be emailed. For every change: show the user the page, the exact text or status, and who gets notified, and wait for a yes. Never publish a draft "to see how it looks".

## Find the page

`list_status_pages`, then `get_status_page`: it returns the sections, each item with its ID and type, and the current announcements. If there are several pages, ask which.

## Pick the right tool

| The user wants to | Use |
|---|---|
| Announce planned maintenance or news | `create_announcement` (`type`: info, warning, critical, maintenance, success; `startsAt` to schedule) |
| Take an announcement down | `delete_announcement` |
| Report a problem with a manual component | `create_incident` with `statusPageId`, `title`, `components` |
| Post progress on an existing incident | `add_incident_update` with `publicOnStatusPage: true` |
| Change the status of a manual component | `set_component_status` |
| Add something to the page | `add_status_page_component` (a monitor, a manual component or a third-party provider) |
| Regroup or rename | `create_status_page_section`, `update_status_page_section`, `update_status_page_component` |
| Manage who is notified | `list_status_page_subscribers`, `add_status_page_subscriber`, `remove_status_page_subscriber` |

Items of type monitor follow their monitor: their status cannot be set by hand. Only items of type component take `set_component_status`.

## Wording

- Lead with what customers experience and since when.
- Say what is being done and when the next update comes, and then post it.
- Plain words, no internal system names, no blame.
- For maintenance: what, when (with timezone), how long, what will be unavailable.
- Close the loop: a final update or `"operational"` when it is over. A page that still says "investigating" a day later is worse than no page.

## Care with

- `notifySubscribers` defaults to true on incidents and public updates. For a typo fix or a minor edit, set it to false or use `edit_incident_update`.
- Subscriber lists are personal data: summarise counts, and show addresses only when the user asks for them.
- `update_status_page` changes a live page (name, domain, password protection). Confirm each field.
