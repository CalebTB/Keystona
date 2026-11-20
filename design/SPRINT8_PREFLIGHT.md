# Sprint 8 (Notifications) pre-flight

Read-only research, 2026-11-18. Sources: BUILD_ORDER Sprint 8 (lines 368-378), the 3 PNGs in `design/screens/s08-notifications/` (all viewed), `design/source/{SettingsNotifications,Notifications,NotificationsEmpty}.dc.html` (read, stripped to copy/links/logic), `Keystona_Implementation_Notes.md` (reminders on/off only; nothing on push), `docs/product/notification-priority.md` (all), `docs/history/sprint-plan.md` §7.1-7.2, `docs/engineering/database-schema.md` Migration 009, `docs/engineering/api-contract.md` §12, §14.1, §14.3, §16, `docs/product/requirements.md` NOT-001..006, DV-020, MC-013..016, `docs/engineering/error-handling.md` §9, §10, `docs/engineering/security-guide.md` (FCM TLS row, PII rules), `SPRINT7_PREFLIGHT.md`, `FOLLOW_UPS.md`, legacy `lib/features/{settings,home,documents,emergency,subscription}`, `main.dart`, `auth_service.dart`, `session_hooks_provider.dart`, `app_router.dart`, `pubspec.yaml`, `ios/`, `android/`, `supabase/functions/`, and the LIVE schema (`hmvsiiicjwygayekwaor`: information_schema, pg_proc, pg_extension, cron.job, vault names, enum_range, counts; SELECT only; nothing applied).

Kit-wide facts
- 3 static mocks, 390 pt wide, "today" Oct 5 (Saturday roundup Oct 10, trial ends Nov 4). Inbox and Empty are pushed from Home (back "‹ Home", Home tab active). SettingsNotifications is in the Settings tab (back "‹ Settings", Settings tab active).
- Notification categories in the kit: tasks, documents (warranties + insurance), weather, plan (billing), system. Tiers P1/P2/P3 drive icon tone only; nothing on screen says "P1".
- The kit's settings have NO master switch, NO overdue toggle, NO roundup day/time control and NO per-category channel (push/email). The spec's `notification_preferences` (Migration 009) has all of them. PNG wins (C1).

---

## 1. Per screen

### 6.3 SettingsNotifications (8.1a)
- Back "‹ Settings". Mono `SETTINGS`, H1 "Notifications", mono count `{n} OF 6 ON · 2 NEED PREMIUM` (n counts the 4 free switches).
- Example lock-screen card (shadowed, coral app icon): "Keystona" · `{exWhen}`; bold `{exTitle}`; `{exBody}`. Changes with the switches: week-before on -> "Sep 30" / "HVAC air filter — due in a week" / "Filter size 16×25×1. Spares are by the water heater."; only day-before on -> "HVAC air filter — due tomorrow" / "Takes 15 minutes. Spares are by the water heater."; both task switches off -> "Warranty ends soon" / "Dishwasher coverage ends Nov 18." Caption mono `EXAMPLE · WHAT A REMINDER LOOKS LIKE ON YOUR LOCK SCREEN`.
- `TASKS` row group: "A week before" `SO YOU CAN BUY PARTS OR BOOK A PRO` (calendar icon, cobalt switch, on); "The day before" `A NUDGE THE NIGHT BEFORE` (bell, on).
- `YOUR HOME`: "Warranties ending" `BOOK REPAIRS WHILE THEY’RE COVERED` (shield, on) + when on: mono `REMIND ME` + pill select `90 / 60 / 30 days before` (default 60). "Insurance renewals" `TIME TO SHOP RATES` (document, on) + `REMIND ME` `60 / 30 / 14 days before` (default 30). "Recalls on your appliances" `WE WATCH YOUR MODEL NUMBERS` + coral outline pill `🔒 PREMIUM` (no switch, greyed text). "Weather heads-ups" `FREEZE WARNINGS · STORMS · HEAT` + `PREMIUM`.
- `QUIET HOURS` card: "Hold reminders overnight" + switch (on); meta `NOTHING FROM 10 PM TO 7 AM` (off: `OFF · REMINDERS ARRIVE ANY TIME`); when on: `FROM` 10:00 PM / `UNTIL` 07:00 AM time fields with clock icons.
- Footer: coral warning icon + "Emergency alerts always come through, even during quiet hours."
- Not drawn: OS permission denied state, loading/error, Premium user's view of the two Premium rows.

### 2.38 Notifications inbox (8.1c)
- Back "‹ Home" + cobalt text "Mark all read" (top right; grey when nothing unread). Mono eyebrow `{n} UNREAD` / `ALL CAUGHT UP`, H1 "Notifications".
- Horizontal chips (scroll, ink fill when selected): All · `Unread · {n}` · Tasks · Documents · Weather · Plan.
- Day groups: `TODAY`, `YESTERDAY`, `EARLIER THIS WEEK` (older groups not drawn). Each group is a bordered row group with hairlines.
- Row: coral unread dot at the left edge; 36 pt icon tile; title (700 + ink when unread, 600 + 80 % ink when read); time at the right (`8:02 AM` today/yesterday, weekday `WED` earlier this week); body; optional muted line `🔕 PUSH MUTED FOR THIS ITEM · STILL LOGGED HERE`.
- Icon tone: P1 task = coral outline + coral icon; P1 weather = coral fill + white snowflake; weekly win = lime fill + olive border + check; plan/billing = light coral outline; everything else neutral outline.
- Kit rows (fixtures): "Clean gutters is 6 days overdue" / "45 min, DIY. Clogged gutters can stain the fascia and soak the foundation." 8:02 AM (P1, unread) · "Cold snap Thursday night — 31°F" / "First freeze of the season. Drain the outdoor faucets before then." 7:15 AM (P1 weather, unread) · "Home insurance renews in 9 days" / "Statewide Mutual · upload the new declarations page so your record stays current." 7:15 AM (P2, unread) · "Your Saturday roundup · 3 things" 9:00 AM with 3 nested chevron rows ("Replace HVAC air filter" `DUE WED, OCT 7`; "Flush water heater sediment" `DUE TUE, OCT 13`; "Washer warranty ends" `DEC 9 · 65 DAYS`) · "Nice week — 3 tasks done" / "You cleared the furnace filter, the smoke detectors and the dryer vent." · "Washer warranty ends Dec 9" / "Halden · 65 days left. Book any repairs while it’s covered." WED (muted line) · "New: turn reminders on or off" / "Open any system’s tasks and tap Manage to choose what you see." TUE · "Your free month ends Nov 4" / "We’ll remind you 3 days before. You can change plans any time." MON.
- Links (HTML): overdue + freeze + win -> Tasks; insurance -> InsuranceList; washer -> ApplianceDetail; announcement -> ItemReminders; trial -> SettingsPlan; roundup -> `#` (its children link).
- Filter with no rows: bell tile, "Nothing here", "You’ve read everything." (Unread) / "Nothing in this filter in the last 90 days."
- Card "Notification settings" `QUIET 10 PM–8 AM · ROUNDUP SATURDAYS 9 AM` + chevron -> SettingsNotifications. Footer mono `EVERYTHING IS KEPT HERE FOR 90 DAYS · EVEN THINGS YOU MUTED`.
- Tapping a row marks it read and opens its target.

