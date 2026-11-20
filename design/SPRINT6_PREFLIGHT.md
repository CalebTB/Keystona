# Sprint 6 (Home tab) pre-flight

Read-only research, 2026-10-29. Sources: BUILD_ORDER Sprint 6 (lines 315-333), the 8 PNGs in `design/screens/s06-home-tab/` (all viewed), the 8 `design/source/*.dc.html` (read, stripped to copy/links/logic), Implementation_Notes "Home tab states", `docs/product/dashboard-spec.md` (§4.1, §10, §11), `docs/product/dashboard-states.md` (§2-3), `docs/product/health-score-algorithm.md`, the legacy `lib/features/home`, and the LIVE schema (information_schema, pg_proc, enum_range on `hmvsiiicjwygayekwaor`, SELECT only; nothing applied).

Kit-wide facts
- All 8 are static mocks, 390 pt wide, "today" is Oct 4/5 (other dates per state). Tab bar drawn with Home active (coral). Page background paper, mono eyebrows, 3 quick-action circles (Scan, Emergency coral outline, Add task).
- Tabbed (2.2) is the healthy main screen ("Option H, one panel"): the three old sections (Coming up, Why your score, Done) are ONE segmented panel `Coming up · N | Insights · N | Done · N`. The Dashboard Spec's separate Insights / Coming Up / Completed sections and the "Needs Attention card" between Insights and Coming Up are superseded by the PNGs.
- Order of sections (all data states): header (date, greeting, subtitle, bell) -> coral Home Health hero (with "Your home" row inside the same card) -> [state block] -> [banners] -> quick actions -> segmented panel.
- Same markup in 5 screens: `HomeHero`, `QuickActions`, `ThisWeekPanel`, header. Only the state block (setup / Do this next / Overdue / While you were away) and banners vary.

---

## 1. Per screen

### 2.1 HomeEmptyPlain (day one, 0 of 3)
- Header: `SUN · OCT 4`, "Welcome, Caleb." (NOT "Good morning"), sub = address "1428 Elm Hollow" (plain, not mono-uppercase in the PNG).
- No coral hero and no quick actions. A dashed, empty score card: ghost 3-ring, eyebrow `HOME HEALTH`, a grey dash, "Add your systems to get your score".
- `GET SET UP` eyebrow, H2 "Three steps to your first score" (all done: "Your home is set up."), sub "About 6 minutes. Your reminders and what to do next fill in as you go." (done: "Your score, reminders and history are live. Keystona keeps them up to date from here."), 3-segment bar + `0 OF 3 DONE`.
- 3 rows (circle, name, mono meta, chevron): "Add your home's systems" `HVAC, WATER HEATER, ROOF · 3 MIN`; "Add one document" `A WARRANTY OR INSPECTION · 1 MIN`; "Set up emergency shutoffs" `WATER, GAS, ELECTRIC · 2 MIN`. Next undone circle cobalt ring; done = olive filled check + strikethrough.
- Cobalt full-width CTA = next step label ("Start with your systems" / "Add a document" / "Set up your shutoffs"); at 3 of 3: link "See my home".
- The HTML draws a ghost copy of the full dashboard behind (opacity 0.3 + 0.12 per step, greyscale fades) that "gains color as you go". The PNG shows no ghost behind; follow the PNG (no ghost), see D9.
- Note: the HTML toggle (tap the circle to mark done) is a prototype device; in the app steps complete from real data.

### 2.24 HomeMidSetup
- Header: `MON · OCT 5`, "Good morning, Caleb.", sub "Let's set up your home", bell with red dot (-> Notifications).
- Coral hero with empty state: rings, white dash, mono `FIRST 30 DAYS`, `MAINT 0 · DOCS 0 · EMERG 20`; the "Your home" row reads "Your home · 2 systems" + `+ ADD MORE`.
- `SET UP YOUR HOME` (pulse dot, coral eyebrow) + coral-outline card: "1 of 4 done" + `ABOUT 6 MIN LEFT`, 4-segment bar (olive done, cobalt part-fill for partly done, outline rest), helper "Each step fills a ring above. Your score shows up after 30 days." 4 rows: 1 "Scan your systems" `FURNACE + WATER HEATER ADDED` (done, lime check, strikethrough, olive meta) -> HomeSystems; 2 "Review your reminders" `WE SUGGESTED 24 · 2 MIN` (coral numbered circle = the step to do now) -> TaskReview; 3 "Find your shutoffs" `WATER DONE · GAS AND ELECTRIC LEFT` (partly-done ring, cobalt meta) -> EmergencyHub; 4 "Add one document" `YOUR INSPECTION REPORT IS A GOOD FIRST ONE` -> AddDocument. Below: grey link "Hide the setup guide".
- Quick actions below the setup card. No segmented panel, no banners.
- Steps here are 4 and different from day-one's 3 (see conflict C1).

### 2.25 HomeSparse (checklist nearly done, little data)
- `SAT · OCT 24`, sub "Fall prep season — 2 tasks on deck" (seasonal subtitle).
- Hero: dash + `DAY 19 OF 30`, `MAINT 100 · DOCS 27 · EMERG 20`.
- `FINISH SETTING UP` + "Hide" link: ONE row card with a partly-done ring "2 steps left · about 3 min", mono `NEXT · FIND YOUR GAS AND ELECTRIC SHUTOFFS` -> EmergencyHub.
- Quick actions, then the panel: `Coming up · 2` (Replace HVAC air filter `IN 12 DAYS · 15 MIN · $25` OCT 17; Flush water heater sediment `IN 3 WEEKS · 45 MIN` OCT 26; footer note "That's all for now. Scan your roof, AC and appliances and their upkeep shows up here too." instead of "See all"), `Insights · 1` (Emergency info card "2 of 3 shutoffs missing / Know where they are before you need them"), `Done · 0` ("Nothing done yet. Your first check-off shows up here.").
- No "Do this next" card (nothing overdue).

