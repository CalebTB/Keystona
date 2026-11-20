# Keystona: Home Tab (Dashboard) Specification

What the Home tab shows, in what order, and the rules behind each section. The state-by-state layouts are in [Dashboard States](dashboard-states.md).

Last reviewed: 2026-11-19 (moved from keystona-project-files/HomeTrack_Dashboard_Spec.md)

**Source of truth.** The Aurora kit wins over this document: `design/screens/s06-home-tab/*.png` and `design/source/Home*.dc.html` (plus `Tabbed.dc.html`) for layout and copy, `design/Keystona_Implementation_Notes.md` ("Home tab states") for behaviour. The build is `apps/keystona/lib/features/home/`. The decisions taken when the kit was built (C1 to C15, D1 to D13) are in `design/SPRINT6_PREFLIGHT.md`. This document keeps the product intent and the rules the kit cannot show.

---

## 1. Overview

The Home tab is the default landing screen and the daily touchpoint. It answers three questions at a glance: "How is my home doing?", "What needs my attention?" and "What's coming up?" Every element leads to an action: completing a task, resolving an overdue item, or adding to the home's record.

### 1.1 Principles

- **Action-oriented:** every visible element is tappable and leads somewhere useful.
- **Honest about state:** the dashboard never hides problems. Overdue work and low scores surface through content (the overdue card, banners, the subtitle, the trend), not through alarm colours.
- **Celebrates progress:** completions, a rising trend and the Done list reinforce the habit.
- **Context-aware:** greeting, subtitle and content adapt to time of day, setup progress, overdue work, active projects, the season and time away.
- **Scannable in 3 seconds:** a glance tells the user how the home is doing without scrolling.

### 1.2 Navigation context

The app has 5 tabs: Home, Docs, Tasks, Projects, Settings. Emergency Hub is not a tab; it is a quick action on Home (section 4.5).

---

## 2. App launch and data

### 2.1 Default landing

The app opens on the Home tab after sign-in.

### 2.2 Data freshness

- **On open:** Home loads one snapshot (`HomeRepository.loadSnapshot()`, several parallel Supabase reads plus the `get_home_score_breakdown` RPC) and shows a skeleton that mirrors the layout while it loads.
- **Pull-to-refresh:** always available.
- **No background polling.** Data is fresh on open, on pull-to-refresh, and after writes made from Home (the sibling providers are invalidated).
- **Offline:** Home shows the last cached snapshot with the offline banner (see [Dashboard States](dashboard-states.md), Offline). Emergency Hub data is always cached on the phone.

### 2.3 One property at a time

Home shows a single property. A property switcher for users with several homes is not in the kit and not built; if multi-property returns, all Home data stays scoped to the selected property and switching reloads the snapshot.

---

## 3. Section order

From top to bottom, in every data state (kit, preflight "Kit-wide facts"):

| Order | Section | Visibility |
|---|---|---|
| 1 | Header: date eyebrow, greeting, subtitle, bell | Always |
| 2 | Home Health hero (with the "Your home" row inside the card) | Always (day one draws a dashed empty card instead) |
| 3 | State block: setup checklist, "Do this next", the overdue card, or "While you were away" | Depends on state |
| 4 | Urgent banners (stacked, up to 2) | When a banner condition is met |
| 5 | Quick actions: Scan, Emergency, Add task | All states except day one |
| 6 | One segmented panel: `Coming up · N`, `Insights · N`, `Done · N` | All states except day one and mid-setup |

The old separate Insights, Coming Up and Completed sections, the auto-cycling urgent banner and the "Needs Attention card between Insights and Coming Up" are superseded by the kit.

---

## 4. Sections

### 4.1 Header

- **Date eyebrow:** `SUN · OCT 4`.
- **Greeting:** time-based plus first name: "Good morning, Caleb." Day one says "Welcome, Caleb." and a returning user (30+ days away) "Welcome back, Caleb."

| Time | Greeting |
|---|---|
| 5:00 to 11:59 | Good morning |
| 12:00 to 16:59 | Good afternoon |
| 17:00 to 4:59 | Good evening |

- **Subtitle** (one line; first matching rule wins; `HomeSubtitleService`):