### 2.39 NotificationsEmpty (8.1c, a state of the inbox)
- Back "‹ Home". Mono `DAY ONE`, H1 "Notifications". No "Mark all read", no chips.
- Centered 64 pt outlined bell circle, H2 "Nothing yet", "Reminders, expiring documents and weather warnings will show up here — we keep each one for 90 days."
- `FIRST ONES TO EXPECT` row group with dashed icon tiles: "Replace HVAC air filter" `A WEEK BEFORE · OCT 10`; "Your first Saturday roundup" `OCT 10 · 9 AM`; "Freeze warnings for 35758" `WHEN THE FORECAST DROPS BELOW 32°F`.
- Full-width cobalt outline button "Choose what you hear about" -> SettingsNotifications.

---

## 2. Conflicts and ambiguities (PNG wins)

| # | Conflict | Decision |
|---|---|---|
| C1 | Spec prefs (Migration 009, API §12.2): master toggle, preferred day/time, channels push/email/both, maintenance/expiration/weather/financial/system toggles. Kit: 4 free switches + 2 Premium rows + 2 lead pickers + quiet hours. | Kit. Table holds only what the screen edits (+ roundup day/time, fixed defaults, no UI). D3. |
| C2 | Quiet hours default: spec 22:00-08:00; inbox card `QUIET 10 PM–8 AM`; Settings PNG/HTML 22:00-07:00. | Settings (the editor) wins: 22:00-07:00. The inbox card prints the user's real values. D7. |
| C3 | Spec: "No push of any tier during quiet hours." Kit: "Emergency alerts always come through, even during quiet hours." | Kit: a `critical` kind bypasses quiet hours. No producer emits it in Sprint 8 (weather is not built). D7. |
| C4 | Spec: weekly/daily digest batches ALL P2 (incl. "due tomorrow") to Saturday 9 AM by default. Kit: "The day before · A NUDGE THE NIGHT BEFORE" and a lock-screen example sent a week before; plus a separate "Saturday roundup". | Kit: task reminders are individual timed pushes; the roundup is a weekly summary. Cap P2 at one push per local day (combine). D4. |
| C5 | Spec §10.4: digest items are logged individually, never as one batched entry. Kit: one "Your Saturday roundup · 3 things" entry with nested rows, AND the washer warranty also logged on its own. | Kit: roundup is one entry whose payload lists children; source events keep their own entries. D13. |
| C6 | Spec: per-category toggle for overdue; API §16 max 5 pushes/day; Priority §5.2 max 3 P1/day + 1 h gap. Kit: no overdue switch. | Overdue always on unless the task's reminder is turned off. Caps: 3 P1/day, 1 h gap, 1 P2/day, 1 roundup/week. D5. |
| C7 | Spec document lifecycle 90/30/7/expired (P3/P2/P1/P1). Kit: one lead per type (warranty 90/60/30, insurance 60/30/14). Sprint 4 stores a per-policy `insurance_info.renewal_reminder_days`. | Kit lead (per-policy value overrides for insurance) + a 7-day final (P1 insurance, P2 warranty) + expired day P1 for homeowners insurance only. D6. |
| C8 | Spec trial events day 25/28/30 + grace days 37/42/44. Kit: "Your free month ends Nov 4 · We'll remind you 3 days before"; Sprint 7 D4 removed grace; paywall timeline says "DAY 27 We remind you". | Kit + Sprint 7: trial started (inbox), day 27 (P1), trial ended (P2), billing issue (P1). No grace events. D16. |
| C9 | Kit tap targets: overdue/win -> Tasks tab; spec: task detail. | Task detail (more useful; back returns to the Tasks list). Flag. D15. |
| C10 | Weather ("Cold snap", freeze row on Empty, Weather chip) and Recalls: no data source exists (Sprint 6 freeze banner is stubbed). | Out of scope. Weather chip stays (filters to nothing). Freeze row on Empty hidden. D8, D19. |
| C11 | Kit shows "PUSH MUTED FOR THIS ITEM" but no screen mutes an item. Spec: per-task / per-document mute toggles on detail screens (not drawn). Kit tasks have a different "turn reminder off" switch that hides the task everywhere. | Long-press on an inbox row: "Mute push for this item" / "Unmute" (invented). D14. |
| C12 | Spec: request permission "on first launch" (Sprint Plan 7.1). No pre-permission screen in the kit. | Contextual prompt + iOS provisional. D9. |
| C13 | Spec/API name `notification_log`, `push_tokens`. Sprint 7 D10 asked for `user_devices` shared with the device list. | `notifications` (inbox) + `user_devices`. D1, D10. |
| C14 | "One coral surface per screen": inbox has coral unread dots, coral P1 tiles, coral weather fill, coral billing tile; settings has coral PREMIUM pills + coral example icon + coral warning icon. | Follow the PNGs. |
| C15 | Empty eyebrow `DAY ONE` only fits a new account; an older account with an empty inbox (90-day purge, everything filtered) is not drawn. | `DAY ONE` only when the user has never had a notification; otherwise the normal inbox with the filter-empty block. D20. |
| C16 | Example card uses kit copy (HVAC 16×25×1). | Use the user's next task name and due date when one exists; fall back to the kit copy. Body copy is kit only (no task field holds "spares are by..."): use the task description or nothing. |