### 2.2 Tabbed (healthy main)
- `SUN · OCT 4`, "Good morning, Caleb.", sub "2 things need attention" (the PNG is the healthy state yet shows an overdue task, so the subtitle counts overdue 1 + insurance banner 1; see C3).
- Hero: score 82 white, `↗ +4`, `MAINT 78 · DOCS 91 · EMERG 80`, 3 rings; row "Your home · 5 systems · 5 appliances" + yellow dot `1 AGING`. Tap -> HomeProfile (both).
- `DO THIS NEXT` (pulse, coral eyebrow) coral-outline card: item icon tile, coral outline pill `6 DAYS OVERDUE`, title "Clean gutters & downspouts", consequence line "Clogged gutters overflow ... risks about $200 in repairs." (needs a field, see G5), mono `45 MIN · DIY · LADDER + GLOVES`, cobalt "Mark done" (-> TaskDoneQuick) + outline "Not now" (-> TaskSkip), divider, row "1 more · Insurance renews in 9 days" + chevron (the next-most-urgent item across kinds, tap `#`).
- Quick actions. Panel: `Coming up · 5` (3 rows: first row has the navy outline "today" treatment with `TODAY` pill; others `OCT 7`, `OCT 13`; "See all 5 tasks" coral link -> Tasks), `Insights · 3` (3 cards: `DUE SOON` Water heater nearing end of life "12 of 15 years · start pricing"; `SEASONAL · 3 OF 7` Fall prep checklist; `IN 45 DAYS` Dishwasher warranty ending), `Done · 4` (4 plain rows with date).

### 2.26 HomeNeedsAttention (score 40-70)
- `MON · OCT 12`, sub "3 tasks need attention". Hero 61 `↘ −9`, `MAINT 48 · DOCS 91 · EMERG 80`.
- Section `3 OVERDUE` (pulse) = coral-outline card: top item large (pill `6 DAYS OVERDUE`, title, consequence, cobalt "Mark done" + outline "Snooze"), then 2 compact rows (`FURNACE · 15 MIN · $25` `4 DAYS`; `SAFETY · 10 MIN` `2 DAYS`, coral right label) and cobalt/coral link-button "Review all 3 overdue" -> Tasks.
- Urgent banner (separate card, coral left border, `RENEWS TOMORROW` "Home insurance · Statewide Mutual / Upload the new declarations page", x hides for the session) -> InsuranceList.
- Quick actions, panel: Coming up · 4 (3 rows + "See all 4 tasks"), Insights · 3, Done · 2 (the Done list HTML shows 4 static rows; demo).