| Priority | Condition | Example |
|---|---|---|
| State | Day one | The property address |
| State | Mid-setup | "Let's set up your home" |
| State | Returning, tasks came due | "3 tasks came due while you were away" |
| State | At risk | "Your home needs attention — 8 tasks overdue" (coral text, the only coral subtitle) |
| 1 | 2+ overdue tasks | "3 tasks need attention" |
| 2 | 1 overdue task plus visible banners | "2 things need attention" (overdue tasks + urgent banners + the "1 more" line) |
| 3 | 1 overdue task alone | "Clean gutters is 6 days overdue" |
| 4 | Banners only | "1 thing needs attention" |
| 5 | Active project | "Bath renovation is 58% complete" (most recently updated project) |
| 6 | Seasonal tasks exist | "Fall prep season — 2 tasks on deck" |
| 7 | Score above 70 | "Your home is looking good" |
| 8 | Nothing applies | Empty |

- **Bell** (top right): opens Notifications; a dot marks unread items. Today the route is a placeholder and no unread source exists, so the dot never shows (the inbox is Sprint 8, parked).

### 4.2 Home Health hero

The one coral surface on Home. It never changes colour with the score; the score number stays white in every state.

- **Eyebrow:** `HOME HEALTH · <address>`.
- **Score:** the composite 0 to 100, with the trend next to it (`↗ +4`, `↘ −9`; change since 30 days ago). For the first 30 days the number is a dash with `FIRST 30 DAYS` (days 1 to 7) or `DAY 19 OF 30`, and no trend.
- **Pillars:** `MAINT 78 · DOCS 91 · EMERG 80`.
- **Rings:** three concentric rings, outer to inner Maintenance, Documents, Emergency, drawn in white and translucent tints on coral. Ring colour identifies nothing; the pillar line carries the words.
- **"Your home" row** inside the card: "Your home · 5 systems · 5 appliances" with `1 AGING` (amber dot and the word) when items are near end of life, or `+ ADD MORE` during setup.
- **Tap:** the card and its chevron open Home Profile.
- **Day one** (nothing added): no coral hero. A dashed empty card with a grey ring, `HOME HEALTH`, a dash and "Add your systems to get your score" (kit `HomeEmptyPlain`).

Score rules: [Health Score Algorithm](health-score-algorithm.md). Data: `get_home_score_breakdown(p_property_id)` returns `maint, docs, emerg, composite, trend_delta, property_age_days, withheld`.

Not in the kit (dropped): the momentum pill ("✓ 3/9 this month"), the weather or seasonal pill, the settings gear, score colours by threshold, and the per-pillar micro-explanations ("80% on track").

### 4.3 State block

One of these, chosen by the state (see [Dashboard States](dashboard-states.md)):

- **Setup checklist** (section 6).
- **"Do this next"** (exactly one overdue task, healthy layout): eyebrow `DO THIS NEXT`; a coral-outline card with the item icon, a `6 DAYS OVERDUE` pill, the task name, a consequence line (description, with the repair-cost risk when known), a mono meta line (`45 MIN · DIY · LADDER + GLOVES`), cobalt "Mark done" and outline "Not now", then a "1 more · Insurance renews in 9 days" row for the next item of another kind.
- **Overdue card** (2+ overdue, or 1 overdue with a score of 70 or less): eyebrow `3 OVERDUE`; the most overdue task large (Mark done / Snooze), up to 2 compact rows with days overdue, `+ N MORE OVERDUE`, then "Review all N overdue" (opens the Tasks tab). At risk adds the Quick wins line and turns the review button solid coral. Not dismissible.
- **While you were away** (returning user): section 5.

"Mark done" is optimistic, ends with an Undo snackbar, and works offline (queued on the phone, "Done · will sync"). "Not now" and "Snooze" both open the existing skip sheet (preflight D6; no snooze column exists). Long-press on any task row opens the task menu; there are no ⋯ buttons.

Overdue tasks are ordered most overdue first (by due date). The old `urgency_score = days_overdue × 2 + cost_impact / 100` ranking is not implemented.

### 4.4 Urgent banners

Separate cards below the state block, each with a coloured left border, a status dot with a mono eyebrow in words, a title, a detail line, and an × that hides it for the session (it returns on the next app open if the condition still holds). Up to 2 are stacked; there is no auto-cycling.

| Banner | Condition | Aurora role | Example | Tap |
|---|---|---|---|---|
| Insurance | Home insurance ends within 3 days, or has ended | Amber (soon); coral once expired | `RENEWS TOMORROW` "Home insurance · Statewide Mutual / Upload the new declarations page"; expired: `NO NEW POLICY SINCE OCT 13` "Upload the renewal or call your agent" | Insurance list |
| Emergency info | Shutoffs missing and the emergency pillar below 50 | Amber | `EMERGENCY INFO` "2 of 3 shutoffs missing / Gas and electric aren't set up" | Emergency Hub |
| Freeze | Freeze warning from a weather feed | Coral (act now) | `FREEZE TONIGHT · 24°F` "Drain the outdoor faucets before dark" | Not built: no weather source yet (preflight D8, `FOLLOW_UPS.md`) |