---

## 3. Legacy and reusable code

### 3.1 Replaced
| File | Lines | Does | Fate |
|---|---|---|---|
| `features/settings/screens/settings_notifications_screen.dart` | 170 | Old Cupertino screen, local `setState` switches (push, quiet, maintenance, expiration, weekly digest), saves nothing; fails the hard-coded guard | Rewrite in place (Track A) |
| `core/router/app_router.dart` `/home/notifications` | 1 route | `PlaceholderScreen(name: 'Notifications')` (Sprint 6 stub, `AppRoutes.notifications`) | Swap the builder to the inbox (Track B; router OK) |
| `home/widgets/shared/home_header.dart` `hasUnread` | (131 file) | Bell dot; "No unread source exists yet, so callers pass false" | Keep the widget; `home_screen.dart:153` passes `unreadCount > 0` (Track B) |
| `home/repositories/supabase_home_repository.dart` `_freezeBanner()` | ~10 | Throws `UnimplementedError('... Sprint 8 notifications feed')`, returns null | Keep stubbed; message changes to point at the weather follow-up (D19) |
| `documents/repositories/docs_tab_repository.dart` `scheduleRenewalReminder` + `documents_screen.dart:_remind` + `DocsCopy.remindUnavailable` | ~20 | "Remind me" on an expiring doc shows "Reminders for documents aren't available yet." | Implement: unmute the document + snackbar "We'll remind you {n} days before" (Foundation) |
Total replaced: ~200 lines. Sprint 8 is mostly new code.

### 3.2 Keep / reuse
- `settings_reminders_screen.dart` (169): Turned-off reminders (Sprint 2/7). Unchanged.
- Settings widgets built in Sprint 7 (local to the feature): `settings_page`, `settings_page_header`, `settings_top_bar`, `settings_section`, `settings_row`, `settings_pill`. SettingsNotifications reuses them. The inbox (new `features/notifications`) must not import them across features: promote to core (OK needed) or keep local copies. Recommend promote back link + section label + row group now (they are on FOLLOW_UPS L197 and in this sprint again).
- Core: `aurora_toggle_row`, `aurora_chip`, `aurora_select_field`, `aurora_sheet`, `aurora_card`, `aurora_pressable`, `empty_state`, `error_view`, `snackbar_service`, `upgrade_sheet` (Premium rows).
- `subscription/providers/session_hooks_provider.dart`: the app-wide auth listener (RevenueCat logIn/logOut, pending deletion). Device registration hooks in here.
- `services/auth_service.dart` `signOut()`: calls Supabase `signOut` FIRST, then `_onSignedOut`. Device unregistration must run BEFORE (after sign-out RLS hides the row). Needs a `beforeSignOut` hook (Foundation).
- `settings/repositories/supabase_account_repository.dart:99-104`: global sign-out (delete) and `SignOutScope.others` ("Sign out of other devices") must also drop the other devices' push rows (`forget_other_devices`).
- `settings/screens/settings_screen.dart:140`: Hub "Notifications" row has no value (Sprint 7 D15); kit `4 on · quiet at night`.
- `supabase/functions/_shared/cron_auth.ts` (`x-cron-secret` + `internal_cron_secret_ok`), `_shared/sentry.ts`: reuse.

### 3.3 Notification packages: present but unused
- `pubspec.yaml`: `firebase_core ^4.4.0`, `firebase_messaging ^16.1.1`, `flutter_local_notifications ^20.1.0`, `permission_handler`, `package_info_plus` are declared. **Nothing in `lib/` imports Firebase or local notifications**; `main.dart` never calls `Firebase.initializeApp`.
- No IANA timezone source: `profiles.timezone` (client-writable) is never written; all 5 profiles are the default `America/Chicago`. Needs `flutter_timezone` (pubspec OK).

---

## 4. Firebase / FCM setup state (repo, 2026-11-18)

| Item | State |
|---|---|
| `lib/firebase_options.dart` | Missing |
| `ios/Runner/GoogleService-Info.plist` | Missing |
| `android/app/google-services.json` | Missing; no `com.google.gms.google-services` Gradle plugin |
| iOS entitlements | **No `.entitlements` file at all**, no `CODE_SIGN_ENTITLEMENTS` in the project (so no `aps-environment`; also check Sign in with Apple, which needs one too). Team `8BMWV7FR7N`, bundle `com.keystona.keystona`, iOS 15.6 |
| iOS `Info.plist` | No `UIBackgroundModes` (`remote-notification`) |
| `AppDelegate.swift` | Default (fine: firebase_messaging swizzles) |
| Android manifest | Only `READ_CONTACTS`; `POST_NOTIFICATIONS` comes from the firebase_messaging plugin manifest (verify in the merged manifest); no default channel meta-data, no monochrome `ic_notification` |
| Android | `applicationId com.keystona.keystona`, desugaring on (needed by flutter_local_notifications), Flutter 3.38.5 (minSdk 24) |

What can work before Firebase is configured: the whole inbox, unread bell, preferences, SQL producers and the dispatcher (which records `push_status = 'unconfigured'`). Only the device push itself, token registration and tap-to-open from a push wait for Caleb's setup.

---

## 5. Live schema check (read-only, 2026-11-18)

