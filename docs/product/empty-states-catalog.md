# Keystona: Empty States Catalog

The empty state for every screen that can be empty: what it says and what it asks the user to do next.

Last reviewed: 2026-11-19 (moved from keystona-project-files/HomeTrack_Empty_States_Catalog.md)

**The kit wins.** Where an Aurora kit screen draws an empty state, build that screen exactly (copy, layout, CTA) and ignore the entry below; those entries are marked "drawn in the kit: <screen>" (PNG in `design/screens/`, source in `design/source/<Name>.dc.html`). The copy in this catalog applies only where the kit draws nothing.

---

## 1. Overview

Empty states are onboarding opportunities, not dead ends. They answer two questions: "What goes here?" and "What should I do next?" Every list, detail section and tab needs one.

### 1.1 Principles

- **Every empty screen drives action.** No blank screens and no "nothing here" dead ends.
- **Simple icons, no illustrations.** Outlined Aurora icons; no photos or complex artwork.
- **Tone matches the screen.** Key screens get motivational copy with a CTA; sub-screens get a short instructional line.
- **Disappear on first data.** The empty state goes as soon as one item exists.

### 1.2 Patterns

- **A, Motivational (key screens):** icon, headline, one or two lines on the value and a first action, primary CTA.
- **B, Showcase (discovery screens):** headline, subtitle, example content, primary CTA.
- **C, Instructional (sub-screens):** small icon, headline, one line. No button unless there is one obvious action.
- **Inline CTA card (sections inside a detail screen):** compact card with icon, headline, line and CTA.

### 1.3 Visual rules

Colours, type, sizes and the CTA style come from the Aurora tokens (`apps/keystona/lib/core/theme/aurora_*.dart`) and the kit, never from this document:

- Primary CTA is the cobalt action button (Aurora: cobalt = actions). Coral only for "act now".
- Platform system font; no bundled fonts.
- No tinted fills: outlines, solid lime or solid coral only.
- Celebration states ("all caught up") use the lime/olive "done" role, always with words.
- Empty states sit centred in the available space and need no transition when data arrives.
- The shared widget is `EmptyState` in `lib/core/widgets/`.

---

## 2. Tab-level empty states

Tabs: Home, Docs, Tasks, Projects, Settings. Emergency Hub is a quick action on Home, not a tab.

### 2.1 Home

Drawn in the kit: `s06-home-tab/01-HomeEmptyPlain` (day one), `02-HomeMidSetup`, `03-HomeSparse`. Home never shows a classic empty illustration; it shows the setup guide until setup is done or hidden. Panel segments that are empty are drawn in `HomeSparse` (Coming up ends with "That's all for now…", Done says "Nothing done yet. Your first check-off shows up here."). See [Dashboard States](dashboard-states.md).

### 2.2 Docs

Drawn in the kit: `s01-docs/02-DocsEmpty`.

Earlier copy, for reference only: Pattern A, document-stack icon, "Your Document Vault is ready!", "Most homeowners start by uploading their insurance policy — it only takes 30 seconds.", CTA "+ Add First Document" (opens the add-from sheet).

### 2.3 Tasks

**No tasks yet** (not drawn in the kit):

| Element | Value |
|---|---|
| Pattern | A |
| Icon | Wrench and calendar |
| Headline | "Stay ahead of home repairs" |
| Subtitle | "We'll build a personalized maintenance plan based on your home's systems and climate. Add your first system to get started." |
| CTA | "+ Add a System" → Home profile → add system |

**All caught up:** drawn in the kit: `s02-tasks/03-TasksCaughtUp`. Shown when the user has tasks but none overdue or due in the visible window. A celebration; no CTA in the earlier spec.

### 2.4 Projects

Drawn in the kit: `s05-projects/02-ProjectsEmpty`.

Earlier intent, for reference only: Pattern B with two ghosted, non-interactive example projects (a bathroom renovation and a deck build with phases, progress and budget) and "+ Start a Project".

### 2.5 Settings

Settings is a static menu (kit `s07-settings-premium/01-SettingsHub`) and has no empty state.

---

## 3. Feature screens

### 3.1 Docs sub-screens

