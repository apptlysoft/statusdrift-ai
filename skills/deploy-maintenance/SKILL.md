---
name: deploy-maintenance
description: Silence StatusDrift alerts around a deploy, migration or planned maintenance with the StatusDrift MCP tools, and bring monitoring back afterwards. Use when the user wants StatusDrift alerts silenced for a deploy or planned work, wants to pause or resume StatusDrift monitors, or wants a maintenance window scheduled. A deploy on its own, with no mention of alerts or monitoring, is not a reason to use it.
---

# Deploys and planned maintenance

## Choose the tool

| Situation | Use |
|---|---|
| Planned work with a known start and end | `create_maintenance_window` |
| Work that repeats (nightly backup, weekly patching) | `create_maintenance_window` with `repeat` |
| "Stop checking this now, I'll say when to resume" | `pause_monitor`, later `resume_monitor` |

Prefer a maintenance window: it ends by itself, so nothing stays silenced because somebody forgot. A paused monitor stays paused until it is resumed.

## Maintenance window

1. **Scope it as narrowly as the work.** `targetType` is `all`, `monitor`, `group` or `tag`, with `targetId` for the last three. Find IDs with `search`, `list_monitor_groups` or `list_tags`. Silencing everything for a deploy of one service hides unrelated outages.
2. **One-off:** `repeat: "none"` with `startDateTime` and `endDateTime` in ISO 8601 with an offset. Ask for the timezone if the user gave a bare time. Add a margin after the expected end rather than a second window.
3. **Repeating:** `repeat` `daily`, `weekly` or `monthly` with `startTime`, `endTime` (HH:MM) and an IANA `timezone`; `weeklyDays` for weekly.
4. **Check for overlap** with `list_maintenance_windows` before creating.
5. **Tell customers if they will notice.** A maintenance window silences alerts; it does not announce anything. For visible downtime, offer a status page announcement (`create_announcement`, type `maintenance`), which is public: confirm the text first.

## Pausing

1. List what will be paused (`list_monitors` filtered by group, tag or search) and show the user the names and the count before pausing.
2. `pause_monitor` each one. Keep the list of IDs you paused.
3. After the work, `resume_monitor` exactly those IDs, not every paused monitor: some were paused before and for another reason.
4. `run_monitor_test` on the main ones to confirm they pass, then say so.

## After the work

- If the work finished early, shorten the window with `update_maintenance_window` or switch it off with `enabled: false`. Deleting a running window makes its monitors alert again at once.
- If a monitor is down once the window ends, treat it as a real incident.