- Tables (34): **no** `notifications`/`notification_log`, `notification_preferences`, `push_tokens`/`user_devices`, mutes or back-off table. Migration 009 was never applied.
- Extensions: `pg_cron 1.6.4`, `pg_net 0.19.5`, `supabase_vault` enabled (Sprint 7). Vault secret `internal_cron_secret`; `internal_cron_secret_ok(text)` SECURITY DEFINER. Cron jobs: `purge-deleted-accounts-daily` (`15 3 * * *`), `export-user-data-retry` (`*/10 * * * *`), both `net.http_post` with `x-cron-secret`.
- Edge Functions deployed: export-user-data, sync-subscription, emergency-hub-sync, generate-item-tasks, schedule-next-task, generate-maintenance-tasks, document-ocr, purge-deleted-accounts, revenuecat-webhook, scan-label. No `check-*`, no push sender.
- `profiles`: `timezone text default 'America/Chicago'` (client-writable), `trial_started_at`, `trial_ends_at`, `subscription_period`, `subscription_expires_at`, `subscription_store` (service-role). No quiet-hours columns. `is_premium(uuid)` exists (DEFINER, not callable by `authenticated`).
- `maintenance_tasks`: `user_id!`, `property_id!`, `name!`, `due_date date!`, `status task_status` (`scheduled, due, overdue, completed, skipped`), `reminder_days_before smallint = 7`, `notifications_enabled bool = true` (this is the "turned-off reminder" switch: hidden everywhere), `notifications_off_at/_reason`, `reminded_7day`, `reminded_1day` (all false), `deleted_at`. **No row has `status = 'overdue'`** (nothing sets it) while 25 live tasks are past due: producers must use `due_date < local today AND status NOT IN ('completed','skipped')` (CLAUDE.md rule).
- `documents`: `user_id!`, `name!`, `document_type_id`, `expiration_date date`, `expiration_reminded_90/30/7` (all false), `deleted_at`. 4 live documents have an expiry. Insurance types: Homeowners Policy, Flood, Earthquake, Umbrella, Title Insurance Policy, Other Insurance Document; warranty types: Appliance/Builder/Extended/Roof/System Warranty, Home Warranty Policy, Other Warranty Document.
- `insurance_info`: `carrier!`, `policy_type!`, `expiration_date`, `renewal_reminder_days smallint`, `linked_document_id`, `deleted_at` (0 rows with an expiry).
- `appliances` / `systems`: `name!`, `brand`, `model`, `warranty_expiration date`, `warranty_provider`, `linked_warranty_doc_id`, `deleted_at`. No `user_id` (reach the owner through `properties.user_id`).
- `properties`: `user_id`, `zip_code!` (for "Freeze warnings for 35758").
- Projects: `project_contractor_payments.due_on` (balance due), `project_photo_pairs.after_photo_id`; no re-seal / after-photo reminder date columns.
- `subscription_events (event_id, user_id, type, ...)`: source for BILLING_ISSUE.

Gaps (no migration applied)

| # | Need | Live state | Suggestion |
|---|---|---|---|
| G1 | Inbox source of truth | none | `notifications` table (§6.1). |
| G2 | Preferences | none | `notification_preferences` keyed by `user_id` (§6.1); missing row = defaults (producers COALESCE). |
| G3 | Push tokens + device list | none | `user_devices` + register/unregister RPCs (§6.1). |
| G4 | Per-item push mute | none | `notification_mutes (user_id, ref_type, ref_id)`. |
| G5 | Local time | `timezone` never written | Client writes it on sign-in (`flutter_timezone`); producers validate against `pg_timezone_names`, fall back to `America/Chicago`. |
| G6 | Overdue status | never set | Derive from `due_date` (no status writer needed). |
| G7 | Dedupe | per-row booleans unused | `UNIQUE (user_id, dedupe_key)`; leave the old flags, drop in a cleanup migration later. |
| G8 | Trial reminders | `trial_ends_at` only written by the RevenueCat webhook (no keys yet) | Producer reads `profiles`; nothing fires until RevenueCat is configured. |
| G9 | Hub row value, bell | none | `get_notification_summary()` (unread count, switches on, quiet on) or two light queries. |
| G10 | Weather, recalls | no source | Out of scope (D19). |

---

## 6. Design

### 6.1 Data (one migration + SQL test; needs OK)
- `notifications`: `id uuid pk`, `user_id uuid! -> profiles CASCADE`, `property_id uuid null`, `category text! check in (tasks, documents, weather, billing, system)`, `kind text!` (task_week, task_day, task_overdue_1, task_overdue_7, task_overdue_repeat, warranty_lead, warranty_final, insurance_lead, insurance_final, insurance_expired, document_lead, trial_started, trial_ending, trial_ended, billing_issue, roundup, weekly_win, announcement, critical), `tier smallint! check 1..3`, `title text!`, `body text`, `ref_type text` (task, document, appliance, system, insurance, plan), `ref_id uuid`, `payload jsonb default '{}'` (roundup children: `[{title, meta, ref_type, ref_id}]`), `dedupe_key text!`, `deliver_after timestamptz!`, `push_status text! default 'pending'` (pending, sent, off, muted, quiet_held, capped, backed_off, no_device, unconfigured, stale, failed, inbox_only), `push_attempts smallint default 0`, `pushed_at`, `read_at`, `opened_at`, `created_at`. `UNIQUE (user_id, dedupe_key)`; index `(user_id, created_at desc)`; partial `(user_id) where read_at is null`; partial `(deliver_after) where push_status in ('pending','quiet_held')`. RLS: SELECT own; no client INSERT/DELETE; read/open only through RPCs (`mark_notifications_read(uuid[])`, `mark_all_notifications_read()`, `mark_notification_opened(uuid)`), so clients cannot rewrite titles or statuses.
- `notification_preferences`: `user_id uuid pk -> profiles CASCADE`, `task_week bool default true`, `task_day bool default true`, `warranties bool default true`, `warranty_lead_days smallint default 60 check in (90,60,30)`, `insurance bool default true`, `insurance_lead_days smallint default 30 check in (60,30,14)`, `recalls bool default false`, `weather bool default false`, `quiet_enabled bool default true`, `quiet_start time default '22:00'`, `quiet_end time default '07:00'`, `roundup_dow smallint default 6`, `roundup_time time default '09:00'`, `updated_at`. RLS own SELECT/INSERT/UPDATE; client upserts (optimistic). Recalls/weather writable only when `is_premium` (trigger), harmless until built.
- `user_devices`: `id`, `user_id`, `installation_id text!` (UUID the app generates once and keeps in shared preferences), `platform text check in (ios, android)`, `fcm_token text` (unique when not null), `permission text` (authorized, provisional, denied, not_determined), `device_name`, `os_version`, `app_version`, `last_seen_at`, `created_at`. `UNIQUE (installation_id)`. RLS SELECT own. Writes through SECURITY DEFINER RPCs: `register_device(...)` (upsert by installation_id, reassigning `user_id` to `auth.uid()` so a phone that switches accounts never pushes to the old one; clears the same token on any other row), `unregister_device(installation_id)`, `forget_other_devices(installation_id)`. All `REVOKE ... FROM PUBLIC, anon`, GRANT `authenticated`.
- `notification_mutes (user_id, ref_type, ref_id, created_at)`, PK on all three, RLS own; RPC `set_notification_mute(ref_type, ref_id, muted bool)`.
- `get_notification_summary()` SECURITY INVOKER: unread count, switches on (of 4), quiet window, roundup day/time.