**Category with no documents** (Pattern C): folder icon, "No [category] documents yet", "Tap + to upload your first [category] document." Check `s01-docs/11-DocCategories` first.

**Search, no results** (Pattern C): magnifying glass, "No results found", "Try a different search term or browse by category." Check `s01-docs/08-Search` and `09-SearchResults` first.

### 3.2 Emergency Hub

Drawn in the kit: `s04-emergency/01-EmergencyEmpty` (the hub before anything is set up) and `03-ShutoffSetup`. The per-shutoff copy below is the earlier intent; use it only where the kit shows nothing.

| Item | Headline | Subtitle | CTA |
|---|---|---|---|
| Water | "Know your water shutoff" | "In a burst pipe emergency, every second counts. Add your water shutoff location so it's always one tap away." | "+ Add Water Shutoff" |
| Gas | "Locate your gas shutoff" | "Gas leaks are rare but serious. Document your shutoff valve location now so you're ready if it happens." | "+ Add Gas Shutoff" |
| Electrical | "Find your electrical panel" | "Whether it's a tripped breaker or an emergency, knowing your panel location saves time and stress." | "+ Add Electrical Panel" |

**Contacts, none yet** (Pattern C): phone icon, "No emergency contacts yet", "Tap + to add a plumber, electrician, or other pro." Check `08-EmergencyContacts` first.

**Insurance, none yet** (Pattern C): shield icon, "No insurance info yet", "Add your policy number and claims phone for quick access during emergencies." Check `11-InsuranceList` first.

### 3.3 Home profile

**Systems, none yet** (Pattern A): house-and-gear icon, "Add your home's systems", "Systems are the major components of your home — HVAC, plumbing, electrical, roofing, and more. Adding them unlocks personalized maintenance tasks and lifespan tracking.", CTA "+ Add First System". Check `s03-home-profile/03-HomeSystems` first; the scan flow (`04-ScanFlow`) is the kit's main way to add systems.

**Appliances, none yet** (Pattern C): appliance icon, "No appliances tracked yet", "Tap + to add your refrigerator, washer, or other appliances." Check `10-HomeAppliances` first.

**Item service history, none yet** (Pattern C): clock icon, "No service history yet", "Completed maintenance tasks for this system will appear here with cost and notes."

### 3.4 Project detail sections

Check `s05-projects/04-ProjectDetail` and the section screens (`06-PhasesEditor`, `08-BudgetTimeline`, `13-ProjectPhotos`, `17-ProjectNotes`, `18-ProjectDocs`) first.

| Section | Pattern | Headline | Line | CTA |
|---|---|---|---|---|
| Budget | Inline CTA card | "Track your project budget" | "Add line items to monitor spending against your budget. See totals, categories, and how actual costs compare to estimates." | "+ Start Tracking" |
| Photos | Inline CTA card | "Document your progress with before & after photos" | "Capture each phase of your project. Photos are saved to your project timeline." | "+ Add Photo" |
| Phases | C | "No phases defined yet" | "Break your project into phases like Planning, Demo, and Build to track progress." | — |
| Notes | C | "No notes yet" | "Jot down contractor quotes, material choices, or decisions as you go." | — |

### 3.5 Tasks sub-screens

**Task history, nothing done** (Pattern C): checklist icon, "No completed tasks yet", "Completed maintenance tasks will appear here with cost and notes." Check `s02-tasks/09-TaskHistory` first.

**Overdue filter, nothing overdue** (Pattern C, celebration): check icon in the done role, "Nothing overdue!", "You're on top of your home maintenance. Keep it up."

### 3.6 Notifications

Drawn in the kit: `s08-notifications/03-NotificationsEmpty` ("Nothing yet" with a "first ones to expect" list). The inbox's per-filter empty block is described in `design/SPRINT8_PREFLIGHT.md`. The earlier "All caught up!" copy is retired.

### 3.7 Settings sub-screens

**Turned-off reminders, none** (Pattern C; replaces "Dismissed tasks"): eye-off icon, "No turned-off reminders", "Reminders you turn off will appear here. You can turn them back on anytime." Check `s02-tasks/13-SettingsReminders` first.

---

## 4. Free plan limits

