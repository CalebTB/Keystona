# Keystona: Notifications and Priority

How Keystona decides what to send, when, and how loudly: priority tiers, quiet hours, the weekly roundup, the inbox, and how notifications relate to the Home tab.

Last reviewed: 2026-11-19 (moved from keystona-project-files/HomeTrack_Notification_Priority.md)

**Status.** Notifications are Sprint 8 in `design/BUILD_ORDER.md`, which is parked: no notification tables, producers or push sender exist yet, and the Home bell opens a placeholder. The kit screens are the spec: `design/screens/s08-notifications/` (`SettingsNotifications`, `Notifications`, `NotificationsEmpty`) with their `design/source/*.dc.html`. The Sprint 8 research and recommended decisions (C1 to C16, D1 to D22, proposed tables and event list) are in `design/SPRINT8_PREFLIGHT.md`; they are recommendations until Caleb confirms them. Where this document and the kit disagree, the kit wins.

---

## 1. Overview

Notifications bring people back when the home needs them, without becoming noise.

### 1.1 Principles

- **Respect attention.** Routine reminders are capped (one routine push a day) and summarised once a week in the Saturday roundup.
- **Urgent means urgent.** Only items with real consequences (overdue tasks, insurance about to lapse, billing problems) push immediately.
- **Back off when ignored.** Repeating reminders stop after a few ignored sends.
- **The user is in control.** Simple switches, lead times, and quiet hours.
- **Local time always.** Everything is scheduled in the user's time zone (`profiles.timezone`).

### 1.2 Channels

| Channel | Use |
|---|---|
| Push (FCM) | Time-sensitive reminders |
| Inbox (Notifications screen, from the Home bell) | Every notification, pushed or not, kept 90 days |
| Home tab | The overdue card and urgent banners come from live data, not from notifications (section 9) |

Every event is written to the inbox; push is additive.

---

## 2. What the user controls (kit `SettingsNotifications`)

Settings → Notifications. Header counts what is on: `4 OF 6 ON · 2 NEED PREMIUM`. An example card shows what a reminder looks like on the lock screen.

| Group | Switch | Helper line | Lead time |
|---|---|---|---|
| Tasks | A week before | SO YOU CAN BUY PARTS OR BOOK A PRO | — |
| Tasks | The day before | A NUDGE THE NIGHT BEFORE | — |
| Your home | Warranties ending | BOOK REPAIRS WHILE THEY'RE COVERED | Remind me: 60 days before (90 / 60 / 30) |
| Your home | Insurance renewals | TIME TO SHOP RATES | Remind me: 30 days before (60 / 30 / 14); a policy's own reminder setting wins |
| Your home | Recalls on your appliances | WE WATCH YOUR MODEL NUMBERS | Premium; no data source yet |
| Your home | Weather heads-ups | FREEZE WARNINGS · STORMS · HEAT | Premium; no data source yet |
| Quiet hours | Hold reminders overnight | NOTHING FROM 10 PM TO 7 AM | From / Until times |

Footer: "Emergency alerts always come through, even during quiet hours."

