# Keystona: Home Tab States

The layouts the Home tab can take, how one is chosen, and what each shows. Section rules are in [Dashboard Spec](dashboard-spec.md).

Last reviewed: 2026-11-19 (moved from keystona-project-files/HomeTrack_Dashboard_States.md)

**Source of truth.** Each state is a kit screen in `design/screens/s06-home-tab/` (source in `design/source/`); copy and layout come from there. Selection logic is `HomeStateService.select` in `apps/keystona/lib/features/home/services/home_state_service.dart`. Where this document and the kit or code disagree, the kit and code win.

---

## 1. Principles

- **The hero never changes colour.** The coral Home Health card stays coral and the score number stays white in every state. Urgency comes from content: the overdue count, the overdue card, banners, the subtitle and the trend.
- **Data speaks, chrome doesn't.** No tinted backgrounds, no flashing. Every status colour comes with words (`6 DAYS OVERDUE`, `RENEWS TOMORROW`, `1 AGING`).
- **No seasonal theming.** The season shows only in the subtitle and the Insights panel.
- **No celebration for perfection.** A score of 100 is a calm dashboard with nothing to act on.

---

## 2. States

Seven data states plus an offline overlay. Exactly one data state applies; offline is a flag on top of it.

| # | State | Kit screen | Condition |
|---|---|---|---|
| 1 | Day one | `01-HomeEmptyPlain` | Setup guide not hidden, no systems or appliances, no documents, no complete shutoff |
| 2 | Mid-setup | `02-HomeMidSetup` | Setup guide active, more than 2 steps left |
| 3 | Sparse | `03-HomeSparse` | Setup guide active, 1 or 2 steps left |
| 4 | Healthy (main) | `04-Tabbed` | None of the others; at most one overdue task, and a score above 70 if one is overdue |
| 5 | Needs attention | `05-HomeNeedsAttention` | 2+ overdue tasks, or 1 overdue with a score of 70 or less |
| 6 | At risk | `06-HomeAtRisk` | Score under 40 with at least one overdue task |
| 7 | Returning | `07-HomeReturning` | Last app open more than 30 days ago, setup guide not active |
| — | Offline (overlay) | `08-HomeOffline` | No connection; shows the cached snapshot of whichever state applies |

"Setup guide active" means not hidden and at least one step left. A withheld score (first 30 days) never counts as at risk or needs attention by score; overdue counts still apply.

### 2.1 Selection order (first match wins)

1. **Returning** if the setup guide is not active, a property exists, and `now - last_app_open > 30 days`.
2. **Day one** if the guide is not hidden and nothing has been added (systems, appliances, documents, complete shutoffs all zero).
3. **Mid-setup** or **Sparse** if the guide is active (more than 2 steps left = mid-setup).
4. **At risk** if the score is shown, below 40, and at least one task is overdue.
5. **Needs attention** if 2+ tasks are overdue, or the score is shown, 70 or less, and one task is overdue.
6. **Healthy** otherwise.

---

## 3. State details

### 3.1 Day one (`HomeEmptyPlain`)

- Header: "Welcome, Caleb." with the address as the subtitle.
- No coral hero: a dashed empty score card ("Add your systems to get your score").
- `GET SET UP` · "Three steps to your first score" · "About 6 minutes. Your reminders and what to do next fill in as you go." · progress bar `0 OF 3 DONE`.
- Three steps: systems, one document, emergency shutoffs. A cobalt button names the next step ("Start with your systems").
- No quick actions, no banners, no panel.

### 3.2 Mid-setup (`HomeMidSetup`)

- Subtitle "Let's set up your home".
- Coral hero with the dash and `FIRST 30 DAYS`; pillar numbers show (`MAINT 0 · DOCS 0 · EMERG 20`); the "Your home" row reads "Your home · 2 systems" with `+ ADD MORE`.
- `SET UP YOUR HOME`: the 4-step card ("1 of 4 done", `ABOUT 6 MIN LEFT`), then "Hide the setup guide".
- Quick actions. No banners, no panel.

### 3.3 Sparse (`HomeSparse`)

- Subtitle from the normal hierarchy (often seasonal: "Fall prep season — 2 tasks on deck").
- Hero with the dash and `DAY 19 OF 30`.
- `FINISH SETTING UP` with "Hide": one row, "2 steps left · about 3 min", `NEXT · …`.
- Quick actions and the panel. Coming up ends with "That's all for now. Scan your roof, AC and appliances and their upkeep shows up here too."; Done is empty ("Nothing done yet. Your first check-off shows up here.").