Limits are additive to normal content and empty states; they never replace them. Values live in one place, `apps/keystona/lib/features/subscription/models/free_limits.dart` (`FreeLimits`); copy that prints a number reads it from there.

| Resource | Free limit | Notes |
|---|---|---|
| Documents | 25 | The kit draws 50; Caleb set 25 (2026-11-18) |
| Projects | 2 total, whatever their status | Deleting one frees the slot. The kit's TierLimit sheet says "Finished projects don't count"; the code counts all projects, so that line needs to follow the code |
| Emergency contacts | 10 | 3 can be pinned to the Emergency page |
| Photos per system or appliance | 4 | Client-enforced only |

- **Approaching:** usage at or above 80% of a limit (`FreeLimits.warnShare`) turns the usage line amber, with words.
- **Reached:** the add button stays visible; tapping it opens the upgrade sheet instead of the form. The server enforces the same caps (SQLSTATE `KL001`), mapped to the same sheet. Drawn in the kit: `s00-foundation/04-TierLimit`.
- Existing content stays fully visible and usable.

The earlier limits (5 documents, 5 systems, 10 appliances, 1 project, 3 contacts) and the light-amber banner fill are retired.

---

## 5. Home panel segments

Home has no hidden-section model any more: Coming up, Insights and Done are segments of one panel ([Dashboard Spec](dashboard-spec.md), 4.6).

| Segment | When empty |
|---|---|
| Coming up | Sparse state: "That's all for now. Scan your roof, AC and appliances and their upkeep shows up here too." (kit `HomeSparse`) |
| Insights | Count shows 0 |
| Done | "Nothing done yet. Your first check-off shows up here." (kit `HomeSparse`) |
| Urgent banners | Not shown |

---

## 6. Offline

Home and Emergency work from the cache: Home shows the last snapshot under the offline banner ("You're offline", `EMERGENCY STILL WORKS · LAST SYNCED …`; kit `s06-home-tab/08-HomeOffline`), and Emergency Hub is fully offline.

For other screens with no cached data, the earlier intent is a connection-required state that takes priority over the normal empty state: wifi-off icon, "No internet connection", "Connect to load your data. Your Emergency Hub is still available offline.", button "Go to Emergency Hub". The screen refreshes on reconnect. Offline rules: [Error Handling](../engineering/error-handling.md).

---

## 7. Inventory

| Screen | Source |
|---|---|
| Home (day one, setup, sparse) | Kit: `HomeEmptyPlain`, `HomeMidSetup`, `HomeSparse` |
| Docs tab | Kit: `DocsEmpty` |
| Docs category, search | §3.1 (check the kit first) |
| Tasks, no tasks | §2.3 |
| Tasks, all caught up | Kit: `TasksCaughtUp` |
| Task history, overdue filter | §3.5 |
| Projects tab | Kit: `ProjectsEmpty` |
| Project budget, photos, phases, notes | §3.4 |
| Emergency Hub | Kit: `EmergencyEmpty`, `ShutoffSetup`; §3.2 |
| Emergency contacts, insurance | §3.2 |
| Home profile systems, appliances, history | §3.3 |
| Notifications | Kit: `NotificationsEmpty` |
| Settings → Turned-off reminders | §3.7 |
| Free plan limit | Kit: `TierLimit`; §4 |
| Offline | Kit: `HomeOffline`; §6 |
| Error with retry | Kit: `s00-foundation/02-ErrorRetry` |

---

## 8. Checklist

- [ ] The kit screen was checked first; if it draws the state, it was built as drawn.
- [ ] Otherwise the copy matches this catalog exactly.
- [ ] Centred; disappears with the first item.
- [ ] Colours and sizes from Aurora tokens (`tool/check_hardcoded.sh` passes).
- [ ] Limit states read `FreeLimits`; nothing hard-codes a number.
- [ ] Offline state wins over the content empty state where the screen has no cache.

---

## 9. Cross-references

| Topic | Where |
|---|---|
| Loading skeletons, errors, offline, upgrade sheet | [Error Handling](../engineering/error-handling.md) |
| Home setup guide | [Dashboard Spec](dashboard-spec.md), section 6 |
| Kit and tokens | `design/`, [design README](../design/README.md) |