**Not in the kit (dropped from the earlier spec):** a master switch (the OS permission is the master), an overdue switch (overdue alerts are always on unless the task's reminder is turned off), per-channel choices (push / email), a digest day and time picker (the roundup is fixed at Saturday 9 AM), and per-task or per-document mute toggles on detail screens.

**Turned-off reminders** (the switch on a system's, appliance's or area's reminders screen) are hidden everywhere and produce no notifications or inbox entries at all.

**Per-item mute** is drawn only as a line on an inbox row (`PUSH MUTED FOR THIS ITEM · STILL LOGGED HERE`). How a user mutes is not drawn; the preflight recommends a long-press on the inbox row (D14).

**Cannot be turned off:** billing and trial notices, inbox entries, and the Home tab's overdue card and banners.

---

## 3. Priority tiers

| Tier | Name | Delivery | Examples |
|---|---|---|---|
| **P1** | Urgent | Pushed right away outside quiet hours; held to the end of quiet hours otherwise. Max 3 a day, at least 1 hour apart. | Task 1 and 7 days overdue, insurance 7 days out or lapsed, trial ending (3 days before), billing issue |
| **P2** | Important | Individual timed pushes; at most one routine push a day (several due together become one push). | Task due in a week, task due tomorrow, warranty and insurance lead reminders, the Saturday roundup |
| **P3** | Informational | Inbox only, or inside the roundup. | Weekly win ("Nice week — 3 tasks done"), new feature announcements, trial started |

**Critical** (emergency alerts, for example a severe freeze from a weather feed) bypasses quiet hours, per the kit footer. No producer emits it until a weather source exists.

---

## 4. Event schedule

All times local. Recommended in `SPRINT8_PREFLIGHT.md` §6; not built.

### 4.1 Tasks

| Event | When | Tier | Switch |
|---|---|---|---|
| Due in a week ("HVAC air filter — due in a week") | `due_date − reminder_days_before` (default 7) at 9 AM | P2 | A week before |
| Due tomorrow | The evening before | P2 | The day before |
| Overdue ("Clean gutters is 6 days overdue") | 1 day and 7 days after the due date | P1 | Always |
| Still overdue | Every 7 days after day 7, at most 3 times | P2 | Always (stops unless one was opened) |

"Overdue" is computed from `due_date < today` and status not completed or skipped (nothing sets `status = 'overdue'`). Rescheduling a task gives the new date fresh reminders.

### 4.2 Warranties, insurance and documents

| Event | When | Tier | Switch |
|---|---|---|---|
| Warranty ending | The chosen lead (default 60 days), then 7 days before | P2 | Warranties ending |
| Insurance renewal ("Home insurance renews in 9 days") | The policy's reminder or the chosen lead (default 30 days), then 7 days before | P2, then P1 | Insurance renewals |
| Homeowners insurance lapsed | The day it ends | P1 | Insurance renewals |
| Other expiring documents | The warranty lead | P2 | Warranties ending |

A warranty linked from an appliance or system, or a policy linked to its document, is announced once.

### 4.3 Trial and billing (always on)

| Event | When | Tier |
|---|---|---|
| Free month started | On start | P3 |
| Free month ends soon ("Your free month ends Nov 4 · We'll remind you 3 days before") | 3 days before the end (day 27) | P1 |
| Free month ended | The day after | P2 |
| Billing issue | When the store reports it | P1 |

The earlier day 25 / 28 / 30 trial events and the day 37 / 42 / 44 grace-period events are dropped: there is no grace period (Sprint 7).

### 4.4 Weekly roundup and wins

- **Saturday roundup** (default Saturday 9 AM, P2): "Your Saturday roundup · 3 things", one inbox entry listing its items as rows (tasks due in the next 10 days, warranties and insurance inside their lead). Sent only when there is at least one item. The items also keep their own inbox entries.
- **Weekly win** (P3, inbox only): "Nice week — 3 tasks done", alongside the roundup when there was at least one completion that week.

The earlier "daily digest that batches every P2 item into one push" is replaced by individual timed reminders plus the weekly roundup.

### 4.5 Setup and re-engagement

Nudges for an unfinished setup or a long absence ("Finish setting up your home", "Check in on your home") are product intent but are not in the kit or the Sprint 8 event list. The Home tab covers both in-app (setup guide, "Welcome back").

---

## 5. Quiet hours

- **Default:** on, 10:00 PM to 7:00 AM (the Settings screen, which is the editor). The inbox's settings card prints the user's actual values; the kit draws it with `QUIET 10 PM–8 AM`, which is just sample data.
- P1 pushes are held and delivered first at the end of quiet hours, keeping the 1-hour gap.
- P2 and P3 wait for their next delivery time.
- Critical alerts come through anyway.

---

## 6. Back-off

- One-time events (week before, day before, overdue day 1 and 7, lead reminders) never repeat.
- "Still overdue" repeats at most 3 times and stops unless the user opened one of them.
- Back-off never removes the inbox entry or anything on the Home tab; only the push goes quiet.
- Taking any action on the item (opening, completing, skipping) resets it.

The earlier per-item, per-event back-off table with a three-ignores counter is simplified to the rules above (preflight D12).

---

## 7. Push format

- **Title:** what and when ("Clean gutters is 6 days overdue", "Home insurance renews in 9 days").
- **Body:** one helpful line ("45 min, DIY. Clogged gutters can stain the fascia and soak the foundation.").
- When several routine reminders land together they become one push ("3 reminders today", up to 3 titles joined by " · ", 150 characters) that opens the inbox.
- No emoji or warning glyphs in titles; urgency is in the words.
- Payloads never carry addresses, policy numbers or document text (they pass through Google and Apple). See [Security Guide](../engineering/security-guide.md).
- Tapping a push opens the item: task detail, appliance or system detail, document detail, the insurance list, or the plan screen. Anything else opens the inbox.

---

## 8. Inbox (kit `Notifications`, `NotificationsEmpty`)

- Opened from the Home bell (back link "‹ Home").
- Header: `3 UNREAD`, "Notifications", "Mark all read" (top right).
- Filter chips: All, Unread · N, Tasks, Documents, Weather.
- Grouped by day: TODAY, YESTERDAY, EARLIER THIS WEEK, then older.
- Each row: icon tile, title, body, time, and an unread dot. The roundup shows its items as nested rows. A muted item shows `PUSH MUTED FOR THIS ITEM · STILL LOGGED HERE`.
- Tapping a row opens the item and marks it read.
- A "Notification settings" card links to Settings → Notifications.
- Footer: `EVERYTHING IS KEPT HERE FOR 90 DAYS · EVEN THINGS YOU MUTED`. Entries older than 90 days are deleted.
- Empty: drawn in the kit (`03-NotificationsEmpty`): "Nothing yet", "Reminders, expiring documents and weather warnings will show up here — we keep each one for 90 days.", plus a "First ones to expect" list.
- The Home bell shows a dot when there are unread entries.

---

## 9. Notifications and the Home tab

| Component | Source | Affected by notification settings? |
|---|---|---|
| Overdue card / "Do this next" | Live overdue tasks | No |
| Urgent banners (insurance, emergency info, freeze) | Live data | No |
| Insights | Rule engine on live data | No |
| Push | Producers and the push sender | Yes: switches, quiet hours, caps, back-off, mutes |
| Inbox | Notifications table | Entries always created; push status records why a push was not sent |

**Home never hides urgency because push is off.** Push is an outreach channel; the Home tab is the source of truth. See [Dashboard Spec](dashboard-spec.md) and [Dashboard States](dashboard-states.md).

---

## 10. Backend (proposed, not built)

From `SPRINT8_PREFLIGHT.md` (recommended; Migration 009's `notification_log`, `notification_back_off` and mute tables were never applied and are superseded):

- `notifications` (the inbox: category, kind, tier, title, body, ref, payload, dedupe key, deliver-after, push status, read and opened times). RLS: users read their own rows; clients cannot insert or rewrite them; read state changes only through RPCs.
- `notification_preferences` (the kit's switches and leads, quiet hours, roundup day and time with fixed defaults).
- `user_devices` (push tokens per app installation).
- Producers as SQL functions on an hourly `pg_cron` job, each user handled at their local target hour, idempotent through the dedupe key. A `send-notifications` Edge Function pushes via FCM every few minutes. A daily purge removes entries older than 90 days.

Endpoints and functions: [API Contract](../engineering/api-contract.md). Tables: [Database Schema](../engineering/database-schema.md).

---

## 11. Verification checklist

- [ ] Settings screen matches the kit: 4 free switches, 2 Premium rows, 2 lead pickers, quiet hours, emergency footer.
- [ ] Turned-off reminders produce nothing.
- [ ] Week-before and day-before reminders arrive at the right local time in two time zones.
- [ ] Overdue P1 pushes on day 1 and 7; "still overdue" stops after 3.
- [ ] P1 cap (3 a day, 1 hour apart); one routine push a day.
- [ ] Quiet hours hold pushes; P1 delivered first at the end; critical bypasses.
- [ ] Saturday roundup with nested items; weekly win in the inbox only.
- [ ] Trial reminder 3 days before; billing issue always delivered.
- [ ] Inbox: filters, day groups, mark read, mark all read, 90-day retention, empty state.
- [ ] Home's overdue card and banners ignore notification settings.
- [ ] No personal data in push payloads or logs.

---

## 12. Cross-references

| Topic | Where |
|---|---|
| Home overdue card and banners | [Dashboard Spec](dashboard-spec.md), [Dashboard States](dashboard-states.md) |
| Turning reminders off | `design/Keystona_Implementation_Notes.md` |
| Notification requirements | [Requirements](requirements.md) |
| Tables and RLS | [Database Schema](../engineering/database-schema.md) |
| Edge Functions and crons | [API Contract](../engineering/api-contract.md) |
| Permission prompts and failure states | [Error Handling](../engineering/error-handling.md) |
| Build plan | `design/BUILD_ORDER.md`, Sprint 8 |