### 6.2 Producers and delivery
Producers are **SQL functions run by pg_cron** (SECURITY DEFINER, service-role only), not Edge Functions: they only read tables and insert rows, the per-user local-time maths is one expression (`now() at time zone tz`), and `supabase/tests/*.sql` can test them inside BEGIN ... ROLLBACK. Only FCM delivery needs an Edge Function (OAuth with a service-account key). The BUILD_ORDER commit 8.1b name ("check-expirations + check-overdue-tasks crons") maps to `enqueue_task_notifications()` and `enqueue_expiry_notifications()`. D2.

| Job | Schedule (UTC) | Does |
|---|---|---|
| `notifications-enqueue` | `2 * * * *` (hourly) | `enqueue_task_notifications()`, `enqueue_expiry_notifications()`, `enqueue_billing_notifications()`, `enqueue_weekly_roundup()`. Each user is handled when their LOCAL hour is the target hour, so every user gets 9 AM local whatever the zone. Idempotent through `dedupe_key`. |
| `notifications-send` | `*/10 * * * *` | `net.http_post` to `send-notifications` with `x-cron-secret` (same pattern as the export retry). |
| `notifications-purge` | `30 3 * * *` | `delete from notifications where created_at < now() - interval '90 days'`; devices not seen for 90 days. |

Events (owner = `properties.user_id`; skip deleted rows and turned-off reminders `notifications_enabled = false`, which get no entry at all because the kit hides them everywhere):

| Event | When (local) | Tier | dedupe_key | Switch |
|---|---|---|---|---|
| Task reminder ("{name} — due in a week") | `due_date - reminder_days_before` at 9 AM | 2 | `task_week:{task}:{due}` | A week before |
| Task tomorrow ("{name} — due tomorrow") | day before at 6 PM ("the night before") | 2 | `task_day:{task}:{due}` | The day before |
| Overdue 1 day / 7 days ("{name} is {n} days overdue") | due+1 / due+7 at 9 AM | 1 | `task_overdue_1/7:{task}:{due}` | always (C6) |
| Still overdue | every 7 days after day 7, at most 3 | 2 | `task_overdue_repeat:{task}:{due}:{k}` | always; stops after 3 unless the user opened one (back-off, D12) |
| Warranty lead / final ("{item} warranty ends {date}") | lead days / 7 days before, 9 AM | 2 / 2 | `warranty_*:{kind}:{id}:{date}` | Warranties ending |
| Insurance lead / final / expired ("Home insurance renews in {n} days") | lead (policy `renewal_reminder_days` or pref) / 7 days / day of (homeowners only) | 2 / 1 / 1 | `insurance_*:{id}:{date}` | Insurance renewals |
| Other expiring documents | warranty lead | 2 | `document_lead:{id}:{date}` | Warranties ending (D6) |
| Trial started / day 27 / ended | on webhook write / trial_ends_at - 3 days 9 AM / day after | 3 / 1 / 2 | `trial_*:{trial_ends_at::date}` | always (billing) |
| Billing issue | on `subscription_events.type = 'BILLING_ISSUE'` | 1 | `billing_issue:{event_id}` | always |
| Saturday roundup ("Your Saturday roundup · {n} things") | `roundup_dow` at `roundup_time` | 2 | `roundup:{local date}` | sent when n ≥ 1; children = tasks due in the next 10 days + warranties/insurance inside their lead |
| Weekly win ("Nice week — {n} tasks done") | with the roundup, when ≥ 1 completion in 7 days | 3 | `weekly_win:{local date}` | inbox only |
| Announcement | manual insert (service role) | 3 | `announcement:{slug}` | inbox only |

Documents linked from an appliance/system (`linked_warranty_doc_id`) or a policy (`linked_document_id`) with the same date are skipped so one warranty is announced once. Rescheduling a task changes `due_date` and therefore the key, so the new date gets fresh reminders.

`send-notifications` (Edge Function, `verify_jwt = false`, `cronAuthorized` first): takes rows with `push_status in ('pending','quiet_held') and deliver_after <= now()`, oldest first, batch 500. Per row:
1. Older than 24 h past `deliver_after` -> `stale` (no backlog flood when FCM is configured later).
2. Switch off -> `off`; item muted -> `muted` (inbox shows the muted line); tier 3 -> `inbox_only`.
3. Inside the user's quiet window and kind ≠ `critical` -> `quiet_held`, `deliver_after = quiet end` (P1 then goes first at quiet end).
4. Caps per user per local day: 3 P1 with a 60 min gap, 1 P2 push (several P2 due in the same run become one push "{n} reminders today" listing up to 3 titles " · ", 150 chars, opening the inbox); others -> `capped` (still in the inbox).
5. No active device -> `no_device`; no `FCM_SERVICE_ACCOUNT` secret -> `unconfigured`.
6. FCM HTTP v1 `POST https://fcm.googleapis.com/v1/projects/{project}/messages:send` per token, OAuth token from the service-account JWT (RS256 via WebCrypto, cached ~55 min in module scope). Message: `notification {title, body}`, `data {notification_id, route, user_id}`, `apns.payload.aps {sound, thread-id: category}`, `android {priority: high for P1, notification.channel_id: 'reminders'}`. `UNREGISTERED`/`INVALID_ARGUMENT` token -> clear it on `user_devices`; 429/5xx -> `push_attempts++`, retry next run, `failed` after 3. Logs counts only, never titles (task and policy names stay out of Sentry).