### 2.27 HomeAtRisk (score < 40)
- `MON · NOV 16`, sub "Your home needs attention — 8 tasks overdue" in coral text (only state with a coral subtitle). Hero 34 `↘ −27`, `MAINT 18 · DOCS 52 · EMERG 40`.
- `8 OVERDUE` card: same as 2.26 but 2 compact rows then mono `+ 5 MORE OVERDUE`, then a lime-outline "Quick wins:" card (bolt icon) "the 3 shortest take 35 minutes together and get you back above 50." and a SOLID CORAL "Review all 8 overdue >" button (the only coral button). `41 DAYS OVERDUE` pill.
- TWO banners: insurance (coral left border, `NO NEW POLICY SINCE OCT 13`, "Upload the renewal or call your agent") and emergency (amber left border, `EMERGENCY INFO` "2 of 3 shutoffs missing / Gas and electric aren't set up"). Each with x.
- Panel: Coming up · 3, Insights · 4, Done · 0 (empty-text variant is not drawn here; reuse Sparse's).

### 2.28 HomeReturning (30+ days away)
- `SAT · DEC 12`, "Welcome back, Caleb." (greeting replaced), sub "3 tasks came due while you were away". Hero 64 `↘ −18`.
- NO "Do this next" / overdue card. Instead `WHILE YOU WERE AWAY · OCT 4 -> DEC 12` with `NEW` key (lime dot) and a list of 5 rows, each with a lime ringed dot on the left edge: 3 overdue tasks (`CAME DUE NOV 1 · 45 MIN`, right `41 DAYS` coral), "Washer warranty ended" `DEC 9 · HALDEN · NOTHING TO DO` `ENDED` (grey) -> DocDetail, "Bath renovation finished" `NOV 6 · $14,120 OF $14,500 · ON BUDGET` `DONE` (olive) -> ProjectDetail.
- Freeze banner (coral left border): `FREEZE TONIGHT · 24°F` "Drain the outdoor faucets before dark / Takes 10 minutes · shutoff is in the basement" (weather source, G9).
- Cobalt full-width "Catch up on 3 tasks >" -> Tasks. Then quick actions + panel (Coming up · 3, Insights · 2, Done · 6).
- The score `64 ↘ −18` here implies a tiny drop; fine, data-driven.

### 2.29 HomeOffline
- Top banner (white bar, amber rule, amber-deep text): "You're offline" + mono `EMERGENCY STILL WORKS · LAST SYNCED 2:14 PM` (existing `OfflineBanner(lastSynced:)` in core already matches).
- Same as Tabbed (82, `↗ +4`, "Do this next"), but: consequence line shortened, no "1 more" row, the card has a mono note `YOU CAN STILL CHECK THINGS OFF · THEY SYNC LATER`; Scan and Add task circles are dimmed (disabled, tap -> snackbar), Emergency stays live. HTML states: Mark done turns lime with `Done · will sync` (label `{{doneLabel}}`), a toast `{{toastText}}` (dark snackbar) appears on tapping Scan/Add task. Exact toast copy and the doneNote text are in the script (not drawn in the PNG): read `HomeOffline.dc.html` `<script>` when building.
- Everything else read-only from cache.

---

## 2. Conflicts and ambiguities (PNG wins)

| # | Conflict | Decision |
|---|---|---|
| C1 | Day one has 3 steps (systems, document, shutoffs; 2.1) but MidSetup has 4 (systems, reminders, shutoffs, document; 2.24); Dashboard Spec §11.3 has 4 (systems, review tasks, document, emergency). | Follow the PNGs: build ONE checklist model with 4 steps; day one = the same 4 with the "reminders" step hidden until systems exist? Not drawn. Recommend: show 3 steps on day one (nothing to review yet) and add "Review your reminders" as soon as the first system exists. Decision D3. |
| C2 | CLAUDE.md "one coral surface per screen" vs PNGs: coral hero + coral-outline "Do this next"/overdue card + coral Emergency circle + coral link text. | Follow the PNGs. The hero is the coral SURFACE; the others are outlines/text. At Risk adds a solid coral button (only there). |
| C3 | Spec: score number green when healthy, amber 40-70, red <40; hero background never changes. Kit: score is white on coral in all states (Implementation_Notes agrees: "The coral hero card never changes color ... score number stays white"). | White always. Urgency from content. |
| C4 | Spec: Needs Attention card sits between Insights and Coming Up; kit puts the overdue card above quick actions and the panel merges Insights. | Kit. |
| C5 | Spec: "Needs attention" card not dismissible; kit also not dismissible. Banners: spec auto-cycles one banner; kit shows ALL banners stacked (1 in NeedsAttention, 2 in AtRisk) each with x (hide for session, Implementation_Notes). | Kit (stacked, session-only hide). Max stack count undefined, recommend 2. |
| C6 | Tabbed button "Not now" (-> TaskSkip) vs NeedsAttention/AtRisk/Offline "Snooze". | Different copy for the same slot. Recommend "Snooze" everywhere only if a snooze exists (G4); otherwise keep "Not now" = existing skip flow. D6. |
| C7 | Greeting: spec has morning/afternoon/evening; every kit frame says "Good morning" (Welcome on day one, Welcome back for returning). Spec table lists both 5 PM-9:59 PM and 10 PM-4:59 AM as "Good evening". | Time-based per the spec; "Welcome, {name}." only on day-one-plain; "Welcome back, {name}." returning. |
| C8 | Subtitle priority per spec (overdue count; one overdue -> name it "HVAC filter is 3 days overdue"; project "58% complete"; seasonal; generic >70). Kit: Tabbed (healthy) says "2 things need attention" counting overdue + banner; Sparse = seasonal; AtRisk = "Your home needs attention - N tasks overdue" (coral); Returning = "N tasks came due while you were away". | Implement in one pure `HomeSubtitle` service; "things" = overdue tasks + urgent banners (D7). Spec's project subtitle needs Projects data (now available); recommend include. |
| C9 | Spec §3.4 Healthy = score >= 71 AND 0 overdue; the Tabbed PNG (the healthy main) has 1 overdue task and 82. | Healthy-vs-NeedsAttention is a copy/tone difference only in the kit. See state logic, D5. |
| C10 | Hero meta: spec has momentum + weather pills; kit has `MAINT · DOCS · EMERG` numbers + trend + "Your home" row inside the card. Spec rings colours (green/gold/blue); kit: white/pink translucent rings on coral. | Kit. |
| C11 | Spec day-one hero shows score "0" and "Let's build your score!"; kit: dash, and 2.1 shows a dashed empty card with no coral at all, while 2.24/2.25 show the coral hero with a dash. | Kit: 2.1 dashed card (0 systems AND 0 docs? see state rule); 2.24+ coral hero. |
| C12 | Spec "30-day score threshold": dash + `FIRST 30 DAYS` / `DAY 19 OF 30` (kit). Spec says no trend arrow under 30 days; kit matches. Note the maintenance pillar is `100` in Sparse while its overall dash. | OK. Emergency 20 in MidSetup with water shutoff done (1 of 3 x 60% = 20; matches the algorithm: 1/3*100*0.6=20). DOCS 27 with 1 baseline doc? (1/3*80=26.7 -> 27; matches). Good sanity check for the service. |
| C13 | Spec bell/settings gear in hero; kit: gear gone, bell (Notifications) top right with red dot. Spec: tap hero -> Home Profile. | Kit. |
| C14 | Banner x button "Hide for now" (aria) vs spec "Dismiss". Session-only. | Session-only hide in memory (a keep-alive provider reset on sign-out, listed in `tool/keepalive_allowlist.txt`). |
| C15 | Offline: spec amber banner "You're offline — Emergency Hub is still available"; kit copy "You're offline" + mono "EMERGENCY STILL WORKS · LAST SYNCED 2:14 PM". | Kit. `OfflineBanner` already matches the kit. |

---

## 3. Legacy and reusable code

### 3.1 Replaced (Home tab only)
| File | Lines | Does | Fate |
|---|---|---|---|
| `features/home/screens/home_screen.dart` | 738 | Whole old Home: greeting, `_ScoreHero`, `_QuickActionsRow`, `_YourHomeSection`, overdue `TaskListCard`, `_ComingUpSection`, `TrialBanner`, skeleton (`_DashboardSkeleton`), error | Replace entirely (split into widgets; delete the private legacy sections) |
| `features/home/providers/dashboard_provider.dart` (+ `.g.dart` 71) | 166 | `DashboardNotifier` (keepAlive) assembling name, property, maintenance score, overdue, upcoming (max 5), counts directly from `homeProfileProvider`, `homeHealthScoreProvider`, `maintenanceTasksProvider`, `SupabaseService.client.auth` | Replace with a repository-backed provider (rule: data access behind an interface; it reads `SupabaseService` for the name today) |
Total hand-written to replace: 904 lines. Router: `app_router.dart:418` `GoRoute(path: AppRoutes.home, builder: HomeScreen)` has nested Home-branch routes (systems, etc.); the route itself stays.

### 3.2 Shared with Sprint 3 and Sprint 2: keep, reuse, do not edit
- `lib/features/home_profile/**` (Home profile, systems, appliances, lifespan, edit; all Sprint 3). Home tab links INTO it (`AppRoutes` for HomeProfile, HomeSystems). Reuse: `homeProfileProvider` (property + `systemCount` + `applianceCount`), `HealthRing` (`widgets/home_profile/health_ring.dart`, 80 lines: check whether it fits the hero or build the hero ring in this sprint), `home_profile_overview.dart`, `systemsProvider` / `appliancesProvider` for the "1 AGING" count (`ItemLifespan`, `lifespan/*`: aging band logic; Sprint 3 FOLLOW_UPS: "aging 75-90% vs 90%+ still open").
- `lib/core/theme/aurora_home_{a,b,c,shared}.dart` (672 lines): Sprint 3 tokens. Do not edit. Sprint 6 adds `aurora_home_tab_*.dart` only.
- `features/maintenance/**` (Sprint 2, live): `maintenanceTasksProvider`, `MaintenanceTask` model, `TaskStatus`, `homeHealthScoreProvider` + `HomeHealthScore` model (+ freezed), `task_detail_provider.dart` (`logCompletion`, `undoCompletion`), `quick_completion`/`task_quick_done.dart` (the "Nice, it's done" sheet = TaskDoneQuick), `task_skip_sheet.dart` (TaskSkip), `TaskOverdueCard` / `TaskRowTile` / `TaskListCard` / `tasks_caught_up_*` in `widgets/tasks_tab/` (the Tasks tab already has the overdue card and rows; reuse for visual parity or extract), `tasksTodayProvider`, `tasks_tab_provider.dart`, `just_done_provider.dart`, `home_reminders_screen.dart`. `core/widgets/aurora/aurora_task_row.dart` (189) is the shared Aurora task row with long-press menu (Implementation_Notes: long-press on Home rows too).
- `features/emergency/**` (Sprint 4): `EmergencyHubNotifier` (shutoff completeness), `InsurancePolicies` (insurance expiry), `onlineStatusProvider` (connectivity, `emergency/providers/online_status_provider.dart`), `emergency_cache_store.dart` (has `last_synced_at`, usable for "LAST SYNCED"), `EmergencyContact` list.
- `features/documents/**` (Sprint 1): `expiringDocumentsProvider` (`Future<List<ExpiringDocument>>`), `documentsProvider` for the docs pillar.
- `features/projects/**` (Sprint 5): `ProjectsNotifier` (`projectsProvider`), `ProjectsRepository` (Sprint 5 contract). Needed for the active-project subtitle and "Bath renovation finished" in Returning. FOLLOW_UPS line 108/348: "Home project card omitted until Sprint 6", but the kit draws NO project card on Home; only the subtitle and the Returning row use projects.
- `features/onboarding/**`: `checklist_screen.dart` (the onboarding Day-1 checklist screen, `onboarding_provider`) and `profiles.onboarding_step`. The Home setup checklist is a separate widget; do not edit onboarding (Auth/onboarding sprint owns it).
- `core/widgets`: `offline_banner.dart` (already kit-correct; uses `isOnlineProvider` from `services/providers/service_providers.dart`), `error_view.dart`, `empty_state.dart`, `loading_skeleton_card.dart`, `snackbar_service.dart` (Undo snackbar), `trial_banner.dart` (legacy Home had it at the bottom; the kit draws none; see D11), `status_badge.dart`, `aurora/*` (button, card, chip, pressable, sheet, task_row), `upgrade_sheet.dart`.
- Tab shell `app_shell` and the tab bar (Sprint 0). Quick actions: Scan -> `ScanFlow` (Sprint 3 scan flow route), Emergency -> `EmergencyHub`, Add task -> `AddTask` (`task_form_screen.dart`).

### 3.3 What is missing in code
- No setup-checklist logic anywhere in Home (legacy `home_screen.dart` has none).
- No greeting/subtitle service, no state-selection service, no `last_app_open`, no hide-for-session store, no insights engine, no offline task-completion queue (no pending-sync storage; `shutoff`-only cache exists in emergency).
- Health score: RPC returns the maintenance pillar only (see schema). `HomeHealthScore` model has `score, trend, totalTasks, completed, overdue, upcoming`; the three-pillar numbers, "+4" delta value and "FIRST 30 DAYS/DAY 19" need new code.

---

## 4. Live schema check (read-only, 2026-10-29)

Tables used and verified present: `properties` (id, user_id, address_line1, city, state, zip_code, year_built, climate_zone, created_at, deleted_at ...), `profiles` (display_name, email, onboarding_completed, onboarding_step text, timezone, climate_zone, trial_*, subscription_tier ...), `maintenance_tasks` (id, property_id, name, description, instructions, category, linked_system_id, linked_appliance_id, due_date, status, difficulty, diy_or_pro, priority, estimated_minutes, tools_needed jsonb, supplies_needed jsonb, estimated_cost, notifications_enabled, notifications_off_at, season, climate_adjusted, deleted_at ...), `task_completions` (task_id, completed_date, due_date, ...), `task_skips` (exists), `utility_shutoffs` (utility_type, location_description, is_complete, last_verified_at ...), `shutoff_photos`, `emergency_contacts`, `insurance_info` (carrier, policy_number, claims_phone, effective_date, expiration_date, deleted_at), `documents`, `document_types`, `document_categories`, `systems`, `appliances` (expected_lifespan_*, installation_date/purchase_date, warranty_expiration), `projects` (+ `project_phases`, `project_steps`), `shutoff_local`.
Enums: `task_status` = scheduled, due, overdue, completed, skipped; `task_priority` = low, medium, high, critical; `task_origin` = system_generated, climate_triggered, seasonal, custom, one_time. RPC: `get_home_health_score(p_property_id uuid) returns json` (SECURITY DEFINER; checks `properties.user_id = auth.uid()`). Its only output: `score, trend, total_tasks, completed, overdue, upcoming`. It is the MAINTENANCE pillar only, 12-month window, trend 'improving/stable/declining' (+-5) over the composite of only maintenance.

Gaps (no migration applied)

| # | Need | Live state | Suggestion |
|---|---|---|---|
| G1 | Three-pillar composite `82`, `MAINT 78 · DOCS 91 · EMERG 80` | RPC returns maintenance only. Documents and emergency sub-scores have no RPC or view. FOLLOW_UPS L92: "wait for Sprint 6" | New RPC `get_home_score_breakdown(p_property_id)` returning `{maint, docs, emerg, composite, trend_delta, property_age_days}` mirroring the algorithm (docs: baseline 3 categories + bonus 4/doc up to 20 - insurance expired penalty 15; emergency: shutoffs 60% (location AND photo), contacts 25% (0/50/75/100), insurance 15%); the weights 50/30/20. Or compute docs/emerg client-side from providers (`EmergencyHubNotifier`, `documentsProvider`): cheaper, no migration, but duplicates logic. Needs Caleb's OK. D1. |
| G2 | Trend value `↗ +4` ("up 4 since September" aria) and `↘ −27` | RPC gives only a label (improving/stable/declining), no number; no history table. | The delta is derivable (current vs 30 days ago composite) inside the new RPC with the same period logic; no snapshot table needed. The arrow-less first 30 days rule: compute from `properties.created_at`. If the number is cut, show arrow + label only (D1). |
| G3 | `FIRST 30 DAYS` / `DAY 19 OF 30` | `properties.created_at` exists. | Derive: day = today - created_at + 1. Day 1-30 => dash. Same in RPC. |
| G4 | "Snooze" | No snooze: `task_skips` is skip-this-time; no `snoozed_until` on `maintenance_tasks`. | Either map Snooze/Not now to the existing skip flow ("Skip this time", Sprint 2) or add `snoozed_until date`. D6 recommends reuse skip. |
| G5 | Consequence line ("Skipping it risks about $200 in repairs") | `maintenance_tasks.description` exists (plain); `template_id` -> `maintenance_task_templates` (not inspected: may have `consequence`/`cost_of_skipping`). | Check `maintenance_task_templates` columns before the track starts; else show `description` only (kit's Offline shows the shorter text). |
| G6 | Mono meta `45 MIN · DIY · LADDER + GLOVES` / `FURNACE · 15 MIN · $25` | `estimated_minutes`, `diy_or_pro`, `tools_needed jsonb`, `estimated_cost`, `linked_system_id`/`appliance_id` all exist. | OK. |
| G7 | `last_app_open` (30+ day returning) | NOT in `profiles` (no `last_seen`/`last_app_open`); `auth.users.last_sign_in_at` not readable by the client and changes only on sign-in. | Add `profiles.last_app_open timestamptz` (additive) + update on dashboard load AFTER computing the state; or store locally (shared_preferences) per user: no migration, but lost on reinstall. D4. |
| G8 | "While you were away" items: tasks that came due since last open, a warranty that ended, a project that finished | Tasks: `due_date` between last_open and today (derivable). Warranty: `appliances.warranty_expiration` / `systems.warranty_expiration` (derivable), the kit's "Washer warranty ended ... HALDEN" shows brand. Project finished: `projects.status`, `actual_end_date`, `actual_spent`, `estimated_budget` (derivable). | OK, all derivable from existing columns; define "NEW" = since last open; shows one session only (in-memory + `last_app_open` updated after first render). |
| G9 | `FREEZE TONIGHT · 24°F` banner (weather) | No weather source or API; `properties.climate_zone` only; Notification_Priority spec has freeze warnings from a weather feed. | Not available. Build the banner widget; the data source is a stub (`throw UnimplementedError('freezeWarning() implemented by issue #N')`), list in FOLLOW_UPS. In the fixture/golden test only. D8. |
| G10 | Bell with unread count/dot, Notifications screen (`Notifications.dc.html`, kit link) | No `notifications`/`notification_log` table in the live schema; router has only `settingsNotifications` (settings screen). `Notifications.dc.html` and `NotificationsEmpty.dc.html` belong to a later sprint. | Show the bell always (no dot) and route to a stub, or hide until Sprint 8 (Notifications). D10. |
| G11 | Banner `RENEWS TOMORROW` / `NO NEW POLICY SINCE OCT 13` | `insurance_info.expiration_date` exists (derivable: days to expiry; "no new policy since" = expired + N days). | OK. Note the dismissal is session-only. Copy exact for the 3 variants (renews in N days, renews tomorrow, no new policy since); check `InsurancePolicies` model for the field names. |
| G12 | Emergency banner "2 of 3 shutoffs missing" | `utility_shutoffs` + `is_complete`; Sprint 4 `EmergencyHubNotifier` has completeness. | OK. |
| G13 | Insights (3 kinds drawn: DUE SOON appliance/system lifespan 12 of 15 yrs; SEASONAL 3 OF 7 fall prep; IN 45 DAYS warranty ending; plus Emergency info) | Spec rules INS-001..007 (lifespan >80%, docs expiring <=60 d, seasonal, emergency <50%, no tasks done 30 d, warranty <=90 d, 3+ done this week). Lifespan data from Sprint 3 (`lifespan/*`), seasonal from `maintenance_tasks.season`, warranty from `warranty_expiration`, docs from `expiringDocumentsProvider`. | Client-side `InsightsService` (pure). No new tables. Kit adds "Dishwasher warranty ending `IN 45 DAYS`" (spec says within 90). Ordering per spec priority; max 5 per spec (kit shows 3-4). |
| G14 | Done panel: "tasks done" list with date | `task_completions` (completed_date) joined to `maintenance_tasks.name`; the spec says the last 7 days. Kit counts 4/6/0/2 and shows "Oct 2, Oct 1, Sep 30, Sep 28" (spans > 7 days). | Use the last 30 days, newest first, max 4 rows? Needs a decision on the window: D12. Check an existing provider in Tasks tab ("tasks_done_this_week_row"). |
| G15 | Counts: `Coming up · 5`, "See all 5 tasks" | upcoming within 30 days (legacy provider: next 30 d, max 5 display). Kit: "Coming up · 5" = total count and 3 rows shown. | Use count of upcoming in the next 30 days; show 3 rows. Note legacy `take(5)` caps at 5, so a count > 5 is not possible today; change. |
| G16 | `1 AGING` chip and `5 systems · 5 appliances` | counts via `homeProfileProvider`; aging via Sprint 3 lifespan logic (75-90% = "aging"; open decision in Sprint 3). | Reuse Sprint 3's `lifespan_forecast.dart`/`appliance_lifespan.dart`; chip hidden when 0. |
| G17 | Setup checklist step completion | Derivable: systems (count of systems/appliances > 0), documents (count > 0), shutoffs (`utility_shutoffs.is_complete` per type), reminders review (`profiles.onboarding_step`? no flag; `task_review_screen.dart` exists in Sprint 2 and writes toggles via `notifications_enabled`/`notifications_off_at`, but there is no "reviewed" marker). "Hide the setup guide" + "Hide" need persistence. | Add `profiles.setup_guide_hidden_at` + `profiles.reminders_reviewed_at` (additive) or local prefs. D4. |
| G18 | Name for greeting | `profiles.display_name` exists; legacy used auth metadata `full_name` or email prefix. | Use `profiles.display_name` first name, fall back to metadata, then email prefix? never log. |
| G19 | Offline: queue "Mark done" on the phone and sync later | No local store for tasks; Projects and Sprint 4 did not queue. `connectivity_plus` is wired. | New small local queue (`TaskCompletionQueue`, shared_preferences or sqflite? sqflite not present; recommend JSON list in `SharedPreferences`, per user, sized small), replay on reconnect, idempotent (task_id + date). Cache the last Home snapshot (JSON) for "last synced". D5/D8. |
| G20 | RPC advisors, grants | `get_home_health_score` is SECURITY DEFINER with an explicit property ownership check (good). New RPCs must `REVOKE ... FROM PUBLIC, anon`. | Per CLAUDE.md. |

Existing issue spotted: `get_home_health_score` ignores `notifications_enabled` (turned-off reminders), see FOLLOW_UPS L37 ("should exclude turned-off reminders (2.6a)"); Implementation_Notes require exclusion from numerator AND denominator. The Home hero relies on it: fix in the same migration (D1). Also its overdue-in-12-months window counts tasks no matter their `notifications_enabled`. Another existing mismatch: the RPC counts the overdue as `due_date < CURRENT_DATE AND status NOT IN (completed, skipped) AND no completion`; the client counts `status == overdue OR dueDate < today`: same rule. The new `AtRisk` threshold (< 40) uses the composite, not the maintenance score.

---

## 5. State selection and section visibility

### 5.1 Inputs (one `HomeSnapshot` view-model built by a repository)
`firstName`, `property` (null = no home), `propertyAgeDays`, `counts{systems, appliances, documents, shutoffsComplete, contacts, reminders}`, `score{composite, maint, docs, emerg, delta, withheld(<30d)}`, `overdue[]` (sorted most overdue first), `upcoming[]`, `doneRecent[]`, `insights[]`, `banners[]` (insurance, emergency, freeze, document expiring), `setup{steps[], hidden}`, `lastAppOpen`, `away{tasksDue[], warrantyEnded[], projectsFinished[]}`, `online`, `lastSynced`, `activeProject`.

### 5.2 Selection order (first match wins; one pure `HomeStateService.select(snapshot)`)
1. `Offline` if `!online` AND a cached snapshot exists (overlay on whichever data state: it is the Tabbed layout + banner + disabled actions; it does NOT replace the data state, only adds the offline mode. Treat "offline" as a flag, not an exclusive state).
2. `Returning` if `now - lastAppOpen > 30 days` AND the property exists AND setup is not the active state. Overlay on the data state (the kit swaps the Do-this-next/overdue block for "While you were away" and adds Catch up). One session.
3. `EmptyPlain` if no systems AND no documents AND no shutoff complete AND setup not hidden (all counts 0).
4. `MidSetup` if setup not hidden AND steps done < total AND (steps remaining > 2). 
5. `Sparse` if setup not hidden AND steps remaining <= 2 (kit: "2 steps left") OR (propertyAgeDays < 30 and no overdue).
6. `AtRisk` if composite < 40 (score withheld counts as not at risk) AND overdue >= 1. Kit: 34 with 8 overdue. Spec says "multiple overdue".
7. `NeedsAttention` if overdue >= 2? (kit 3 overdue, 61) or composite 40-70 with >= 1 overdue. Spec: score 40-70, 1+ overdue.
8. `Healthy (Tabbed)` otherwise (including score >= 71 with 0-1 overdue, per PNG 82 + 1 overdue).
Ambiguities flagged: (a) 1 overdue + score >= 71 renders Tabbed ("Do this next" single card), but 1 overdue + score 40-70 is spec'd NeedsAttention (the card with "1 OVERDUE", "Review all 1 overdue" would be silly: recommend one component `OverdueCard` handling N=1 as "Do this next", N>=2 as "N OVERDUE"). (b) Returning on top of EmptyPlain makes no sense: require setup done. (c) Sparse vs MidSetup boundary: decided by checklist remaining steps. (d) 30-day score withholding applies to MidSetup, Sparse, and day 1-30 homes with otherwise normal data: show dash + `DAY n OF 30` even in Tabbed layouts. (e) Spec says "checklist hidden/completed => normal sections"; Sparse still shows a one-line setup card until done or hidden.

### 5.3 Section visibility matrix (Y = shown, - = hidden, o = optional / data-driven)

| Section | 2.1 Empty | 2.24 Mid | 2.25 Sparse | 2.2 Healthy | 2.26 Needs | 2.27 AtRisk | 2.28 Returning | 2.29 Offline |
|---|---|---|---|---|---|---|---|---|
| Header + bell | Y (Welcome) | Y | Y | Y | Y | Y (coral sub) | Y (Welcome back) | Y |
| Offline banner | - | - | - | - | - | - | - | Y |
| Hero | dashed empty card | coral, dash | coral, dash + DAY n | coral, score | coral | coral | coral | coral (cached) |
| "Your home" row in hero | - | Y (+ADD MORE) | Y | Y | Y | Y | Y | Y |
| Setup checklist (full) | Y (3-4 steps) | Y (4 steps) | - | - | - | - | - | - |
| Setup one-liner "N steps left" | - | - | Y | - | - | - | - | - |
| Do this next (1 overdue) | - | - | - | o (if 1 overdue) | - | - | - | o |
| Overdue card (N) | - | - | - | - | Y | Y | - | - |
| Quick wins | - | - | - | - | - | Y (>= 4 overdue?) | - | - |
| While you were away | - | - | - | - | - | - | Y | - |
| Catch up button | - | - | - | - | - | - | Y | - |
| Urgent banners | - | - | - | o | o (1) | o (2) | o (freeze) | - |
| Quick actions | - | Y | Y | Y | Y | Y | Y | Y (Scan/Add dimmed) |
| Segmented panel | - | - | Y | Y | Y | Y | Y | Y |
| Trial banner (legacy) | not drawn anywhere | | | | | | | |

---

## 6. Proposed tracks (disjoint file sets) and Foundation

All new code under `lib/features/home/` unless stated. The 904 legacy lines are deleted by Track A.

### Foundation (one agent, before tracks; needs Caleb's OK on D1, D4, D5, D10 and any router/core change)
1. Migration(s) (additive, rollback block, SQL test in `supabase/tests/`): `get_home_score_breakdown` RPC (or approve client-side compute; D1); exclusion of turned-off reminders from `get_home_health_score`; `profiles.last_app_open`, `profiles.setup_guide_hidden_at`, `profiles.reminders_reviewed_at` (D4); explicit `REVOKE ... FROM PUBLIC, anon`. Run advisors.
2. Contracts fixed by path and signature:
   - `models/home_snapshot.dart` (@freezed): `HomeSnapshot`, `HomeScore`, `SetupStep`, `HomeBanner`, `HomeInsight`, `AwayItem`.
   - `repositories/home_repository.dart` (abstract: `loadSnapshot()`, `markAppOpened()`, `hideSetupGuide()`), `supabase_home_repository.dart`, `providers/home_repository_provider.dart` (fake in tests).
   - `services/home_state_service.dart` (`HomeState`, `select`), `home_subtitle_service.dart`, `home_greeting.dart`, `setup_steps_service.dart`, `insights_service.dart`, `home_score_service.dart` (composite + 30-day withholding; mirrors the algorithm: weights 0.5/0.3/0.2), all `abstract final class`, static, pure.
   - `providers/home_provider.dart` (`@riverpod`, keepAlive, autoDispose elsewhere), `home_session_provider.dart` (hidden banners, away-seen, listed in `keepalive_allowlist.txt` with its test), `home_offline_queue.dart` (D5).
   - Shared widgets inside `features/home/widgets/shared/`: `HomeHeader`, `HomeHero` (rings painter, dash variant, trend), `HomeQuickActions`, `ThisWeekPanel`(+ `ComingUpList`, `InsightsList`, `DoneList`), `HomeBanner`, `HomeSkeleton`, `HomeErrorView`. New core widgets: none required (see 7).
   - Tokens: `core/theme/aurora_home_tab_a.dart` (Foundation, shared), Track B/C add their own `aurora_home_tab_b/c.dart`.
3. Fixtures: one `HomeSnapshot` fixture per state (kit numbers: 82/+4, 61/-9, 34/-27, 64/-18, dash states) in `test/support/home_fixtures.dart`, used by widget tests and goldens (BUILD_ORDER: "each state is a commit with a fixture and a golden test"; note CLAUDE.md says goldens do not exist yet: tests only).

### Track A: shell + main states (2.2 Tabbed, 2.29 Offline, header, hero, panel)
Owns `screens/home_screen.dart` (rewritten, thin), `widgets/shared/*`, `widgets/do_this_next_card.dart`, `widgets/offline/*`, `providers/home_provider.dart`; deletes `dashboard_provider.dart` and `.g.dart`. Offline = `OfflineBanner` + dim actions + queue integration (`home_offline_queue.dart`).

### Track B: setup states (2.1 EmptyPlain, 2.24 MidSetup, 2.25 Sparse)
Owns `widgets/setup/*` (`SetupChecklistCard`, `SetupStepRow`, `SetupOneLiner`, `EmptyScoreCard`, `GetSetUpPanel`), `services/setup_steps_service.dart` + tests. Consumes: `HomeHero` dash variant (Foundation), `HomeQuickActions`.

### Track C: problem states (2.26 NeedsAttention, 2.27 AtRisk, 2.28 Returning)
Owns `widgets/overdue/*` (`OverdueCard`, `OverdueRow`, `QuickWinsCard`), `widgets/away/*` (`WhileYouWereAway`, `AwayRow`, `CatchUpButton`), `widgets/banners/*` (insurance/emergency/freeze variants), `services/away_service.dart`, `services/quick_wins_service.dart`. Consumes: Foundation contracts.

Overlap risk: the three tracks all render inside `HomeScreen`; Track A writes only the screen shell + a `HomeBody` switch on `HomeState` with each state's slot filled by `widgets/<state>/home_<state>_body.dart` (fixed constructor `(HomeSnapshot snapshot)`, owned by B/C). Router: no new paths needed except a possible Notifications stub (D10). Cross-links to existing routes: HomeProfile, HomeSystems, TaskReview, EmergencyHub, AddDocument, DocDetail, ProjectDetail, TaskDetail, Tasks, InsuranceList, ScanFlow, AddTask; confirm each `AppRoutes` constant exists (grep) in Foundation.

### Tests (written by `keystona-qa-specialist`, NOT run until the end)
- Unit: `HomeStateService` truth table (all 8 + the ambiguities in 5.2), `HomeSubtitleService` (priority hierarchy and the returning variants), `HomeScoreService` (kit sanity: docs 27 from 1/3 baseline, emerg 20 from 1/3 shutoffs; composite weights; withheld <30 days; trend threshold +-5), `SetupStepsService`, `InsightsService` (INS-001..007, max 5, order), `AwayService`, `QuickWinsService` (3 shortest, minutes total, "back above 50" threshold maths), greeting by hour.
- Widget (responsive harness, fakes): one test per state with its fixture at curated viewports; position assertions (CTA full-width, Mark done left / Not now right, banner x at the right edge, hero chevron right, quick actions evenly spaced, tab bar), words-with-colour assertions, 44 pt targets, offline: Scan/Add task disabled + snackbar, Mark done queues and shows "Done · will sync", overdue card collapse animation (memory: 3-stage completion) then `onQuickComplete`.
- Provider: `home_session_provider` reset on sign-out (state-leak guard: `tool/check_state_leaks.sh`); optimistic Mark done (no `AsyncLoading`), rollback on failure; refresh invalidates siblings (tasks, score, projects).
- SQL: `supabase/tests/home_score_breakdown.sql` (BEGIN ... ROLLBACK; end with `select 'PASS'`), covering ownership (User B cannot read A's property), 30-day window, turned-off reminders excluded.
- End-of-sprint checks (CLAUDE.md step 3): analyze, full test, `tool/check_hardcoded.sh lib/features/home`, state-leak guard, duplicate router path grep, file sizes (`home_screen.dart` far under 1,000), advisors.

---

## 7. Router / shared widgets / approvals needed

- Router: none required. Possible: `AppRoutes.notifications` stub (G10, D10). Needs Caleb's OK.
- New core widgets: none proposed. Everything is Home-specific. Candidates to promote later: the 3-ring painter (also used by Home profile `health_ring.dart`: ask), `AuroraSegmentedControl` (check `core/widgets/aurora` first: not in the listing, Projects built its own `ProjectSegmentedControl`; recommend promoting it to core if it is the same widget: needs OK), mono section label (FOLLOW_UPS L141 already lists it as core-worthy).
- Migrations: G1, G2, G7, G17, exclusion fix. Need OK.

---

## 8. Decisions (D1..D13, each with recommended default)

| # | Decision | Recommended default |
|---|---|---|
| D1 | Source of the three-pillar score, per-pillar numbers and trend delta | New RPC `get_home_score_breakdown` mirroring the algorithm (+ turned-off-reminder exclusion fix in `get_home_health_score`); trend as a number from the composite, hidden under 30 days. Client keeps one `HomeScoreService` for display rules only. |
| D2 | Hero ring + dash for first 30 days | Follow the kit and the algorithm: dash + `FIRST 30 DAYS`/`DAY n OF 30`, rings fill from real pillars, no trend < 30 days. |
| D3 | Setup steps (3 on day one, 4 in MidSetup/Sparse; spec 4) | One 4-step model (systems, reminders, shutoffs, document); on day one show 3 until the first system exists, then insert "Review your reminders". Order by kit. |
| D4 | Persistence for last open / hide setup guide / reminders reviewed | Three additive `profiles` columns (`last_app_open`, `setup_guide_hidden_at`, `reminders_reviewed_at`), updated through the repository, so it survives reinstall and devices. Alternative: local prefs only. |
| D5 | Offline Mark done queue and cached snapshot | Small per-user JSON queue in SharedPreferences (task id + completion date, idempotent replay on reconnect, button "Done · will sync", Undo until synced) and the last `HomeSnapshot` cached (with `lastSynced`). No SQLite. Other writes blocked with a snackbar. |
| D6 | "Snooze" vs "Not now" | One label per state is not worth a migration: both open the existing skip sheet (Sprint 2) with label "Snooze" in problem states and "Not now" in Healthy/Offline as drawn. Confirm if you want real snooze (`maintenance_tasks.snoozed_until`). |
| D7 | What "2 things need attention" counts | overdue tasks + visible urgent banners; single overdue names the task ("Gutters are 6 days overdue") per spec; project/seasonal/generic fallbacks per spec. |
| D8 | Freeze banner (no weather source) | Build the widget + fixture; data stubbed with `UnimplementedError`, in FOLLOW_UPS; no banner in production until a weather feed exists (Sprint 8 notifications). |
| D9 | Day-one ghost dashboard behind the checklist (HTML only) | Skip it (PNG has none); revisit if you want the fade-in effect. |
| D10 | Bell / Notifications destination | Show the bell without a count and route to the existing Settings notifications screen? Better: hide the dot, route to a "Notifications" stub placeholder until Sprint 8; needs your OK for the route. |
| D11 | Legacy `TrialBanner` on Home | Remove from Home (kit draws none); trial state stays in Settings/Premium (Sprint 7). |
| D12 | Done panel window and Coming up count | Done = completions in the last 30 days (newest 4 rows, count = total); Coming up = tasks due in the next 30 days (count = total, 3 rows, "See all N tasks" -> Tasks tab). |
| D13 | Insights source and cap | Client-side `InsightsService` implementing INS-001..007 with kit copy; cap 5 per spec, order by spec priority; no persistence. |

## 9. Risks

1. Doc/emergency sub-scores have no server logic; a client reimplementation can drift from `get_home_health_score`; ship the RPC or add a shared test table (kit sanity values 27 / 20).
2. The healthy-vs-needs-attention boundary (1 overdue + score >= 71) is ambiguous in the sources; the PNG (82 with an overdue task) contradicts the spec's "0 overdue".
3. Sprint 3's "aging" band is still an open decision and feeds the `1 AGING` chip and the lifespan insight.
4. Offline queue is new infrastructure: idempotency, sign-out leakage (queue must be per user and cleared on sign-out), and the 3-stage completion animation interplay.
5. Missing data sources (weather, notifications, snooze) will leave visible kit elements stubbed; goldens/fixtures can hide that.
6. The HTML scripts contain exact offline copy not drawn in the PNG; the Foundation should extract it before Track A.
7. Replacing the 738-line `home_screen.dart` removes the only Home integration with `TaskListCard`/`TaskRowTile`; the Tasks tab (Sprint 2) uses the same widgets, so changing them risks regressions there (reuse, do not edit).
8. Returning-user state depends on `last_app_open` being written exactly once after first render (never from `build()`, per CLAUDE.md state-leak rule): do it from `initState` + one post-frame read.
9. `get_home_health_score` ignores turned-off reminders today, so the hero number can disagree with Tasks until fixed.