### 3.4 Healthy (`Tabbed`)

The main screen.

- Normal greeting and subtitle.
- Hero with the score and trend (`82 ↗ +4`).
- If exactly one task is overdue: `DO THIS NEXT` card with Mark done / Not now and a "1 more · …" row.
- Banners if any, quick actions, the panel (`Coming up · 5 | Insights · 3 | Done · 4`).

On a clean day this is header, hero, quick actions and the panel.

### 3.5 Needs attention (`HomeNeedsAttention`)

- Subtitle "3 tasks need attention".
- Hero with the score and a falling trend (`61 ↘ −9`).
- `3 OVERDUE` card: the most overdue task large with Mark done / Snooze, up to 2 compact rows (`4 DAYS`), "Review all 3 overdue" (outline). Not dismissible; it disappears when the last overdue task is resolved.
- Banners (for example insurance `RENEWS TOMORROW`), quick actions, the panel.

### 3.6 At risk (`HomeAtRisk`)

Same structure as Needs attention, with:

- Subtitle in coral: "Your home needs attention — 8 tasks overdue".
- `+ 5 MORE OVERDUE` under the compact rows.
- **Quick wins** (4+ overdue, at least 3 with a time estimate): a lime-outline line, "Quick wins: the 3 shortest take 35 minutes together and get you back above 50." (the "back above 50" clause only when the score is under 50).
- "Review all 8 overdue" becomes a solid coral button (the only solid coral button on Home).
- Usually two banners (insurance and emergency info).

The structure does not change at this level: no red background, no alarm UI.

### 3.7 Returning (`HomeReturning`)

- Greeting "Welcome back, Caleb."; subtitle "3 tasks came due while you were away".
- `WHILE YOU WERE AWAY · OCT 4 → DEC 12` with a `NEW` key: up to 5 rows with lime dots (tasks that came due, warranties that ended, projects that finished). No overdue card.
- Banners, a cobalt "Catch up on 3 tasks" button (opens Tasks), quick actions, the panel.
- One session only: `profiles.last_app_open` is updated after the first render, and Catch up marks the list seen.

### 3.8 Offline overlay (`HomeOffline`)

- Top banner: "You're offline" with `EMERGENCY STILL WORKS · LAST SYNCED 2:14 PM` (white bar, amber rule, no tinted fill).
- The cached snapshot of the current state.
- Mark done still works: it is queued on the phone, the button turns lime with "Done · will sync", and it syncs on reconnect. The card notes `YOU CAN STILL CHECK THINGS OFF · THEY SYNC LATER`.
- Scan and Add task are dimmed; tapping them shows a snackbar. Emergency stays live.
- When the connection returns the banner goes away, the queue replays, and Home refreshes.

---

## 4. Section visibility

Y = shown, - = hidden, o = when there is data.

| Section | Day one | Mid-setup | Sparse | Healthy | Needs attention | At risk | Returning | Offline |
|---|---|---|---|---|---|---|---|---|
| Header + bell | Y (Welcome) | Y | Y | Y | Y | Y (coral subtitle) | Y (Welcome back) | Y |
| Offline banner | - | - | - | - | - | - | - | Y |
| Hero | dashed empty card | coral, dash | coral, dash | coral, score | coral | coral | coral | coral (cached) |
| Setup checklist (full) | Y (3 steps) | Y (4 steps) | - | - | - | - | - | - |
| Setup one-liner | - | - | Y | - | - | - | - | - |
| Do this next | - | - | - | o (1 overdue) | - | - | - | o |
| Overdue card | - | - | - | - | Y | Y | - | o |
| Quick wins | - | - | - | - | - | o | - | - |
| While you were away + Catch up | - | - | - | - | - | - | Y | - |
| Urgent banners (max 2) | - | - | - | o | o | o | o | o |
| Quick actions | - | Y | Y | Y | Y | Y | Y | Y (Scan, Add task dimmed) |
| Coming up / Insights / Done panel | - | - | Y | Y | Y | Y | Y | Y |

---

## 5. Hero rules across states

**Never changes:** the coral background, the white score, ring positions (outer Maintenance, middle Documents, inner Emergency), the layout (eyebrow, score and trend, pillar line, "Your home" row).

**Changes:**