Payloads carry no addresses, policy numbers or OCR text (they transit Google/Apple).

### 6.3 App side
- **Firebase init** (D11): options from dart-defines in `AppConfig` (`FIREBASE_PROJECT_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_API_KEY_IOS/ANDROID`, `FIREBASE_APP_ID_IOS/ANDROID`), like the RevenueCat keys. Absent -> `NoopPushGateway`; the app runs and the inbox works. No plist/json committed, no Gradle plugin.
- **`PushGateway`** (abstract, provider-overridable): `permissionStatus()`, `requestPermission({provisional})`, `token()`, `onTokenRefresh`, `onForegroundMessage`, `onOpened`, `initialMessage()`. `FirebasePushGateway` + `NoopPushGateway`.
- **Permission** (D9): iOS provisional authorization right after the first signed-in session past onboarding (no dialog; delivers quietly to Notification Center). Full prompt at a moment with context: the end of "Review your reminders" (2.30, "Looks good — keep N") or the first switch the user flips on SettingsNotifications. Android 13+ shows the runtime prompt at the same moment. Denied: SettingsNotifications shows a status card (invented copy, Error Handling §9.3 "Turn on notifications so you never miss a maintenance reminder.") with "Open Settings"; the app never asks twice.
- **Token lifecycle** (in `sessionHooks`): signed in / restored -> `register_device(installation_id, platform, token, permission, name, versions)`; token refresh -> same; app resume -> `last_seen_at` + permission re-read; before sign-out -> `unregister_device` (new `beforeSignOut` hook in `AuthService`, best effort with a short timeout); "Sign out of other devices" and account deletion -> `forget_other_devices`. Messages whose `data.user_id` is not the signed-in user are ignored on tap.
- **Timezone**: on sign-in and resume write `profiles.timezone` when `FlutterTimezone.getLocalTimezone()` differs.
- **Foreground**: iOS `setForegroundNotificationPresentationOptions(alert, sound)`; Android shows a heads-up through `flutter_local_notifications` on channel `reminders` (created at start). Either way invalidate the unread count and the inbox.
- **Deep links** (D15): `data.route` is checked against an allowlist of `AppRoutes` patterns (`/maintenance/:taskId`, `/documents/:documentId`, `/home/appliances/:id`, `/home/systems/:id`, `/emergency/insurance`, `/settings/subscription`, `/home/notifications`), anything else -> `/home/notifications`. Background tap (`onOpened`) -> `mark_notification_opened` + `context.go(route)`. Cold start (`initialMessage`) -> store in `pendingNotificationRouteProvider` (keepAlive, per user, allowlisted in `tool/keepalive_allowlist.txt`); a listener consumes it once the router has settled on a signed-in, onboarded location, then clears it; cleared on sign-out. The inbox row tap uses the same mapper from `ref_type/ref_id`.
- **Unread**: `unreadNotificationCountProvider` (keepAlive, cleared on sign-out) refetched on resume, foreground message, and inbox actions. No Realtime.

### 6.4 Honest limits before Firebase is set up
Works: inbox, empty state, preferences, bell dot, hub value, producers, dispatcher (`unconfigured`). Does not: any push, token rows, tap-to-open, the permission prompt's effect. Testing on device needs the external setup in §9.

---

## 7. Things deferred to Sprint 8 by earlier sprints

| Item (source) | Proposal |
|---|---|
| Day-27 trial reminder (Sprint 7 D14, FOLLOW_UPS L195) | In scope, server-side (trial_ending). No local notification. Fires only once RevenueCat writes `trial_ends_at`. |
| `user_devices` with push tokens + device list (Sprint 7 D10) | Table in scope. The Profile "Signed in on" list stays as built; showing device names from `user_devices` is a follow-up (needs session mapping for per-device sign-out). |
| Home bell unread dot (Sprint 6, FOLLOW_UPS L177) | In scope (Track B, one line in `home_screen.dart`). |
| `/home/notifications` placeholder (Sprint 6) | In scope (route builder swap). |
| Freeze banner / weather (Sprint 6 D8) | Out: no weather source; Premium; FOLLOW_UPS. |
| Project reminders: balance due, after photo, re-seal (FOLLOW_UPS L158) | Out: no toggle in the kit and no reminder columns for after-photo/re-seal. Balance due (`due_on`) could join the task producer later. |
| Insurance renewal reminder (FOLLOW_UPS L135) | In scope (insurance producer honours `renewal_reminder_days`). |
| Document renewal reminder `scheduleRenewalReminder` + "We'll remind you 30 days before" (FOLLOW_UPS L41) | In scope: the expiry producer covers every expiring document; "Remind me" unmutes + snackbar. |
| Hub "Notifications" row value (Sprint 7 D15/G10) | In scope: `{n} on · quiet at night` (kit), `{n} on` when quiet is off. |
| Comped `manual` accounts vs webhook (Sprint 7) | Not touched; billing producer reads the profile as stored. |

---

## 8. Proposed tracks (disjoint file sets)

New feature folder `lib/features/notifications/{models,providers,repositories,screens,services,widgets}`.