Insurance ending in 4 to 30 days is not a banner; it shows as the "1 more" line on "Do this next".

### 4.5 Quick actions

Three circles with an icon and a label:

| Action | Opens |
|---|---|
| Scan | The Home profile scan flow (add systems and appliances by photo) |
| Emergency | Emergency Hub (coral outline: it is the "act now" path and must be findable under stress) |
| Add task | The add-task form (a maintenance task, not a project) |

Offline, Scan and Add task are dimmed and tapping them shows a snackbar; Emergency stays live.

### 4.6 Segmented panel: Coming up, Insights, Done

One panel with a segmented control; each segment shows its count.

- **Coming up:** tasks due in the next 30 days, soonest first, count = total, 3 rows shown, then "See all N tasks" (switches to the Tasks tab). A task due today gets the outlined "today" row with a `TODAY` pill. Each row: icon, name, mono meta (`IN 3 DAYS · 15 MIN · $25`), date. Tapping a row opens Task Detail. Overdue tasks never appear here. In the sparse state the footer is "That's all for now. Scan your roof, AC and appliances and their upkeep shows up here too."
- **Insights:** rule-based cards (section 7). Tapping a card opens the relevant screen.
- **Done:** completions in the last 30 days, newest first, count = total, 4 rows shown. Empty: "Nothing done yet. Your first check-off shows up here."

---

## 5. Returning user

After 30+ days away (`profiles.last_app_open`), the state block becomes `WHILE YOU WERE AWAY · OCT 4 → DEC 12` with a `NEW` key. Up to 5 rows, each marked with a lime dot: tasks that came due (oldest first, days overdue in coral), warranties that ended (`ENDED`), projects that finished (`DONE`, olive). Below: banners, then a cobalt "Catch up on N tasks" button (opens Tasks). It shows for one session only; `last_app_open` is updated after the first render.

---

## 6. Setup checklist (onboarding on Home)

### 6.1 Steps

One 4-step model (`SetupStepsService`), completed from real data, in any order:

| Step | Title (day one / later) | Done when | Opens |
|---|---|---|---|
| 1 | "Add your home's systems" / "Scan your systems" | At least one system or appliance | Home profile systems |
| 2 | "Review your reminders" | `profiles.reminders_reviewed_at` is set | Review your reminders |
| 3 | "Set up emergency shutoffs" / "Find your shutoffs" | Water, gas and electric shutoffs complete (partial progress shown) | Emergency Hub |
| 4 | "Add one document" | At least one document | Add document |

Day one shows 3 steps ("Three steps to your first score"); "Review your reminders" joins once the first system exists (nothing to review before that).

### 6.2 Presentation

- **Day one** (`HomeEmptyPlain`): `GET SET UP`, "Three steps to your first score", a segmented progress bar with `0 OF 3 DONE`, the rows, and a full-width cobalt button naming the next step ("Start with your systems").
- **Mid-setup** (`HomeMidSetup`): the coral hero with the dash, then `SET UP YOUR HOME` and a coral-outline card ("1 of 4 done", `ABOUT 6 MIN LEFT`, "Each step fills a ring above. Your score shows up after 30 days."), then "Hide the setup guide", then quick actions. No panel, no banners.
- **Sparse** (1 or 2 steps left, `HomeSparse`): `FINISH SETTING UP` with "Hide", a one-line card ("2 steps left · about 3 min", `NEXT · FIND YOUR GAS AND ELECTRIC SHUTOFFS`), then quick actions and the panel.
- Done steps: olive check and strikethrough. The step to do now: coral numbered circle. Partly done: cobalt partial ring.
- "Hide the setup guide" / "Hide" stamps `profiles.setup_guide_hidden_at`; the guide does not come back.

### 6.3 Progressive score

Each step fills a ring: systems generate reminders (maintenance), a document adds to the documents pillar, each shutoff raises the emergency pillar. The composite stays a dash for the first 30 days.

---

## 7. Insights (rule-based, v1)

Evaluated on load (`InsightsService`, pure, client-side). Sorted by priority, capped at 5. Not dismissible; a card disappears when its condition resolves.