| Element | Rule |
|---|---|
| Score vs dash | Dash for the first 30 days (`FIRST 30 DAYS` to day 7, then `DAY n OF 30`); the number after |
| Trend | Hidden while the score is withheld; then `↗ +n`, `↘ −n` or `→ 0` (change since 30 days ago) |
| Ring fill | The three pillar scores |
| Pillar line | `MAINT n · DOCS n · EMERG n` |
| "Your home" row | Counts, `1 AGING` when items near end of life, `+ ADD MORE` during setup |

Dropped from the earlier spec: score colours by threshold (green/amber/red), the momentum and weather pills, per-pillar tone labels.

---

## 6. Overdue card and banners

| | Overdue card / Do this next | Urgent banners |
|---|---|---|
| Shows | Overdue maintenance tasks only | Insurance ending or ended, emergency info missing, freeze (no weather source yet) |
| Position | State block, above banners | Below the state block, above quick actions |
| Dismissible | No; goes when the last overdue task is resolved | × hides for the session; returns on next open if still true |
| Content | Most overdue task large, up to 2 rows, "+ N more", review button | One card each, up to 2 stacked, no auto-cycling |
| Tap | Task detail; review button opens Tasks | The related screen (insurance list, Emergency Hub) |
| Colour | Coral outline, coral day pills with words | Left border and dot: coral for act now (expired insurance, freeze), amber for soon (renewal, emergency info) |

---

## 7. Setup guide persistence

| Rule | Behaviour |
|---|---|
| Appears | First Home load after the property is created |
| Day one / mid-setup | Replaces the data sections |
| Sparse (1 or 2 steps left) | Shrinks to the one-line card above quick actions and the panel |
| All steps done | Disappears |
| "Hide the setup guide" / "Hide" | Disappears for good (`profiles.setup_guide_hidden_at`) |
| Later problem states | The guide does not come back |

The earlier "auto-dismiss after 30 days" and "2 of 3 data milestones" rules are not implemented; the guide ends when its steps are done or the user hides it.

---

## 8. Transitions

```
Day one ──first item added──▶ Mid-setup ──2 steps left──▶ Sparse ──done or hidden──▶ Healthy / Needs attention / At risk
                                                                                           ▲           │
                                                                                           └── tasks resolved or overdue ──┘
Returning: replaces the state block for one session after 30+ days away (setup guide not active).
Offline:   overlays any state while disconnected.
```

**Motion (A8).** Swaps between the setup layouts crossfade while the height glides. When a step finishes while Home is the tab on screen (pages pushed on Home's branch count), the layout that shows after the change plays it: the bar segment lays in and the check pops (card), the ring fills from the old fraction (one-liner). The last step shows "Your home is set up." (keystone drop, rise, success haptic) for a moment, then Home crossfades to its normal layout. The first load, a change that lands while another tab is active, a step that already played this session and Reduce Motion show the end state at once. Writes that change a step (systems, appliances, documents, shutoffs) invalidate `homeProvider`.

---

## 9. Verification checklist

- [ ] Day one: dashed empty card, 3 steps, cobalt next-step button, no quick actions.
- [ ] Mid-setup: coral hero with dash, 4-step card, "Hide the setup guide".
- [ ] Sparse: one-liner card with Hide, panel with the "That's all for now" note.
- [ ] Healthy: "Do this next" only with exactly one overdue task.
- [ ] Needs attention: overdue card with up to 2 rows and "Review all N overdue"; not dismissible.
- [ ] At risk: coral subtitle, Quick wins, solid coral review button.
- [ ] Returning: "Welcome back", away list with lime dots, Catch up; once per session.
- [ ] Offline: banner, Scan and Add task dimmed with snackbar, Mark done queued as "Done · will sync".
- [ ] Hero stays coral with a white score in every state.
- [ ] Banners stack (max 2) and hide for the session only.

Tests: `apps/keystona/test/features/home/` (state truth table, subtitle and greeting, score display, insights, away and quick wins, setup and problem states, offline store).

---

## 10. Cross-references

| Topic | Where |
|---|---|
| Section rules | [Dashboard Spec](dashboard-spec.md) |
| Score formula, 30-day withholding, trend | [Health Score Algorithm](health-score-algorithm.md) |
| Empty states | [Empty States Catalog](empty-states-catalog.md) |
| Offline and loading | [Error Handling](../engineering/error-handling.md) |
| Behaviour notes | `design/Keystona_Implementation_Notes.md`, "Home tab states" |