### Foundation (one agent, before tracks; needs Caleb's OK on migration, Edge Function, router, core, pubspec, iOS/Android project files)
1. Migration `2026112x_notifications.sql` (+ rollback block) and `supabase/tests/sprint8_notifications.sql`: §6.1 tables, RPCs, producers, three cron jobs. Advisors after.
2. Edge Function `send-notifications` + `_shared/fcm.ts` (JWT, token cache, send, error mapping); deploy with `verify_jwt = false`.
3. Contracts by path and signature:
   - `notifications/models/app_notification.dart` (@freezed: id, category, kind, tier, title, body, refType, refId, children, pushStatus, createdAt, readAt), `notification_prefs.dart` (@freezed, defaults = kit), `notification_category.dart` (enum + chip filter).
   - `notifications/repositories/notifications_repository.dart` (abstract: `list()`, `markRead(List<String>)`, `markAllRead()`, `markOpened(String)`, `setMute(refType, refId, bool)`, `unreadCount()`, `summary()`), `notification_prefs_repository.dart` (`load()`, `save(NotificationPrefs)`), Supabase impls + providers.
   - `notifications/services/push_gateway.dart` (+ firebase/noop impls), `device_registrar.dart`, `notification_routes.dart` (`String routeFor(refType, refId)` + allowlist check), `providers/pending_notification_route_provider.dart`, `providers/unread_count_provider.dart`, `providers/push_permission_provider.dart`.
   - Wiring: `main.dart` (guarded Firebase init, Android channel), `core/config.dart` (dart-defines), `services/auth_service.dart` (`beforeSignOut`), `subscription/providers/session_hooks_provider.dart` (register/unregister/timezone), `settings/repositories/supabase_account_repository.dart` (`forget_other_devices`), iOS `Runner.entitlements` + `UIBackgroundModes`, Android default channel meta-data + `ic_notification` placeholder, `pubspec` `flutter_timezone`, documents "Remind me" (`docs_tab_repository.dart`, `documents_screen.dart`, `docs_copy.dart`).
   - Tokens: `core/theme/aurora_notifications_a.dart`; tracks add `_b`/`_c`.
4. Fixtures `test/support/notifications_fixtures.dart` (the 8 kit rows, Oct 5 clock, prefs defaults, empty-state expectations).

### Track A (8.1a): SettingsNotifications + hub value
Owns `settings/screens/settings_notifications_screen.dart` (rewrite), `settings/widgets/notifications/*` (example card, switch rows, lead select, quiet hours card with Cupertino time picker, premium row, permission card), `settings/notifications_settings_copy.dart`, `settings/providers/notification_settings_controller.dart` (optimistic save with rollback), the Hub row value in `settings_screen.dart` + `settings_copy.dart`. Premium rows -> `UpgradeSheet` / paywall for free users.

### Track B (8.1c): inbox + empty + bell
Owns `notifications/screens/notifications_screen.dart`, `notifications/widgets/{inbox,empty}/*` (chips, day groups, row, roundup children, filter-empty, settings card, footer, empty hero, first-to-expect list, skeleton, error), `notifications/notifications_copy.dart`, `notifications/services/inbox_grouping.dart` (TODAY/YESTERDAY/EARLIER THIS WEEK/older by month, time labels), `notifications/providers/inbox_provider.dart` (autoDispose), `notifications/providers/first_expected_provider.dart`, the router builder swap for `/home/notifications`, `home/screens/home_screen.dart` bell line. Long-press menu on a row (mute/unmute, mark read/unread).

### Router (needs OK)
Only the `/home/notifications` builder changes. No new routes: the inbox's settings card and the empty CTA use `context.go(AppRoutes.settingsNotifications)` (the PNG shows the Settings tab active there). Grep for duplicate `path:` after the change.

### New core widgets (need OK)
Promote from Sprint 7 settings: back link, mono section label, bordered row group with hairlines (inbox, empty, settings all use them). New: horizontal filter chip bar (if `aurora_chip` does not already cover a scrolling bar), time field (quiet hours). Otherwise keep them local to `notifications`.

### Tests (written by `keystona-qa-specialist`, NOT run until the end)
- SQL `sprint8_notifications.sql` (BEGIN ... ROLLBACK, `select 'PASS'`): user A cannot read B's notifications, prefs, devices or mutes; clients cannot insert notifications or update title/push_status; `mark_*` only touch own rows; anon cannot execute any RPC; `register_device` moves an installation to the new user and clears a duplicate token; producers: week/day/overdue keys at the right local hour for two time zones (America/Chicago, Asia/Tokyo), turned-off task produces nothing, rescheduled task re-fires, completed/skipped/deleted produce nothing, past-due computed from `due_date` (status stays `scheduled`), insurance per-policy lead overrides pref, linked warranty doc deduped, roundup children and n = 0 skip, rerun inserts 0 rows (idempotent).
- Edge (Deno test or curl script): rejects a missing/wrong `x-cron-secret`; quiet-hours hold; P1 cap/gap; P2 combine; stale; unconfigured without the secret; token cleanup on UNREGISTERED (mocked fetch).
- Unit: inbox grouping and time labels (Oct 5 clock, DST week), chip filters + unread count, route mapper + allowlist rejects unknown routes, example-card copy switching, count text `{n} OF 6 ON`, quiet meta formatting (`10 PM`, `7 AM`, `10:30 PM`), first-to-expect dates (next Saturday, due − 7).
- Widget (responsive harness, fakes): inbox content/empty/filter-empty/skeleton/error; positions (Mark all read top right, times at the right edge, unread dot left of the tile, chips scroll without overflow, settings card chevron right); 44 pt targets; mark read on tap (optimistic, rollback on failure); settings switches save + rollback snackbar; lead select only when its switch is on; quiet fields hide when off; Premium rows open the upgrade sheet for free users; permission-denied card.
- Provider/state-leak: device registered on sign-in, unregistered BEFORE Supabase sign-out (order asserted with a fake), unread count and pending route cleared on sign-out, a pending route for another user is dropped, cold-start route consumed once.
- End of sprint (CLAUDE.md step 3): analyze, full test, `tool/check_hardcoded.sh lib/features/notifications lib/features/settings`, `tool/check_state_leaks.sh`, duplicate paths, file sizes, advisors, run the producers once against the live DB and read the rows back.

---

## 9. External setup by Caleb

Caleb deferred the other store/vendor setups (App Store Connect, Play Console, RevenueCat, email) to a later date; Firebase is the same kind of work. Recommendation: build everything now so it degrades to inbox-only, and do this list together with the store setup.
1. **Firebase project** (prod; optionally a dev one): add the iOS app `com.keystona.keystona` and the Android app `com.keystona.keystona`; hand over project id, sender id, API keys and app ids (dart-defines). Enable the "Firebase Cloud Messaging API (V1)".
2. **Apple Developer** (team `8BMWV7FR7N`): enable Push Notifications on the App ID; create an APNs Auth Key (.p8) and upload it in Firebase → Project settings → Cloud Messaging (key id + team id). Provisioning profiles regenerate with `aps-environment`.
3. **Google Cloud service account** for FCM HTTP v1 (role allowing `cloudmessaging.messages.create`, e.g. Firebase Cloud Messaging API Admin): JSON key -> Supabase secret `FCM_SERVICE_ACCOUNT` (and `FCM_PROJECT_ID`). The legacy server key is gone; v1 is the only option.
4. **Android notification icon**: a monochrome `ic_notification` (design asset).
5. **A physical iPhone and Android phone** for the first real push (simulators are not enough for APNs end to end).