| Rule | Condition | Card (eyebrow · title · detail) | Opens |
|---|---|---|---|
| INS-001 | System/appliance past 80% of expected life (up to 2, worst first) | `DUE SOON` or `PAST EXPECTED LIFE` · "Water heater nearing end of life" · "12 of 15 years · start pricing" | Lifespan |
| INS-002 | Documents expiring within 60 days | `EXPIRING SOON` · "2 documents expiring soon" · "Renew before they lapse" | Docs |
| INS-003 | Seasonal tasks for this season not all done | `SEASONAL · 3 OF 7` · "Fall prep checklist" · seasonal line | Tasks |
| INS-004 | Emergency pillar below 50 | `EMERGENCY INFO` · "2 of 3 shutoffs missing" · "Know where they are before you need them" | Emergency Hub |
| INS-005 | Nothing checked off in 30+ days (home at least 30 days old) | `PAUSED` · "Home maintenance paused" · "Nothing checked off in 30 days" | Around the house reminders |
| INS-006 | Warranty ending within 90 days (up to 2) | `IN 45 DAYS` · "Dishwasher warranty ending" · "Book a checkup while covered" | Appliances |
| INS-007 | 3+ tasks done this week | `THIS WEEK` · "Great week — 4 tasks done!" · "Keep it going" | Tasks |

Seasons are calendar seasons by month (northern hemisphere). AI-generated insights are a later addition and may be Premium-only.

---

## 8. Task relevance and overdue resolution

### 8.1 Turning reminders off

Generated reminders are a relevance checklist per property. Users turn off the ones that don't apply:

1. **During setup:** "Review your reminders" (setup step 2), with "Turn all on" and "Looks good — keep N".
2. **Anytime:** each system's, appliance's or area's reminders screen, or long-press "Stop reminding me".
3. **Safety net:** Settings → Turned-off reminders, with Turn on / Undo.

A turned-off reminder (`maintenance_tasks.notifications_enabled = false`) is hidden everywhere and excluded from the score (numerator and denominator). It is property-scoped and resets on a new home. User-created reminders get Edit and Delete instead of a switch. Details: `design/Keystona_Implementation_Notes.md`, "Turning reminders on and off".

### 8.2 Resolving an overdue task

An overdue task stays on Home and lowers the score until resolved:

1. **Mark done** (quick, with Undo; or log details: cost, who, photos, receipt). Recurring tasks schedule the next one.
2. **Skip this time** (with a reason): excluded from the score; the next one is scheduled.
3. **Stop reminding me:** turned off as above.

---

## 9. Property transfer (product intent, not built)

When a user moves and sets up a new home:

- **Resets:** reminders and their on/off state, the score (back to the 30-day dash), Home Profile, Emergency Hub.
- **Can carry over (item by item):** appliance records and warranties (if the appliance moves), personal documents, emergency contacts.
- **Never carries over:** insurance policies, shutoff documentation, property-specific systems.

The buyer path (Sprint 10, `ShopBought`) converts a saved home into the user's home and carries its records over; see `design/BUILD_ORDER.md`.

---

## 10. Weather (later)

No weather source exists. The freeze banner (section 4.4) and the returning-user freeze row are built against a stub. A live feed (NOAA/NWS) would power freeze and storm banners and weather-triggered reminders; see [Requirements](requirements.md) (weather alerts) and [Notification Priority](notification-priority.md).

---

## 11. Data

| Section | Sources |
|---|---|
| Header | `profiles` (display name, `last_app_open`), overdue tasks, `projects`, seasonal tasks |
| Hero | `get_home_score_breakdown`, `properties`, system and appliance counts and lifespans |
| Setup | system/appliance/document counts, `utility_shutoffs`, `profiles.reminders_reviewed_at`, `profiles.setup_guide_hidden_at` |
| Overdue / Do this next | `maintenance_tasks` (due before today, not completed or skipped, reminders on) |
| Banners | `insurance_info` (carrier, expiration), `utility_shutoffs`, emergency pillar |
| Coming up | `maintenance_tasks` due in the next 30 days |
| Insights | systems, appliances (lifespan, warranty), documents (expiration), seasonal tasks, completions |
| Done | `task_completions`, last 30 days |
| Away | overdue tasks due since last open, ended warranties, finished projects |

---

## 12. Cross-references

| Topic | Where |
|---|---|
| State layouts and selection | [Dashboard States](dashboard-states.md) |
| Score formula | [Health Score Algorithm](health-score-algorithm.md) |
| Empty states | [Empty States Catalog](empty-states-catalog.md) (the kit wins) |
| Loading, errors, offline | [Error Handling](../engineering/error-handling.md) |
| RPCs and endpoints | [API Contract](../engineering/api-contract.md) |
| Build order | `design/BUILD_ORDER.md`, Sprint 6 |
| Tokens and widgets | `apps/keystona/lib/core/theme/aurora_*.dart`, [design README](../design/README.md) |