Supabase-side setup (cron jobs, function deploy) is done by the Foundation agent through the MCP with the existing Vault secret; no new Supabase secret is needed until item 3.

---

## 10. Decisions (D1..D22, each with recommended default)

| # | Decision | Recommended default |
|---|---|---|
| D1 | Inbox store | `notifications` table is the source of truth; every event is a row whether or not it is pushed; push is additive. |
| D2 | Producers | SQL functions on pg_cron (hourly, local-hour targeting, dedupe keys); one Edge Function `send-notifications` every 10 min for FCM. BUILD_ORDER 8.1b names kept as commit labels. |
| D3 | Preferences scope | Only the kit's controls (4 switches, 2 leads, quiet hours) + roundup day/time stored with fixed defaults (Sat 9 AM), no UI. No master switch (OS permission is the master), no channels, no email. |
| D4 | Tiers and caps | P1 immediate (overdue 1/7 d, insurance 7 d/expired, trial day 27, billing issue), max 3/day, 1 h gap. P2 individual timed pushes (9 AM local; day-before at 6 PM), max 1 push/day (combined). P3 inbox only + roundup. Weekly Saturday roundup, not a daily digest. |
| D5 | Overdue | No switch (kit): always pushes unless the task's reminder is turned off. Turned-off reminders produce no inbox entry either. |
| D6 | Expirations | Kit lead per type (warranty default 60, insurance 30; per-policy `renewal_reminder_days` wins) + 7-day final (P1 insurance, P2 warranty) + expired day P1 for homeowners insurance only. Other expiring documents follow the warranty switch and lead. |
| D7 | Quiet hours | Default on, 22:00-07:00 (Settings PNG). P1 held to quiet end. Only a future `critical` kind bypasses (kit footer); none in Sprint 8. |
| D8 | Premium rows | Free: locked rows open the upgrade sheet. Premium: same rows with a disabled switch and mono `COMING SOON` (invented) until weather/recalls exist. Count text stays `{n} OF 6 ON · 2 NEED PREMIUM` for free; Premium `{n} OF 4 ON` (invented). |
| D9 | Permission | iOS provisional at first signed-in session; full prompt (iOS + Android 13) at the end of reminders review or the first switch turned on in SettingsNotifications; denied -> status card + Open Settings. Never on first launch. |
| D10 | Devices | `user_devices` via SECURITY DEFINER RPCs keyed by an app installation id; unregister before sign-out; forget others on "Sign out of other devices" and deletion. Profile device list unchanged this sprint. |
| D11 | Firebase config | Dart-defines in `AppConfig` + `NoopPushGateway` when absent (no native config files, no Gradle plugin). Alternative: `flutterfire configure` once Caleb has a project. |
| D12 | Back-off | Simplified: one-shot events never repeat (dedupe); "still overdue" repeats at most 3 times unless one was opened. No `notification_back_off` table. |
| D13 | Roundup shape | One inbox entry with children in `payload` (kit); source events keep their own rows. |
| D14 | Per-item mute | `notification_mutes` + long-press on an inbox row "Mute push for this item" / "Unmute" (invented, not drawn); muted rows show the kit's muted line. |
| D15 | Tap targets | Task -> task detail (not the Tasks tab); appliance/system warranty -> item detail; document -> document detail; insurance -> `/emergency/insurance`; billing -> Plan; roundup -> its children; announcement -> `payload.route` if allowlisted. |
| D16 | Trial/billing | Server-side: trial started (P3), day 27 (P1), ended (P2), billing issue (P1); always on. Replaces Sprint 7 D14's local notification. |
| D17 | Weekly win + announcements | Weekly win with the roundup when ≥ 1 completion; announcements by manual service-role insert. |
| D18 | Retention | 90 days, daily purge; no swipe-to-delete (not in kit). |
| D19 | Out of scope | Weather/freeze banner, recalls, project reminders, Profile device names; recorded in FOLLOW_UPS. |
| D20 | Empty vs inbox | Empty layout (`DAY ONE`) only when the user has never had a notification; first-to-expect rows computed (next reminder date, next roundup); freeze row hidden. |
| D21 | Old flag columns | Leave `reminded_7day/1day`, `expiration_reminded_*` unused; drop later. |
| D22 | flutter_local_notifications | Keep: Android channel + foreground heads-up only. No locally scheduled reminders (server is the single scheduler, so reminders never fire twice or for a signed-out user). |

## 11. Risks

1. Nothing pushes until Firebase, APNs and the service account exist; agents can verify the inbox, SQL and dispatcher logic only. Real delivery, tap-to-open and cold start need a device.
2. No `.entitlements` file exists: adding Push (and later Sign in with Apple) changes signing; a wrong `aps-environment` silently drops pushes in TestFlight/production.
3. Stale tokens: a phone signed out offline, or other sessions killed elsewhere, can keep a token; the user-id check on tap and `forget_other_devices` reduce it, the OS still shows the banner. Never put sensitive detail in titles/bodies.
4. Timezone: every profile is `America/Chicago` today; until the app writes the real zone, 9 AM is Chicago time for everyone.
5. Duplicate or flooding pushes if dedupe keys or the stale rule are wrong; the 25 past-due tasks already in the DB would all produce overdue rows on the first run (only the 1-day and 7-day ones push; older ones go `stale`/`capped`). Dry-run the producers against the live DB and read the rows before enabling the send job.
6. The kit's single-lead model differs from the SRS (DV-020 90/30/7, MC-014); the decisions above knowingly drop the 90-day and 30-day document steps.
7. P2 cap of one push a day can hide a day-before reminder behind a combined push when several tasks are due; the inbox still lists each.
8. Edge Function OAuth key signing and FCM per-token sends at scale (one request per device); fine at launch volumes, revisit before thousands of users.
