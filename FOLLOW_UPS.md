# Follow-ups

Things found while rebuilding the app to the Aurora kit that still need doing.
Newest context first. Delete a line when it is done.

## Test data, persistence audit and QA, 2026-11-20

- [x] Seed tool `supabase/seed/` (README in `seed.mjs`): `node seed.mjs --reset --seed` wipes EVERY account and file on the project and recreates 12 test accounts (list and password in git-ignored `DEV_CREDENTIALS.txt`). Photos are hand-picked CC0 / PD / CC BY / CC BY-SA (`assets/images/CREDITS.md`). Do not run `--reset` once real users exist.
- [x] QA checklist (private, results saved in its database): https://claude.ai/artifact/RUh7hXYU9o2S4xBsXeosZL. "DB" items: tell Claude the id and it checks the row.
- [x] Migrations `20261120120000-120500` applied, test `supabase/tests/persistence_fixes_test.sql` PASS: completion-photos bucket (uploads failed before); contractor contact delete now RESTRICT (was cascading away contracts and payments); sign-up name copied into profiles by `handle_new_user` (+ backfill; client upsert removed); deleting a system/appliance hides its reminders and restore brings them back; `delete_document_category` RPC; one shutoff per utility per home (upsert).
- [x] Code fixes: completion insert is all-or-nothing with photos; project photo Undo keeps its before/after pair; deleted documents drop out of projects and count as missing paperwork; `task_origin` follows the recurrence on edit; signed-URL images cached by storage path; leftover files removed after a failed upload or a replaced exterior photo; cover cleared when its photo is deleted; Notifications row hidden until Sprint 8.
- [x] AI reminder suggestions (`generate-item-tasks` v5): Premium only (app + server 403), Claude Haiku 5.5 with structured output; enum values always match the database. Verified live: Premium 200 with 3 tasks in ~5 s, free 403.
- [ ] Supabase secret key was pasted in a chat; Caleb chose to keep it for now (2026-11-20). Rotate before launch and update `supabase/seed/.env`.
- [x] `profiles.timezone` saved from the device (IANA name) when the app opens, only when it changed.
- [x] Document reading: new `process-document-ocr` (Claude Haiku 5.5, structured output) reads stored documents into `ocr_text` (search) and scanned pages into form suggestions (name, category, expiry + page, brand/model/serial for matching). Verified live on a PDF policy and a label photo.
- [ ] (Revisit later, Caleb 2026-11-20) Insurance form has no inputs for `warranty_covers`, `service_fee`, `wind_deductible_pct`, `effective_date`, `agent_email`, which the detail screen reads.
- [ ] "Add to history" (`task_completions.log_to_item_history`) is saved but the item history feed and the report ignore it.
- [ ] Undo of a contractor, document link or step re-inserts with a new `created_at` (the row moves in the list). Onboarding persona/stage live only on the device; `profiles.onboarding_completed` is never read.
- [ ] Undo after deleting a project's cover photo restores the photo but not the cover.
- [ ] Not unit-tested (no fake seam): the failed-upload file cleanup and the old exterior photo removal; covered by QA checks D-5 and P-3.

## Repo cleanup, 2026-11-19 (decisions for Caleb)

- [x] Unused functions removed (Caleb, 2026-11-20): `document-ocr` (old prototype, replaced by `process-document-ocr`) and `schedule-next-task` (next due date is computed in the app) deleted from Supabase and the repo. `generate-maintenance-tasks` is KEPT for the feature below. `revenuecat-webhook` is called by RevenueCat, not the app.
- [ ] **Planned feature: default reminders for every new system or appliance** (Caleb, 2026-11-20; expand later).
  - When a system or appliance is added, show a list of default upkeep reminders for its type, drawn from `maintenance_task_templates` (`system_category` / `appliance_type`), each on or off before saving. This is for every plan, free included. The deployed `generate-maintenance-tasks` function already builds tasks from those templates (climate zone, season); wire it in, or move its logic into this flow.
  - Premium users get an extra "Find more for this model" option that uses the AI tool (`generate-item-tasks`, Claude Haiku 5.5) to suggest reminders specific to the brand and model. Free users see the upgrade sheet there (today's `AiTasksCopy.gate`).
  - Today: after saving, Premium users see AI suggestions only and free users see the upgrade sheet; nobody gets template defaults, and new homes get no starter reminders at all.
  - Ideas to expand later: seasonal and climate-zone sets for the whole home at onboarding, re-suggesting when an item is replaced, editing defaults per household, and learning from what people switch off.
- [ ] **Packages kept although nothing imports them:** `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `permission_handler` (the parked Sprint 8 plan uses them), `posthog_flutter` (analytics never initialised). Removed: `purchases_ui_flutter`, `mockito`.
- [ ] `ReportZip` (`report/services/report_zip.dart`, the "Separate download" ZIP, D9) is built and tested but nothing calls it; the share sheet has its copy (`zipTitle`) but no action.
- [ ] Settings Household and Notifications screens predate the kit (kit `06-SettingsHousehold`, `s08-notifications`). Their values sit in `aurora_settings_pending.dart`; delete it when they are rebuilt.
- [ ] `design/keystona-design-update/` (DocRenewal 3.14, DocRenewalReview 3.15, a newer BUILD_ORDER with commit 1.5b) is not merged into `design/`. The "What changed" review screens are not built.
- [ ] `documents.file_path` (and other storage path columns) can be changed by the client after upload. Every server-side reader must validate the path (export-user-data and process-document-ocr do: segments under `{uid}/`, no `..`). Consider column privileges or a trigger that freezes `file_path` except through the renewal flow.
- [ ] Security gaps the doc review found (see `docs/engineering/security-guide.md`, "Status against the code"): the PII scrubber has no SSN or policy-number patterns; the `property-photos` bucket is public; biometric unlock is not built.

## Missing links (a screen exists, nothing opens it yet)

| Screen | Route | Should be opened from | Fix in |
|---|---|---|---|
| Turned-off reminders safety net | `/settings/reminders` (`AppRoutes.settingsReminders`) | Settings hub → "Turned-off reminders" | Sprint 7 (Settings) |
| Review your reminders (setup step 2) | `/maintenance/review` (`AppRoutes.maintenanceReview`) | Onboarding checklist step 2 (copy is fixed "Step 2 of 4") | Onboarding polish |
| "Your categories" | `/documents/categories` | Reached only from the add-document category picker ("Manage" / "New category"); the Docs tab has no link | Sprint 1 polish |
| New users → onboarding | `/onboarding/resume` | After sign-up the router sends everyone to Home. Needs a gate: signed-in + no property + onboarding not finished → resume. Deliberately deferred to near launch | Launch prep |

Also check once built: pushing `maintenance` routes from the Home branch ("Add" / "Edit" in Around-the-house) — works in router tests, unconfirmed in the real nested shell.

## Backend

Applied to the live project on 2026-10-19 (files in `supabase/migrations/`, tests in `supabase/tests/data_gaps_test.sql`):

- 2026-10-20: `completion_photos.kind` ('before'/'after', CHECK-enforced; test in `supabase/tests/completion_photo_kind_test.sql`).
- New columns: `maintenance_tasks` (estimated_cost, notes, recurrence_interval_years, notifications_off_at/_reason, tags), `task_completions` (findings, log_to_item_history, due_date), `documents.tags`.
- New table `task_skips`; new RPCs `soft_delete_task`, `restore_task`, `soft_delete_document`, `restore_document`, `search_documents`.
- Found and fixed: a plain `UPDATE ... SET deleted_at` is blocked by RLS (42501) for tasks and documents, so deleting them never worked from the client, and Undo-delete matched zero rows. New functions fix both.
- Found and fixed: new public functions get an explicit `anon` grant on Supabase; `REVOKE ... FROM PUBLIC` does not remove it. Always `REVOKE ... FROM PUBLIC, anon`.

Wired into the app the same day (Tasks and Docs): estimate, notes, "every N years", turned-off time/reason, tags, findings, add-to-history, completion due date, skips (logged, shown in history, Undo deletes them), delete + Undo through the RPCs, Premium search through `search_documents`. Every selected column was checked against the live schema.

Still open:

- [ ] "Push it back" is not logged as a skip (the occurrence stays pending, so a skip row would show it twice in history). Say if you want it logged.
- [ ] Tasks saved by the old form kept their note in `description`; the new edit form reads `notes`, so those show an empty Notes box. Consider `UPDATE maintenance_tasks SET notes = description WHERE notes IS NULL AND task_origin = 'custom'` (check first which rows that would touch).
- [ ] `search_documents` has no category parameter: a category-scoped Premium search filters the top 25 on the client, so it can return fewer than 25. Add `p_category_id` when convenient.
- [ ] Skip history shows the exact skipped date; the kit shows month-year.
- [ ] `legacy item_tasks_screen.dart` (Home profile, Sprint 3) was edited minimally to use `soft_delete_task` and the off columns; it still needs its kit rebuild.
- [ ] **Edge Functions** need approval before writing: `process-document-ocr` (1.7a), `generate-maintenance-tasks`, `schedule-next-task` (2.5a). Next-occurrence scheduling is done client-side today.
- [ ] `get_home_health_score` should exclude turned-off reminders (2.6a).
- [ ] **Household members** table (Settings → Household, Sprint 7) — the Log screen's "Who did it" has only Me / A pro / Someone else until it exists.
- [ ] Cost-at-risk, per-completion score delta ("MAINT +3"), per-month completion history: no data source yet.
- [ ] `completed_by` stores 'diy' for "someone else" and 'contractor' for a pro.
- [ ] Reminder for document renewals (`scheduleRenewalReminder`) and the "We'll remind you 30 days before" promise on the add-document form: nothing schedules it.
- [ ] Replace-file on document detail is a stub.
- [ ] Linked item's own warranty link (`linked_warranty_doc_id`) is not repointed when a document is renewed.
- [ ] Document search still shows expiry status for replaced documents (`document_search_repository.dart`).
- [ ] Forwarding address for "Or forward an email" needs an inbound-email backend.
- [ ] Climate zone from ZIP is a state-level stand-in; address lookup needs a real autocomplete provider; trial purchase is mocked (RevenueCat).
- [ ] Existing documents' search vectors pick up tags only when the row next changes.

## Security notes

- [ ] Older tables accept a link to another user's row without checking who owns it: `documents.linked_system_id` / `linked_appliance_id` / `linked_warranty_doc_id`, `maintenance_tasks.linked_system_id` / `linked_appliance_id`, `systems`/`appliances.linked_warranty_doc_id`. Nothing of the other user's can be read (rows are filtered by `user_id`), but a foreign-key error reveals whether an id exists. `item_service_log` was caught by the commit security review and now checks the property, the item and the linked document on both insert and update (`20261020130100`); apply the same check to those older write policies (a small migration + SQL test) when convenient.

## Setup / dashboard (not code)

- [ ] Apple + Google sign-in: enable providers in the Supabase dashboard, allow-list `io.supabase.keystona://login-callback/`, register the URL scheme in `ios/Runner/Info.plist` and `AndroidManifest.xml`.
- [ ] Terms and Privacy URLs (`AuthLegalLinks`).
- [ ] Supabase Auth: enable leaked-password protection (advisor warning).
- [ ] `pg_trgm` is installed in `public` (advisor warning); move to `extensions` when convenient.
- [ ] Live edge detection for the document camera: pick a package, add `android.permission.CAMERA`.
- [ ] `supabase/migrations/20260117010953_create_documents.sql` is 0 bytes locally (the schema exists only remotely); local `supabase db reset` cannot rebuild documents.

## Product decisions

Decided 2026-10-20 (applied in code):

- Undo lasts 10 s after a DELETE (`AuroraDurations.undoDelete`) and 5 s for everyday actions (`AuroraDurations.undo`).
- Replaced (renewed) documents do not count toward the 25-document free limit; a renewal is allowed even at the limit.
- Log screen "A pro" pre-fills from the last pro who did the task.
- Before/after photos have a real column: `completion_photos.kind` ('before' / 'after').
- Amber "soon" uses each task's own reminder window (`reminder_days_before`, default 7).
- The old Tasks views the kit does not draw (by system, seasonal, plan, week strip) stay deleted.

Left open on purpose (decide later):

- Tasks tab: should "By date" switch grouping (today a "By date / By area" sheet), and what the kit's search button opens (today a live search field).
- Bring back the 3-stage completion animation (the kit's quick-done sheet replaced it)?
- `ScanBadge` option for "from scan" (unchosen in the kit); Home History Report scope (launch or v2.0); shopping path in or out of launch.
- Free-plan limit is 25 documents; the kit PNGs say 50 (code wins for now).

## Sprint 3 (Home profile) assumptions: revisit if any cause trouble

Chosen 2026-10-20 ("go with the defaults"). Details and the full kit-vs-schema analysis are in `design/SPRINT3_PREFLIGHT.md`.

- **System categories:** the Add System list uses the database's real ten (hvac, plumbing, electrical, roofing, foundation, siding, windows/doors, insulation, garage, other), not the kit's Exterior/Interior/Climate/Safety/Water. Chosen because a database enum value can never be removed. If the kit's list is wanted, map it or add enum values.
- **Scan install date:** "Installed" is pre-filled from the label's *manufacture* date, marked "from scan", editable. A manufacture date is not an install date (can be years earlier).
- **Edit mode:** the add form in edit mode has no scan banner and a "More details" section (location, installer, price, warranty, notes) for fields the kit omits; delete uses the confirm dialog with Undo, via `soft_delete_system` / `soft_delete_appliance`.
- **Appliance lifespan:** age counts from `purchase_date`; expected life from `expected_lifespan_min/max` (scan or type default); no date shows "unknown".
- **Lifespan bands:** the kit's 75 / 90 / 100 percent of ONE expected life (override, else the midpoint of min and max), computed in the app from systems and appliances together. The existing `get_system_lifespan_overview` RPC (systems only, different thresholds) is no longer the source; remove it if nothing else uses it.
- **New tables/columns (applied, tested):** `item_service_log` (repairs/services/installed/purchased per item), `systems.specifications` (JSONB), `properties.has_basement`.
- **Home profile:** one cover photo (existing column); garage = type + number of spaces; purchase date = month/year picker; a ZIP change rechecks climate with the stand-in lookup; task counts per item are computed in the app.
- **Photos:** free plan limit of 4 per item, enforced in the app only (no server limit).
- **Home health:** only the maintenance score is shown; records and emergency sub-scores, and the "up N since Sep" trend, wait for Sprint 6 (no source or history table yet).
- **Home History Report card:** hidden until Sprint 9.
- **Item task rows:** long-press menu, no edit/delete icon buttons (kit rule).

## Sprint 3 (Home profile) leftovers

Built 2026-10-20/21: HomeProfile, HomeEdit, HomeLifespan; HomeSystems, ScanFlow, AddSystem (+ edit), SystemDetail, the repair-log sheet; HomeAppliances, AddAppliance (+ edit), ApplianceDetail; ItemTasks / ItemPhotos / ItemReminders for both kinds. Home tab address row opens the profile; the profile links to Around the house; "Add a task" from an item opens the task form with that item already picked.

Decided 2026-10-21 (user answers):

- Scan-label Edge Function: APPROVED to change (structured specs, label found, per-field confidence; additive). In progress. Live camera auto-detect / flash still need a camera package (separate approval).
- `get_system_lifespan_overview` DROPPED from the live database (`20261021120000`); nothing used it.
- Item history rows become tappable (edit through `LogServiceSheet`, remove with a 10 s Undo): approved, in progress.
- "What to set aside" table: gated to Premium (free users see it locked): approved, in progress.
- Hand-added appliances keep the invented default lifespan by type for now. Idea for later: look the default up with AI.
- Climate stores only the zone number; `garage_type` stays free text: accepted.
- Omitted cards (Records/Emergency rings, "up N since Sep", Project, Recently; History Report waits for Sprint 9): accepted.
- Consolidating the three page frames and the two form-photo models: accepted, do it when shared core widgets are approved.
- Generator speed: `build.yaml` now keeps freezed/riverpod/json_serializable out of `test/`; a no-change run takes 5 s (was 19 s). A huge batch of new annotated files (like three agents landing ~230 at once) still takes many minutes; that is inherent.

Still open:

- [x] Done tab now merges `item_service_log` entries with finished task completions (done 2026-10-21). Log rows are tappable (edit/remove with Undo).
- [x] Long-press lives in the shared `ItemNextUpList`; `SystemNextUp`/`ApplianceNextUp` deleted.
- [x] "What to set aside" table and the monthly amount are Premium. Free users lose the monthly sentence on the profile card; five-year totals stay free. Open: lock those too?
- [x] `scan-label` deployed (v8) with structured specs, label-found flag and per-field confidence. Model id `claude-opus-4-8` still to be confirmed current; the deployed `_shared/sentry.ts` is a trimmed copy (no `captureInvocation`).
- [x] **Year built fallback** for systems (done 2026-10-21): install date, then year built (labelled estimate, never saved), then unknown; appliances never fall back. Estimate is marked in words only, no colour or bar styling: design call open. Copy in `home_year_built_copy.dart` is invented.
- [ ] Invented copy to review: `home_followup_copy.dart` (remove entry, locked set-aside card, upgrade sheet), `item_done_copy.dart` (kind labels, partial-failure notices), scan "Specifications" section on the create form. The locked card, remove button and "UNDER WARRANTY" line have no kit design.
- [ ] Weak test: "Undo after the screen closed" passes with or without the container-based restore.

Decisions still open (Sprint 3): should the callout on the profile also show at "aging" (75-90%) or only 90%+? Where should "no home yet" send people (today onboarding's property step)? Several photos on Edit Home (today one)? "Add by hand" from the scan chooser: which kind? Should HomeSystems "+ Add" show the chooser first (today it opens the system camera)? Photo limit during the trial? Should an item screen allow deleting a task (kit has no delete UI)? "HEALTHY" = status + lifespan band (as built).

## Sprint 4 (Emergency), built 2026-10-23

Decided (defaults accepted): read-only offline cache (drift) with `emergency-hub-sync` (deployed v1); shutoff call cards dial the pinned contact; no panel-photo OCR; contacts hard-delete without Undo; insurance scan stubbed; free limits 10 contacts / 3 pins client-side. Migrations `20261023120000_sprint4_emergency_gaps` and `...120100_shutoff_photos_update_hardening` applied (SQL test `supabase/tests/sprint4_emergency_test.sql`).

Still open:

- [ ] Nothing starts `emergencySyncServiceProvider` at app launch; the first Emergency read starts it. Start it once after sign-in.
- [ ] Two connectivity providers do the same job (`emergencyOnlineProvider`, `onlineStatusProvider`); merge. Guards read `isOnlineProvider` and rely on `OfflineBanner` keeping it watched.
- [ ] `contact_category` has no `utility` value, so the kit's Utility chip/filter is dropped. Needs `ALTER TYPE contact_category ADD VALUE 'utility'` (migration OK needed).
- [ ] Contact detail "Work at your home" / "Shows up on" omitted (needs a repository read over `project_contractors`). Contacts list is a plain column, not a builder.
- [ ] Usage meter ("6 of 10") shows only for non-Premium; kit shows it during the trial.
- [ ] Insurance: renewal reminder days saved but no notification scheduled; declarations scan is a stub (`scanDeclarations()`); date field is plain text (no slash insertion); no discard confirmation on Cancel; eyebrow address drops offline (cached address not exposed); warranty/wind/service-fee fields display only when set (no inputs).
- [ ] Gas "furnace" link in the keep-it-off card is plain text; "USES GAS" row omitted; electrical footnote reads "TAP EDIT TO FIX A LABEL" (no photo reading).
- [ ] Verify the `emergency-photos` bucket's storage RLS against the upload path `{userId}/{shutoffId}/{uuid}`; `photo_type` values wide/closeup/panel have no CHECK.
- [ ] Sheets are built as pages/hosts in places the kit draws sheets (insurance form is a full page); Projects does not yet call `showAddContactSheet`.
- [ ] Platform: `NSContactsUsageDescription` and `READ_CONTACTS` added; picker untested on a device.
- [ ] Invented copy to review: `hub_copy.dart`, `shutoff_copy.dart`, `contacts_copy.dart`, `insurance_copy.dart`.
- [ ] Core-worthy shared widgets (need OK): `ContactGroupCard`, back link, page frame, mono section label, row group, dashed border/button, photo tile (Home widgets are reused by Emergency).
- [ ] Not verified on a device or against the PNGs; regression tests were not reverted to prove they fail.

## Sprint 5 (Projects), built 2026-10-24

Decided (defaults accepted): free plan = 2 projects TOTAL whatever their status (deleting a project hides everything linked and frees the slot; soft delete with Undo, so the data stays in the database); receipt scan is a stub (`scanReceipt()`), hidden; online-first with read-only offline; no long-press (tap opens edit sheet with Delete + Undo). Migrations `20261024120000_sprint5_projects`, `...120100_..._service_role`, `...120200_..._system_appliance_ownership` applied; SQL test `supabase/tests/sprint5_projects_test.sql` (foreign-document check skipped when the second test user has no document).

Still open:

- [ ] Purge job for soft-deleted projects (and their storage files) after N days; N is the user's call.
- [ ] Receipt scan: Google (Document AI / Textract, SRS v2.0) is not set up; a Claude Vision `extract-receipt` function (like `scan-label`) would work today.
- [ ] Free-limit is enforced in the repository only (the database cannot see the RevenueCat entitlement). Server-side entitlement check later.
- [ ] Contractor payments are NOT budget items (no double count); "Other payment" adds a Labor expense. Confirm this is what the user wants.
- [ ] Derived next steps (missed start, overdue phase, balance due) cannot be snoozed beyond the session; the detail screen has no way to add a stored next step.
- [ ] Photo viewer lives in the Projects feature (Sprint 0's PhotoViewer was never built); move to core with approval. Ghost overlay for 'Take the after now' needs the `camera` package. No way to create a pending pair ("Take the after later").
- [ ] `ProjectsRepository`/budget/etc. queries never ran against the live DB with real data: check `projectsForContact`, overview nested contact select, next-steps snooze filter, category-budget upsert, restore of a deleted project.
- [ ] Docs add flow has no project preselection; Track C diffs the document list before/after and links what is new.
- [ ] Reminders (balance due, after photo, re-seal) persist dates only; scheduling is Sprint 8. "Left behind" / DIY helpers omitted (no `maintenance_tasks.project_id`).
- [ ] Dead classes `BudgetSummary` and `BudgetCategoryRow` in `models/project_budget_item.dart`; delete.
- [ ] Phase 'paused since' and BudgetScale 'PAUSED' marker use no hold date (not stored).
- [ ] Share / History Report on a finished project is a stub until Sprint 9.
- [ ] `Container(alignment:)` in tight rows can expand to full width: `project_form_link`, `projdoc_link_row`, `projdoc_doc_row`, `projdoc_more_row`, `project_form_photo_row`, `project_done_workers` not changed; watch for overflow on device.
- [ ] Invented copy to review: `projects_copy`, `phases_copy`, `budget_copy`, `contractors_copy`, `project_documents_copy`, `notes_copy`, `photos_copy`.
- [ ] Not verified on a device or against the PNGs; regression tests were not reverted to prove they fail.

## Sprint 6 (Home tab), built 2026-10-30

Backend: migrations `20261029120000-120200` (profiles columns, health-score fix for turned-off reminders, `get_home_score_breakdown`) and `20261029130000` (column grants on `profiles`; billing and account-state columns are now service-role only). Pre-flight: `design/SPRINT6_PREFLIGHT.md`.

- [ ] Sprint 7: RevenueCat tier and trial changes must be written by a webhook / Edge Function with the service role (clients can no longer write `subscription_tier`, `trial_*`, `account_status`, `deletion_*`).
- [ ] Nothing calls `markRemindersReviewed`; the "Review your reminders" setup step never ticks. Call it when the maintenance review flow completes.
- [ ] Kit scores 61 and 34 do not match the 50/30/20 weights (compute 67 and 33); fixtures use the kit numbers. Kit "ABOUT 6 MIN LEFT" computes to 5 (per-step minutes 2+2+1); decide which is right.
- [ ] `FIRST 30 DAYS` through day 7 then `DAY n OF 30` is a guess. The algorithm doc shows the score on day 31; the RPC withholds when age < 30.
- [ ] Quick wins card at 4+ overdue and its "back above 50" sentence are unverified.
- [ ] Mark done on Home has no 3-stage completion animation on the healthy Do-this-next card (overdue rows have one: `completion_collapse.dart`) and no "Nice, it's done" sheet. Coming up rows have no long-press menu.
- [ ] Snooze reuses the skip sheet (D6); real snooze needs `maintenance_tasks.snoozed_until`.
- [ ] Freeze banner data is stubbed (no weather source). Bell has no unread data; `/home/notifications` is a placeholder until Sprint 8.
- [ ] "$200 in repairs" consequence line: templates have no column; the card uses the task description.
- [ ] Hero trend row wraps at narrow widths and is bottom- not baseline-aligned; check against the PNG. Banners capped at 2; warranty away rows open the appliance; freeze banner tap does nothing.
- [ ] Promote to core: the pulse dot (a copy now exists in Home setup).
- [ ] `supabase_home_repository.dart` is 431 lines; split the away/insight queries.
- [ ] Docs expiring card overflows by 8 px at 320 wide and 2.0x text when the date shows a year (`widgets/expiring/expiring_document_card.dart`).
- [ ] Day counts used local-midnight differences, which are 39 instead of 40 across a spring-forward change. Fixed in warranty check, photo format and task schedule; grep for other `difference(...).inDays`.
- [ ] Invented copy to review: `home_copy`, `home_healthy_copy`, `setup_copy`, `home_problem_copy` (error messages, empty Coming up / Insights, documents / paused / celebration insights, "Marked done", "Syncs when you're back online").
- [ ] Not verified on a device or against the PNGs.

## Sprint 7 (Settings & Premium), built 2026-11-18

Backend: migrations `20261118120000-120300`, `120500` applied (subscription columns + `subscription_events`, pg_cron/pg_net + Vault cron secret, `get_account_summary`, request/cancel deletion, data export, daily purge 03:15 UTC + export retry every 10 min). Edge Functions `revenuecat-webhook`, `sync-subscription`, `export-user-data`, `purge-deleted-accounts`. Pre-flight and decisions: `design/SPRINT7_PREFLIGHT.md`.

- [x] Free-limit triggers applied 2026-11-18 (`20261118120400`, KL001, 25 docs / 2 projects / 10 contacts); checked: a free user at the limit is blocked, `authenticated` cannot call `is_premium`. Caleb's dev account `dev@keystona.app` is comped Premium (`subscription_store = 'manual'`, set 2026-11-18). Account `37313196…` (27 docs, 11 projects, free) would be blocked from adding more.
- [ ] Comped accounts: once RevenueCat keys exist, `sync-subscription` / `revenuecat-webhook` would rewrite a `manual` account to free. Make both skip rows with `subscription_store = 'manual'` before setting the keys.
- [ ] **External setup deferred by Caleb** (remind him): App Store Connect, Play Console, RevenueCat dashboard (prod keys; `AppConfig.revenuecatAppleKey` still defaults to a `test_` key), Supabase secrets `REVENUECAT_WEBHOOK_AUTH`, `REVENUECAT_SECRET_KEY`, `RESEND_API_KEY`, `EXPORT_FROM_EMAIL`, production SMTP. Checklist in the pre-flight §9.
- [ ] Purge cannot revoke Sign in with Apple tokens (no Apple refresh token stored). Needed before launch for SIWA accounts.
- [ ] Day-27 trial reminder is promised on the paywall and Plan but nothing schedules it (D14).
- [ ] Paywall fine print has no charge date (Apple trial is a calendar month); kit shows one.
- [ ] Terms, Privacy, What's new have no URLs (rows and paywall text do nothing).
- [ ] Export: storage serves the `index.html` link page as text/plain; the email (when configured) carries the links. Report preview has no address. Home History Report is a stub until Sprint 9.
- [ ] Household is its own sprint (H1); legacy `settings_household_screen.dart` stays, Hub row hidden. Legacy `settings_notifications_screen.dart` is Sprint 8. Both still fail the hard-coded guard.
- [ ] Delete dialog: no "Manage subscription" link (no management URL without RevenueCat).
- [ ] Core-worthy widgets built locally: password field (`ProfilePasswordField`; `AuroraTextField` has no `obscureText`), settings row/section/top bar/page header, usage meter, back link, mono section label, radio card.
- [ ] Invented copy to review: `settings_copy.dart` (`SettingsHubCopy`, `SettingsDataCopy`), `subscription_copy.dart` (paywall unavailable/premium states, Plan footers, gate sheet bodies, projects headline "You already have 2 projects").
- [ ] Not verified on a device, against the PNGs, or with a sandbox purchase.

## Sprint 8 (Notifications), parked 2026-11-18

Pre-flight done (`design/SPRINT8_PREFLIGHT.md`, decisions D1-D22 unanswered); nothing built. Caleb parked it for lack of time. Needs Firebase setup by Caleb (project, APNs key, FCM service account secret, Android icon). Until then: no inbox (the bell opens a placeholder), overdue status never written, `profiles.timezone` never written, the day-27 trial reminder promised on the paywall is not sent.

## Sprint 9 (Home History Report), built 2026-11-19

Ships at launch, Premium (Caleb, 2026-11-18). Migrations `20261119120000-120200` applied (home_reports, report_rate_limits, `reports` bucket, builders, publish/attach/update/revoke RPCs, service-role lookups). Pre-flight and decisions: `design/SPRINT9_PREFLIGHT.md`.

- [x] SQL test `supabase/tests/sprint9_reports_test.sql` PASS (2026-11-19, run from the terminal CLI: the VS Code extension silently declines the Supabase MCP's confirmation for SQL with DELETE/DROP).
- [x] Edge Function `r` deployed (v1, verify_jwt false, trimmed `_shared/sentry.ts`). Smoke-tested: unknown token / code 404, POST 405. A real link still needs an end-to-end check from the app.
- [x] `export-user-data` redeployed (v3) with `home_reports`; uid-prefix filter kept.
- [ ] Domain: links use `<SUPABASE_URL>/functions/v1/r/<token>` until `keystona.app` + a web viewer or Supabase custom domain (deferred setup; change `AppConfig.reportBaseUrl`).
- [x] PDF fonts: Inter Regular/Bold + JetBrains Mono bundled under `apps/keystona/assets/fonts/pdf/` (OFL licences beside them), loaded on the main isolate and passed into the render isolate. Helvetica dropped every character above U+00FF (curly quotes, en dashes, the `•` masks).
- [x] `ReportFormat.safe` (the Helvetica workaround) removed: masks print `••••4421` as in the kit, and curly quotes and dashes print as typed.
- [ ] `image` pinned `>=4.4.0 <4.5.0` in pubspec (image 4.11 needs archive >= 4.0.10; pdf 3.12 caps archive at 4.0.9; newer pdf/printing need Dart 3.12). Lift when the SDK moves up.
- [ ] Preview has no QR / verify code until published; "Add them to the end" lists documents instead of rasterising them (ZIP carries originals); flowing sections can exceed the builder's page count.
- [ ] ProjectShare "already in your report" sentence needs the report's project ids on the active-report row (config not returned); invented note used. Free users can share the before/after image (only the link is Premium); decide.
- [ ] "Add receipt" from the builder opens a blank document upload (no prefill).
- [ ] Transferable warranty / coverage columns and a real home inventory are later work (D10, D11).
- [ ] Invented copy to review: `report_copy`, `report_builder_copy`, `report_share_copy`, `report_pdf_copy`, `project_share_copy`, `project_page_copy`.
- [ ] Not verified on a device, against the PNGs, or by opening a real link in a phone browser.

## Onboarding address search, 2026-11-20

- [x] **Address suggestions use Apple Maps on iOS** (`AppleMapsAddressSource`, Swift `AddressSearch` in `AppDelegate.swift`, channel `keystona/address`; Caleb chose it 2026-11-20). Free, no API key, no location permission. A pick makes one extra lookup for street, city, state and ZIP.
- [ ] **Android has no address search.** It keeps the typed "street, city, ST 12345" fallback (`ParsedAddressSource`, with a hint under the field). Add a source (e.g. Google Places) when Android ships.
- [ ] **Year built and square feet from public records** (kit OnbProperty, motion C11 "county records" tag): Apple Maps does not provide them. Needs a property-data provider; until then both fields are typed.

## Motion audit (simulator contact sheet + fixes), 2026-11-26

Contact sheet: https://claude.ai/artifact/DbHCWk9x5KQNrKbMEFHPjX (board vs app, before/after, audit log). Uncommitted until Caleb asks.

- [x] **Recorded against their boards:** C10 (Docs), B9, B4, D3 + D3-back, C7, D2, C8, D1, A7 (Projects), D6. Matched: B4, D2, C8, A7, D6.
- [x] **Fixed and re-recorded (Caleb's calls):** swipe Delete is `coralDeep` with a trash icon (`aurora_swipe_delete`); `ConfirmDialog` destructive button is coral (was cobalt since fe3c9f7, every delete dialog); Docs tab skeleton mirrors the loaded page; peek has the modal shadow and a placeholder page instead of a blank card; Snooze until is the board's 2×2 tiles; All tasks × returns to this month.
- [x] **Next due date after a completion** (error-handling.md §14.2): `TaskSchedule.nextAfterCompletion`, early/on time from the due date, late from the completion date; month ends clamp (Jan 31 + 1 month = Feb 28/29). Used by swipe/quick done, task detail log (so Home Mark done and the offline replay too). Checked on the server: done + Undo leaves the task as it was; a kept early check-off moved a monthly task Dec 26 → Jan 26, 2027.
- [x] **False "That didn't save"** after a saved swipe-done (seen once, POST 201 + PATCH 204): `TaskActions` now catch only the write; toast and refresh failures are reported to Sentry (`TaskErrorReporter`, stage tag only, no task text) instead of reverting. Root cause not pinned.
- [x] **Skips follow the completion rule** (Caleb): `skipTask`, `SkipPlan.nextAfter`, the skip sheet and task menu previews and `task_detail_view.nextAfterThis` all use `nextAfterCompletion(task, today)`; previews equal the written date. Server functions (`generate-maintenance-tasks`, `generate-item-tasks`) not audited for due-date recompute.
- [x] **Offline check-offs never synced (batch 1, finding 9):** `isOnlineStream` only fired on a change (Force offline off, or a launch with no network, kept the wrong state); with no screen watching the task the completer's `taskDetailProvider` (autoDispose) was disposed mid-save, so `logCompletion` threw and `replay` swallowed it; the queue treated an unknown connection as online. Fixed (`connectivity_service`, `home_task_completer_provider`, `offline_task_queue_provider`, `home_offline_queue` `replay(onError:)`); failures go to Sentry. Re-checked on the simulator: D9 syncs and folds.
- [x] **One offline banner everywhere (Caleb):** the shared `OfflineBanner` (kit HomeOffline) sits at the top of all five tab roots plus Phases and Budget, with a per-screen second line (Projects "EDITS NEED A CONNECTION" and Settings "SAVING NEEDS A CONNECTION" are invented copy); on Tasks it also carries the sync ("Back online · syncing N changes" → lime "All synced"). The shell's floating D5/D9 pills, `shell_banner_layer`, `shell_banner_pill` and `offline_sync_banner` are deleted, along with their unused tokens. Home keeps its A9 chip. Supersedes the P11 "banners above the tab bar" decision.
- [x] **Document previews show the real file (Caleb):** no document has a `thumbnail_path` (nothing generates thumbnails), so every document page drew a placeholder. `DocumentFirstPage` (shared by the detail card and the peek) shows the photo for images and page 1 for PDFs (`PdfFirstPage.render`); the placeholder only while loading or on error.
- [ ] **Thumbnails are never generated:** every upload leaves `thumbnail_path` null; previews render the file itself (fine for small files; a big PDF renders page 1 on each open). Consider generating thumbnails server-side.
- [x] **D10 failure row rises from the bottom (Caleb):** its space grows smoothly (nothing below jumps) and the row rises its own height with a fade (`upload_failed_row.dart`).
- [ ] **`HomeNotifier.build` treats a loading connection as online:** an offline launch tries one replay (now reported, not hidden). Left as is so the Home skeleton isn't delayed.
- [x] **Snooze sheet is taller than its tiles:** opens with `AuroraSheet.showAuto` and hugs its tiles (2026-11-28). Not compared with the kit PNG yet.
- [ ] **Peek can't show the row's own thumbnail first:** `DocsTabItem` and search hits carry no `thumbnailPath`; a placeholder page covers the load.
- [ ] **Docs skeleton matches the no-urgent layout:** with a document expiring within 30 days, the big "needs attention" card still appears when data lands.
- [ ] **A7 arch sits above the large title** on every refresh screen; the board opens the gap between the title and the list (accepted in P6/P11, noted only).
- [x] **Batch 1 (of 5):** D5-banner, D10, O4 match; D9 fixed (above). Projects has no kit offline banner, so the TEST_CHECKLIST D5-banner line is corrected.
- [x] **Batch 2 (of 5), fixes verified (full suite 3665/3665, analyze, guards; re-recorded on the simulator):** D7 reorder, C9 on Project → Documents, B4 on journal notes and plain expenses, B9 on journal notes, plain expenses and Yours reminders match (each Undo checked; reorder and reminder restore checked on the server). Findings 14–20 below are open.
- [x] **(14) Receipt view B4 (Caleb: "may change"):** `BudgetCategoryBody` spots the new/restored line and `BudgetReceiptView` opens its trip, grows it in and flashes lime (a new trip grows in whole; the add that flips a category to receipt mode flashes too). "1 LINE" / "1 TRIP" / "1 STORE TRIP" singulars in `BudgetCopy`. No swipe-to-delete there (not asked).
- [ ] **(14) Not covered:** in "By item" a new line merges into its item group with no flash.
- [x] **(15) Linked contractor B4 after the sheet:** the new row is held back while `ContractorEditSheet` is open and grows in + flashes when it closes (save or cancel).
- [ ] **(15) Sheet title "Edit contractor" for a new link:** `ContractorsCopy.editTitle` is invented and the kit has no add-specific title.
- [x] **(16) Newest log on top:** history sorts completed date desc, then `created_at` desc, then id; the new top row scrolls into view. Fixed a latent `late final _known` in `TaskHistoryLogCard` that could stop the flash.
- [x] **(17) Expiring tabs:** `AuroraGlideGroup` (wrap: false), pill 32 pt (kit 38, Caleb asked for shorter), container fully round; `ExpiringEmptyRange` fades the empty line and grows/shrinks its space so the footer moves. Strings moved to `DocsCopy`.
- [ ] **(17) 44 pt target workaround:** `AuroraGlideGroup` with `wrap: false` doesn't enforce 44 pt, so the tabs wrap it in a tap catcher. A built-in option in the shared widget needs Caleb's OK. The footer still passes briefly over the fading rows.
- [x] **(18) Filter chips glide:** Link documents, Journal, Appliances/Systems (`item_filter_bar` runs the group on indexes because All is null). Form/sheet chips and Emergency left alone.
- [x] **(18) Journal empty line pops in:** `NoteFilterEmpty` (journal copy of `ExpiringEmptyRange`) fades the line and grows its space (2026-11-28).
- [x] **(19) Add a reminder on Around the house:** opens the form with `?link=around-the-house` (no router change); a fixed "Belongs to · Around the house · NOT TIED TO A SYSTEM" field (invented copy, kit draws none) replaces the picker; saves with null link ids (category `interior`). Editing a house-wide reminder no longer demands a system. Checked on the server.
- [x] **(20) Phases reorder mode like the board (Caleb):** numbered rows, "Hold and drag to change the order", each phase's dates, Edit details + Delete per row, no overview card; chip "Order saved", dates stay.
- [x] **(20) Phase delete confirm + B9 exit (2026-11-28):** Phases screen asks first (`ConfirmDialog`, invented copy in `phases_copy.dart`, approved by Caleb: "Delete this phase?"; the kit draws none, it goes straight to Undo) and the row exits (`PhaseExitRow`) in normal and reorder mode before the soft delete + 10 s Undo.
- [ ] **(20) Still open:** PhaseEdit's "Delete this phase" (`phase_form_screen.dart`) deletes with no confirm (the confirm could move into `PhasesDeleteFlow`). The eyebrow above "Phases" stays in reorder mode (the board omits it). `phases_screen.dart` is 459 lines.
- [x] **(21) Yours reminders never flashed; "Added" showed the UTC day:** an opaque `ColoredBox` over each Yours row hid the B4 lime (since 63199cd); `RemindersCopy.yoursMeta` formatted UTC. Both fixed with regression tests.
- [x] **Batch 3 (of 5), fixes verified (full suite 3704/3704, analyze, guards, no duplicate routes; re-recorded on the simulator):** C13 switch, Home segments, New project chips, steppers, A6 shake and the R6 hard cuts matched. Findings 22–32 (Caleb's calls) fixed:
  - **(22) Over-budget look at the crossing:** `BudgetHero` drives bar and count from one controller; coral, OVER and the chip pop only when the count passes the budget.
  - **(23) Growth after the sheet closes:** every budget save/delete/edit takes the overview hold; `afterClosed` (receipt_fly) releases it (or launches the receipt flight) once the route is dismissed. Undo snackbars show then too.
  - **(24) Total card double count:** the sheet freezes its budget snapshot on Save/Delete.
  - **(25) Project page stale after budget writes:** `project_budget_provider` now invalidates the project detail/done data providers (and the detail provider after Edit budget).
  - **(26) Glide:** project tabs, Photos segment, expense cost segment and category chips use `AuroraGlideGroup`. The Photos segment's corners are now fully round (the shared pill's shape).
  - **(27) Add a contact sheet:** `showEmergencySheet` (emergency feature) opens on the root navigator, capped below the status bar, hard cut; shutoff setup sheets use it too.
  - **(28) Emergency forms jump to the bad field** (`revealEmergencyField`, no scroll).
  - **(30, 31) Premium unlocked:** no yellow underlines (own Material); laid out as MxPremium (title + chip, card, centred renewal, cobalt Manage).
  - **(32) Every Save plays arch → Saved → hold before closing (Caleb):** expense and budget edit sheets, Save pair, Link documents, photo captions, Edit system, Log service, Edit category, "Looks good, keep N" now use `runSave`. Rule in CLAUDE.md.
- [x] **(29) Budget chart labels:** `BudgetChartLabels.place` lays out trip tags, TODAY and the cap in priority order, clear of each other and the trip dots, inside the chart (checked over budget on the simulator).
- [ ] **(32) Header Save sizes:** budget sheet headers now use the compact 36 pt `SaveButton` (was a 46 pt `PrimaryButton`); the Edit category sheet's Save moved from the title row into the body (`AuroraSheet`'s title pill can't show a save status; a `confirmStatus` option would be a core change). Link documents' bottom CTA now plays the full save too at the kit's 54 pt (`SaveButton(expand: true, large: true)`; `large` added to the core `SaveButton` with Caleb's OK, 2026-11-28).
- [x] **(23) Category screen** holds its total until the sheet closes (`BudgetReceiptFlyHost` with no bar; a covered overview follows the hold but leaves the flight to the page on top), 2026-11-28.
- [ ] **(23) Receipt saved from a category screen** gets no flight (no bar to land on there; before the fix it flew to the hidden overview bar). Check against the kit/board.
- [ ] **(27) Other raw `showModalBottomSheet` sheets** outside Emergency may also sit under the status bar at full height; not audited.
- [x] **Bath fixture total:** test-only id collision: seeded lines and the fake repository's new lines were both `item-N`, so the first added line replaced Demo crew ($1,200). Seeds are now `seed-item-N`; regression test in `budget_provider_test.dart`. Production ids are UUIDs.
- [x] **Files over ~300 lines:** split to `budget_expense_form.dart` 302 (+ `budget_expense_submit.dart`), `contact_form_sheet.dart` 318 (+ `contact_form_fields.dart`), `premium_unlocked_view.dart` 226 (+ `premium_unlock_row.dart`).
- [x] **Unused tokens:** `AuroraMotionPremium.unlockTile` / `unlockGlyph` removed.
- [x] **Batch 4 (of 5), fixes verified (full suite 3718/3718, analyze, guards; re-recorded on the simulator):** C1 Home, C1-P6 and A9 (All synced) matched. Caleb: fix all.
  - **(33) Quick-done Save:** the sheet writes through `runSave` (arch → Saved → close); a failed save keeps it open; a swipe-dismiss still commits as before.
  - **(34) Home after a Tasks-side write:** `homeProvider` is invalidated after every maintenance write (done, skip, snooze, undo, log, edit, delete, offline sync). Home's own Mark done path is untouched.
  - **(35) +N chip:** sits in the trend label's slot as an overlay; the trend fades under it. Nothing moves or is covered.
  - **(36, 37) C3:** chips roll up from 0 on first show per session; chip roll and bell wobble wait for the page's reveal.
  - **(38) D3 Back from search:** `Peekable` keeps a live registry per document id so Back finds the row even if the list rebuilt; the agent could not reproduce the original cut in a test, but on the simulator Back now shrinks into the search row.
- [ ] **(34) maintenance ↔ home imports:** maintenance providers now import `home_provider.dart` (Home already imports maintenance).
- [ ] **(33) Retry after a half-failed completion** (completion row written, task update failed) can write a second completion row (same as before).
- [ ] **A9 drain on screen:** the keystone turning coral and dropping wasn't seen (the Force offline switch lives on a pushed page). Phone pass: airplane mode off while Home shows.
- [x] **Batch 5 recorded (2026-11-27, sheet v13):** A10, MR-1 sweep and the M1 sample match; A8 and B2 differ. Open, waiting on Caleb: 39 Home stale after a setup step (system/document writes don't refresh Home); 40 A8 never plays (Home swaps setup layouts at every step count); 41 B2 card page ignores a slow edge-swipe; 42 Premium carries over after switching accounts until a cold start (S-2); 43 Plan page says FREE for dev@ (reads RevenueCat only); 44 Tasks with no tasks shows "all caught up"; 45 empty arch 64 pt vs board 150 pt; 46 Settings home row fills in late. M1-8 dialog grow and A10 Low Power stop go to the phone pass. C6 needs a real finger.
- [x] **Fixes 39–46 done (2026-11-28, sheet v14):** verified (analyze 0 errors, suite 3763/3763, guards clean, each test fails without its fix) and re-recorded. The sheet is at 510 of 512 files: the next batch needs more pruning (`.motion-audit/strip.py` tiles frames into one file) or a second artifact.
- [ ] **"Review your reminders" can't be completed in the app.** `HomeNotifier.markRemindersReviewed` has no caller and `AppRoutes.maintenanceReview` isn't registered (route needs Caleb's OK). free@ had `profiles.reminders_reviewed_at` stamped by SQL so its setup finish could be recorded; undo with `update profiles set reminders_reviewed_at = null` for free@. free@ also gained an electric panel shutoff (Garage, left wall by the side door).
- [ ] **Flutter 3.50.1 deprecations:** about 1,197 analyzer infos (`material.dart`/`cupertino.dart` deprecated in favour of `material_ui`/`cupertino_ui`; a separate migration). Sentry `attachViewHierarchy` is now experimental (warning). `analysis_options.yaml` gained excludes for build/, android/, ios/.
- [x] **Flaky Home test was a real double fire:** `HomeBody._stack` swapped the outgoing layout from a plain child to a `Positioned`, remounting it so the finish replayed its rise + success haptic while fading out (the 50 ms haptic throttle hid it in fast runs). Every child is now a keyed `Positioned`; the test uses a fake haptic clock.
- [ ] **Phone pass (Caleb):** Reduce Motion + haptics walk (M11-7), app-switcher cover, Low Power Mode, C4/C5 camera, D4 pinch, D5 big upload, C6 drag, first sheet after a cold start; C2 receipt flight (the receipt picker is camera-only), with and without Fail next save.
- [ ] **Test data left on dev@:** a "Hot tub" document category; extra "Replace HVAC filter" completions dated 2026-11-26; check-offs of Test smoke, Service furnace, Clean gutters (2026-11-26); an "…Audit upload" photo document. Batch 2 on Guest bath remodel: two journal notes ("Audit note one/two"), expenses "Audit grout bag" and "Audit tile spacers" (Materials) and "Audit towel hook" (Fixtures), four linked documents, Kim Builders and Bright Line Electric linked, expense "Audit caulk tu" (Materials), house-wide reminder "Check attic vents" (due 2026-12-10); two more Replace HVAC filter logs (task now due 2027-03-26). Batch 3 on Guest bath remodel: expenses "Grout and sealer" ($120, Materials) and "Vanity" ($7,250, Fixtures), so it is $68 over budget. A Backyard deck test expense "Composite boards" was soft-deleted. Batch 4 on dates@: property created_at moved back 40 days (original 2026-11-20 06:36:45.755995+00, property d160375d-…) so the Home Health score shows; put it back with `update properties set created_at = created_at + interval '40 days' where id = 'd160375d-d7b3-45c9-8c05-aedd3360c717'`. Four overdue tasks marked done (three on Home, one on Tasks; one synced from offline). Also on dates@: task "Audit chip check" (Roof, one-time, due date moved to 2026-11-26 and marked done) and the remaining overdue tasks done (Tasks and Home). Batch 5 on empty@: system "Audit furnace" (HVAC, reminders off) and one Maintenance Records document named "image_picker_…Audit receipt…" (setup steps 1 and 4), so empty@ no longer shows the day-one Home, empty Docs or empty Systems (QA H-1, D-1); restoring needs Caleb's OK.

## Motion rollout (C10 / B9 / B4 / C9 everywhere, C2, D3, renewal progress), built 2026-11-26

- [x] **C10 skeleton → content reveal on every skeleton screen** except Emergency (R6): Projects (12 screens + 5 panels), budget (2), Settings (export, reminders, hub premium slot), Report (builder, preview, projects sheet), Subscription (plan, purchase section), Home profile (9), Home (first load only; refresh, state change and tab return don't replay), Onboarding (persona, climate sheet), Documents (categories, detail, search, upload, expiring), Maintenance (reminders, task detail/form/history/log/review, year).
- [x] **Fixed: the reveal never played on the Docs and Tasks tabs** (and categories, year): `fillRemaining` toggled while loading swapped the sliver type and rebuilt the switcher. `fillRemaining` is now only for the error view.
- [ ] **C10 not wired:** `home_edit_screen` and `project_form_screen` (full-page Scaffold forms; the skeleton overlay sits in an unbounded box), photo comparison / pair maker (full-bleed viewers). Empty and error states appear without a reveal (outside the switcher). Reminders/report builder that load straight into Empty or Error get no reveal. Search start's skeleton is no longer a scroll page, so no pull to refresh while it loads.
- [x] **B9 swipe to delete** on journal notes, budget expenses (category page) and the Home reminders "Yours" rows, each on its existing delete + 10 s Undo. Note and expense deletes have no confirm dialog today, so the swipe doesn't add one (expenses: online check only).
- [ ] **B9 skipped where it would invent a delete:** appliances/systems (delete only in the edit form), item photos (confirm, no Undo), phases (reorderable + confirm), contractors, project documents (unlink, nested C9 groups), document categories (own confirm panel with a move target), expiring, search, task rows (C7).
- [x] **B4 saved row leads:** posted journal notes, newly linked contractors (no behaviour test: picker flow), new/restored expenses, new/undone reminders, task history log.
- [x] **B4 on the Log service sheet:** `ItemHistoryTimeline` (shared by appliance and system detail) grows in and flashes a newly logged entry; entries that arrive with the first log load are the baseline.
- [ ] **B4 gaps:** the first-ever service entry on an item with no history shows the card without a flash (the timeline isn't built when empty); Phases quick-add chips not wired.
- [x] **C9 re-sort:** notes journal, link-docs picker, appliances and systems filters, expiring range tabs (per urgency band). Filtered-out rows stay built (tests use `.hitTestable()`).
- [x] **C9 on the budget receipt search:** `budget_receipt_model` keeps every trip/item row with a `visible` flag; matched totals and "N MATCH" meta unchanged; "Nothing matches" sits below the collapsing list. (By-item re-sort untested: the fixture has one item group.)
- [ ] **C9 skipped:** document search (server query).
- [x] **C2 receipt into the budget:** on a successful save the receipt thumbnail (decoded at 96 px) flies on the root overlay into the end of the bar (500 ms, `AuroraMotionBudgetFly`); the bar growth, count-up and chip wait for the landing. Failed save / failed receipt upload / no bar / Reduce Motion: no fly. The category page has no bar, so it behaves as before. The form's `_save` wiring has no widget test (`PhotoPicker` can't be faked).
- [x] **D3 Back shrinks into the row:** `peek_viewer_route.dart`; forward stays instant, Back shrinks the viewer into the row re-measured at pop; gone row or Reduce Motion fades. The non-peek open (document detail) is unchanged.
- [x] **Renewal uploads show real byte progress:** `StreamedStorageUpload.toBucket(...)` is shared by uploads and renewals; `DocumentRenewalStore.putFile` / `DocumentRenewer.renew` take the `File` + length.
- [x] **Split:** `phases_screen` (540 → 425, `phases_frame.dart`), `appliance_detail_screen` (484 → 183, `widgets/appliance_detail/appliance_detail_body.dart`). Budget fly tokens folded into `aurora_motion.dart`.
- [x] **`project_documents_screen.dart` split** (573 → 451; `widgets/projdoc_list_parts.dart`).
- [ ] **Not watched on the simulator or a phone yet.** Rows: `design/motion/TEST_CHECKLIST.md` (C10-all, B9-more, B4-more, C9-more, C2, D3-back, D5-renewal).

## Motion P11 (audit), built 2026-11-26

Decisions (Caleb, 2026-11-26): P6 calls a (sync chip by the bell), c (~1.4 s with 2 overdue) and d (firm lock haptic) kept; b overruled (keystone locks lime with an olive edge, as `MoPull`). B2 and the barrel export not approved. Banners above the tab bar and C4 fly approved.

- [x] **Perf gate, ProMotion: passes (2026-11-26, iPhone 17 Pro Max, profile).** `make motion-perf DEVICE=<id> GATE=promotion` (needs `--no-dds`, now in the Makefile; `flutter test` has no `--profile`). After one unmeasured warm-up pass (Caleb): gallery p95 3.3 ms, sheets 2.6 ms, no frame over 16 ms; navigation passes. Scenario fixes: the gallery never settled (looping demos), sheet buttons were off screen, an ambiguous finder, a check one frame early. The test run replaces the app on the phone (same bundle id): reinstall after.
- [ ] **Perf gate, 60 Hz (pre-release blocker):** needs an iPhone 11-class device (none yet). `make motion-perf DEVICE=<id> GATE=60hz`.
- [ ] **First sheet / dialog after launch costs 28–31 ms once** (Impeller builds the pipeline on first use; steady state is under 2 ms). Not in the gate (warm-up). Judge it by eye on the phone; pre-drawing off screen at startup is the only lever.
- [ ] **Fidelity gate = watched by a person** (no goldens against `design/motion/frames/`; Flutter renders can't match the HTML boards pixel for pixel). Contact sheet (board frames vs simulator recordings): https://claude.ai/artifact/DbHCWk9x5KQNrKbMEFHPjX; ✅ rows in `design/motion/TEST_CHECKLIST.md`. The 27 snapshot goldens in `test/goldens/motion` still guard the core motion against regressions. Haptics and the app-switcher cover need a phone.
- [ ] **Parked (Caleb, 2026-11-26: iOS only for now). A7 does nothing on Android.** `AuroraArchRefresh` is a `CupertinoSliverRefreshControl`, which needs overscroll; Android's clamping physics never overscrolls, so pull to refresh is gone on Android on all 16 screens (Home included). Fix before Android ships (bouncing physics on those scroll views, or an Android fallback).
- [x] **A7 everywhere except Emergency:** 13 sliver screens swapped in place; `projdoc_sheet_frame` (was a `SingleChildScrollView`) and `report_preview_pages` (was a `ListView`) converted to `CustomScrollView`. The sheet frame adds the arch only when it has an `onRefresh`. Emergency contacts, contact detail and insurance keep `RefreshIndicator` (R6). `phases_screen` split (549 → 469 lines; reorder hint and saved chip in `phases_reorder_widgets.dart`).
- [x] **A7 keystone locks lime with an olive edge:** `ArchTone.keyStroke` (nullable, additive; every other arch paints as before, goldens unchanged); `AuroraArchRefresh.lockKeystone` returns `(y, fill, stroke)`. Failure still drops coral.
- [x] **O4 sheet drag spring:** `AuroraSheetController` (`aurora_sheet_route.dart`) settles a released drag back open on `AuroraMotion.spring` with the release velocity; only for `SheetMotion.full` (Reduce Motion fades, Emergency none). A fling toward closed and programmatic open/close are unchanged.
- [x] **Floating banners above the tab bar** (`lib/core/router/shell/`): 12 pt sides, 12 pt above the 84 pt tab bar (96 pt from the bottom at 390 pt), pointer-transparent, rises with the tab bar under larger text. Tasks shows D9 (only while changes wait or sync: "Back online · syncing N changes" → lime "All synced"); Docs shows D5 "Offline · uploads will finish when you’re back" while offline. Home and Projects keep their kit inline banners, Settings shows none, so there is never a second offline message. On `/emergency/**` the pill hides in the same frame (hard cut). The inline D9 banner is gone from Tasks; the "Couldn't sync" snackbar moved into `tasks_tab_content.dart`.
- [ ] **D5 "Back online · finishing up" phase not built**, and the board's cloud/check icons in the pill aren't drawn (text only). No upload queue exists to bind it to (S7).
- [x] **C4 fly into the Docs tab:** after a camera scan saves (not a renewal, not a library/Files pick, not a failed save) the first page, decoded at 240 px, flies to the Docs icon on the root overlay; the icon bumps to 1.3 and an ink count badge pops. The badge clears when Docs becomes the current tab. Reduce Motion: badge only. Timings (550 ms flight, 120×156 start, 0.2 end scale) are read off `MmScan`: check on the simulator.
- [x] **Shell tokens folded** into `aurora_motion.dart` as `AuroraMotionShell`.
- [ ] **B2 not approved (2026-11-26):** `CardOrigin.fromLastTap` still hit-tests the last pointer-down; cards don't report their own `Rect`.
- [ ] **Barrel export not approved (2026-11-26):** `aurora.dart` still doesn't export `aurora_empty_arch`, `aurora_pressable`, `aurora_arch_refresh` (import them by path).
- [ ] **Cold-start Emergency deep links:** `LaunchGate` skips the arch only when `defaultRouteName` starts in `/emergency`. The app handles no notification taps (no `getInitialMessage` / `onMessageOpenedApp`) or universal links yet, so those paths don't exist to test. When they're added, make a link that resolves after launch skip A2 too.
- [ ] **Remote motion flags:** `MotionFlags` is only the local all-on default; there is no remote config source. Defaults reviewed: all on.
- [ ] **Not watched on the simulator or a phone yet.** Rows: `design/motion/TEST_CHECKLIST.md` (A7, A7-P11, C4, D5-banner, D9, O4).

## Motion P6 (Home), built 2026-11-22

- [ ] **C11 onboarding address parked (Caleb, 2026-11-22):** the kit's OnbProperty draws no map and no house card, the app has no map view and there is no county-records data.
- [x] (P11: swapped everywhere, keystone now lime + olive edge) **A7 on Home only:** `AuroraArchRefresh` (`lib/core/widgets/aurora/aurora_arch_refresh.dart`, approved by Caleb) replaces the Home refresh control. Swap the other 14 `RefreshIndicator`s in P11. The locked keystone is olive, not the board's lime fill with an olive stroke (`ArchPainter` paints one colour per piece; lime alone vanishes on white). Adds one firm haptic at the lock on success; a failed refresh drops coral with no haptic and no tip-out.
- [ ] **A9 chip sits on the eyebrow line, left of the bell,** not in the bell's row as on the board: there it left ~144 px for the greeting, which wrapped. The header grows ~20 px (animated) while the chip shows; with no chip the kit layout is unchanged. A rejected entry shows "Couldn't sync" (amber words) for the hold, then fades.
- [ ] **A11 rings, not stones (Caleb, 2026-11-22):** the Maintenance ring rests at 34 % while anything is overdue; a pillar that goes up lifts its ring 4 px and a ripple pulses out (1080 ms). The crack has no ring equivalent. A ring that went up while overdue tasks remain brightens, then dims again. The dim fade (300 ms) is my own value; the board has none.
- [ ] **C1 with exactly 2 overdue:** the fold now plays before the card swaps to "Do this next", so the write waits for the fold. The score roll and the Undo toast come ~1.4 s later than with 3+ overdue; a failed write pops the row back after it folded.
- [ ] **A8 plays only while Home is on screen:** a step finished on another tab draws the new state statically (no state kept outside the screen). The final "Your home is set up." panel rises 630 ms after the last segment starts dropping, with a success haptic.
- [ ] **Not watched on the simulator or a phone yet.** Rows are in `design/motion/TEST_CHECKLIST.md` (A7 … C1-P6).
- [x] **S12 checked:** the offline queue is SharedPreferences JSON (NSUserDefaults on iOS). With no data-protection entitlement, iOS app files get `NSFileProtectionCompleteUntilFirstUserAuthentication`, which is the spec's minimum. Entries hold task ids and dates only (no PII). The queue is cleared when the signed-in user changes or signs out (`HomeSessionNotifier.build` → `clearHomeLocalData`).
- [x] **C1 leftovers from P5 done:** the Health card pulses 2.5 % when the pip lands (`HealthPipTarget.landed()`); "Do this next" flies the pip; the 2 → 1 fold plays.
- [x] **Tokens folded** into `aurora_motion.dart` as `AuroraMotionHomeHero`, `AuroraMotionSetup`, `AuroraMotionRefresh`, `AuroraMotionSync`. Hero ring/pulse motion moved to `home/widgets/shared/home_hero_motion.dart` (hero was 599 lines).

## Motion P4 / P5 / P7 / P9 (feature tracks), built 2026-11-21

- [ ] **D11 recap, D14 Home Health chart, E6 weekly note: no screens exist.** Build their motion when the screens are built.
- [ ] **C12 reminder → task** needs Sprint 8 (parked).
- [x] (done in P11) **C4 fly into the Docs tab** (tab bump + badge) and **D5 offline banner above the tab bar** need the app shell. The D9 sync banner sits inline at the top of the Tasks tab; the board puts it above the tab bar (12 pt sides, 96 pt from the bottom). Needs a router/shell OK.
- [ ] **No upload queue:** D5 "a waiting upload keeps its percent in amber and resumes" and D10 "Save for later" are not built. Offline uploads still fail and offer Try again.
- [x] (rollout 2026-11-26) **Renewal uploads have no byte progress:** `document_renewal_repository.dart` still uses `uploadBinary`; move it to `StreamedStorageUpload`.
- [x] (rollout 2026-11-26) **D3 Back doesn't shrink into the row:** the viewer pops with its normal transition (needs a route-level shared element). "Press harder" is a 1.1 s continued hold.
- [ ] **C3 tone ramp follows the kit** (coral ≤ 30 d, amber ≤ 90 d), not the board's amber 30 d → deeper amber 14 d → coral 3 d; "Let it end" not built (kit draws Upload renewal / Remind me). The bell is a wobble on the category tile, once per document per session.
- [ ] **C5 has no scan line:** a moving line while waiting would be fake progress (S7), and the kit's reading card has no page to draw it on.
- [x] **C1 leftovers for P6 (Home)** (done in P6; the Tasks-tab items below stay): the Health card's 2.5 % pulse on pip arrival; no pip on "Do this next"; when overdue goes 2 → 1 the card swaps to "Do this next" and that row skips its fold. The score roll is 300 ms (board) vs the spec's 600 ms; the Tasks-tab strike is instant, not a 220 ms sweep. On the Tasks tab the quick-done sheet now opens ~650 ms after the tap (after the fold).
- [ ] **D2:** the result written on the row in amber only exists for snooze; the squeeze/lift plays inside the overlay after it opens (the row itself doesn't lift first). Blur sigma stays 6.
- [ ] **D7:** the per-slot tick is estimated (ReorderableListView reports no slot changes); step-aside is Flutter's fixed ~200 ms (spec 220).
- [x] (receipt shrink built 2026-11-26) **C2:** the receipt shrinking into the bar isn't built (needs positions across two screens). Over budget stays coral (kit) where the board/spec say amber.
- [ ] **D6 reduced to the kit:** only the New Project sheet's phase list staggers in; the kit draws no budget ring and no next-action screen.
- [ ] **D12 behaviour change:** buy/restore no longer close the paywall on the store callback; they wait for the subscription state to flip to Premium (S10). A restore whose server state stays free now stays on the paywall. Check with RevenueCat once it's set up.
- [ ] **D9:** offline check-offs skip the quick-done sheet (log details can't be sent). Home and the Tasks tab both replay the queue; whichever runs first drains. Home hides queued tasks, so only Tasks rows show the dots.
- [ ] **Not watched on the simulator or a phone yet.** Rows are in `design/motion/TEST_CHECKLIST.md` (D5 … D6).
- [x] **Decisions (Caleb, 2026-11-21):** A12 dropped (no arch doorway; the kit's flat before/after tiles stay). A13 parked until a real server verification step exists (don't play the seal on publish). D8 skipped: no multi-photo capture flow.
- [x] **Fixed on the way:** "Force next upload to fail" was never read (now consumed by the upload); document upload Save now holds Saved before popping (P2 leftover); `SaveOutcome.queued` still unused by a SaveButton (D9 queues from rows, not a form). Streamed upload refreshes an expired session before the REST call. Lazy `late final AnimationController`s in `task_swipe_row` / `completion_collapse` crashed on unmount; now created in `initState`.
- [x] **Tokens folded** into `aurora_motion.dart` as `AuroraMotionUpload`, `AuroraMotionDocs`, `AuroraMotionTasks`, `AuroraMotionYear`, `AuroraMotionOffline`, `AuroraMotionProjects`, `AuroraMotionPremium`.

## Motion P3 (feedback kit), built 2026-11-20

- [x] (rollout 2026-11-26) **Skeleton reveal on the other screens.** `AuroraSkeletonSwitcher` + `AuroraRevealItem` (C10) are wired on the Docs and Tasks tabs only. Each feature patch (P4–P9) wraps its own screens' loading/data swap; Home goes with P6.
- [x] (rollout 2026-11-26, where a delete exists) **Swipe to delete only on Docs → Recent.** `AuroraSwipeToDelete` + `AuroraAnimatedRows` (B9) can go on other deletable lists in their feature patch. Tasks rows don't get it: their swipes are C7 (done / snooze, P5).
- [x] (rollout 2026-11-26) **B4 "saved row leads" only on Docs categories.** Use `AuroraRowEnterOnce` (lists that manage their own rows) or `AuroraAnimatedRows(flashKey:)` where a sheet saves into a list: budget lines, log service, phases, contacts (P5/P7).
- [x] (rollout 2026-11-26) **C9 re-sort only on Project → Documents.** Tasks has no filter chips in the kit. E5 (item page filters) reuses `AuroraResortList` in P8. Standalone `FilterPill`s outside a glide group (`item_filter_bar`, `notes_screen`) don't glide yet.
- [ ] **Odometer is integers only.** The bathrooms stepper (2.5) stays plain text. In the budget expense field the odometer shows only while the field is unfocused. C1 (P5) reuses it for the Health score.
- [ ] **Switch stretch on press.** The knob stretches as it toggles; the "stretch holds while the finger is down" variant isn't built.
- [ ] **Empty arch size.** `EmptyState` draws the arch at the kit icon circle's 64 pt (same slot); the EvEmpty board draws it ~150 pt. Check on a device whether it reads at 64.
- [ ] **Invalid Save:** the task edit form keeps Save enabled when nothing changed (an existing test saves an unchanged edit). The invalid-Save helper (`InvalidSaveSlot`) exists as a copy per feature; move it to core if a third feature needs it (needs OK).
- [ ] **Unlink a document from a project** keeps the everyday 5 s Undo (nothing is deleted, only the link).
- [x] **Undo audit (S2):** all 27 Undo sites restore server-side (RPC or repository); every delete now offers 10 s (five project deletes were at 5 s).
- [x] **Shimmer package removed;** one `AuroraSkeletonScope` controller runs every skeleton, and only while one is on screen.
- [x] **Motion loops in widget tests:** `test/flutter_test_config.dart` sets `debugMotionLoopsEnabled = false` so screens with a looping arch or pulse settle; loop tests opt back in.
- [x] **Board over spec:** flash 1100 ms (spec 1000), switch 240 ms (spec 220), row insert 330 ms (spec 300). Undo after a delete stays 10 s (board shows 5 s; Caleb's decision).
- [x] **Decisions (Caleb, 2026-11-20):** the dotted arch replaces the icon circle in every empty state (Emergency keeps the icon, R7); Save stays tappable when invalid and the bad field shakes (A6). Closes the P2 shake item.

## Motion P2 (arch + saving), built 2026-11-20

- [x] **Shake (A6) is built but not wired.** Wired in P3. `AuroraShake` works, but every migrated form disables Save while invalid, so there's no tap-while-invalid moment to shake on. Decide per form whether Save stays tappable when invalid (the TrValidate board shows it tappable), then wrap the first bad field. The appliance form's `validate()` guard is the first candidate.
- [x] **Document upload Save is status-only.** Fixed in P4 (runSave, Saved holds before the pop). `upload_header` shows `SaveStatus` mapped from `state.isSaving`, but the provider's `_onSaved` listener pops at once, so "Saved" never plays before leaving. Route it through `runSave` in P4, when the upload flow is reworked (D5).
- [ ] **Nothing returns `SaveOutcome.queued` yet.** "Done · will sync" is built and tested, but the only durable queue is Home's Mark done, which isn't a `SaveButton`. Wire it in P5 (D9 extends the queue).
- [ ] **Emergency deep links on a cold start.** `LaunchGate` skips the arch only when `defaultRouteName` or the router's initial path is `/emergency/**`. A link go_router resolves later would still play A2 over Emergency (R6). Check with a real notification or URL in P11.
- [ ] **Small things:** in a narrow pill, "Done · will sync" and "Saved" scale down to fit (not ideal in 36 pt sheet headers; consider a wider min width). The in-button arch holds still after it builds; it doesn't float like A3. Check the launch → A1/A2 hand-off on a device and the app-switcher arch, including Face ID prompts.
- [ ] **Pink frame before launch on the simulator.** On a fresh simulator install, the first ~1 s shows a hotter pink (#FD0B5D) than the app's coral (#FF3B62). It stays the same even when the launch screen is set to blue and after removing the legacy `LaunchImage` asset, so it doesn't come from `LaunchScreen.storyboard` (which now uses the sRGB named colour `LaunchBackground`). Small fix for later (Caleb: non-issue for now); check whether it happens on a real iPhone.
- [x] **Launch screen is plain coral** (Caleb, 2026-11-20): no logo before A1 builds. A2 fades the arch in over 120 ms first. The splash screen is gone: cold starts land on Welcome under the arch, and `/splash` redirects there.
- [x] **App-switcher cover arch** (from P0): the cover now shows the `LaunchArch` image on coral.
- [x] **Hooks** (from P0): `runSave` calls `consumeFailure(DevFailure.save)`; the launch gate reads `first_launch_arch_seen`. `shakeOffsets` was corrected to TrValidate's order (0, −8, 8, −6, 6, −2, 0).

## Motion P1 (navigation), built 2026-11-20 — for P11

- [x] (done in P11, `AuroraSheetController`) **Sheet drag release uses Flutter's spring.** `AuroraSheetRoute` settles a released drag with `AnimationController.fling` (velocity-seeded, Flutter's own spring) and a short snap-back with a timed `forward()`. Wire `AuroraMotion.spring` there (spec O4).
- [ ] **Card passes its own position (B2).** `CardOrigin.fromLastTap` hit-tests the last pointer-down to find the tapped card (the cards only pass an id). Have the shared card widgets report their own `Rect` instead, which can't guess wrong while a list is still scrolling. Needs OK (shared widgets).
- [x] **Sheets above the tab bar.** `AuroraSheet` opens on the root navigator so the page behind sinks on every screen; `category_picker_sheet` and `report_projects_sheet` close via the root navigator (Caleb, 2026-11-20).

## Motion P0 (foundation), built 2026-11-20

- [ ] **Remote motion flags.** `MotionFlags` (`lib/core/motion/motion_flags.dart`) has only the local all-on default. When a remote flag source exists, implement the interface and override `motionFlagsProvider`; P11 reviews the defaults. If flags are unreachable, animations stay on.
- [ ] **CI.** None exists. `make motion-goldens` and `make motion-perf DEVICE=<id> GATE=60hz` are run by hand until it does; so are `flutter analyze`, `flutter test` and the two guard scripts.
- [x] (AppDelegate now draws the `LaunchArch` image) **App-switcher cover has no arch yet.** `AppDelegate.swift` covers the window in plain coral (S5a) on `applicationWillResignActive`. P2 adds the arch from `ArchGeometry` (draw it natively or ship a PDF asset). Check it on a device, including that a system prompt (permission, Face ID) does not flash the cover at a bad moment.
- [x] (the sheet and dialog routes read `EmergencyMotionScope`) **Emergency sheets and dialogs from the shared widgets.** The Emergency routes and the two Emergency-owned sheets (`EmergencySheetFrame.present`, `showAddContactSheet`) hard cut. `AuroraSheet`, `ConfirmDialog` and the action sheets opened from Emergency screens still animate. P1 should read `EmergencyMotionScope.isInside(context)` / `.active` in `AuroraSheet.show` and `ConfirmDialog.show` and use zero duration. The R6 test only proves the route table and the two sheet hosts today.
- [x] **Emergency edge swipe back.** Kept (Caleb, 2026-11-20): the swipe tracks the finger and finishes on release; the Back button is an instant cut.
- [ ] **Hooks for later patches.** Developer > Force next save / upload to fail sets `DevSwitches` (`lib/core/dev/dev_switches.dart`). Nothing reads it yet: P2 (`SaveButton`) and P4 (uploads) call `consumeFailure(DevFailure.save | upload)` before the write. P2 reads `MotionPrefs.firstLaunchArchSeenKey` (`first_launch_arch_seen`).
- [ ] **Not rebuilt in P0:** the C13 knob stretch (board MmControls widens the knob while pressed; P3), `AuroraPressable(circle: true)` has no caller yet (P1 puts it on the circle buttons), `shakeOffsets` order (P2 checks it against TrValidate).
- [x] **Product time rules** (`trialLength`, `trialReminderLead`, `upgradeThrottleWindow`) moved out of `AuroraMotion` into `AuroraProductRules` (`lib/core/theme/aurora_product_rules.dart`), 2026-11-20.

## Copy to review

The agents wrote copy where the kit had none. Review in one pass: documents (`docs_copy.dart`, `categories_copy.dart`), tasks (`tasks_copy.dart`, `task_form_copy.dart`, `reminders_copy.dart`), auth (`auth_copy.dart`), onboarding, and error/empty/snackbar strings generally.

## Not verified

Nothing has been run on a simulator or compared against the kit PNGs by a person (no goldens exist). Check especially: tab bar, preview card, sheets, long-press menu blur, date pickers, keyboard behaviour over sheets, camera hand-off, PDF/photo viewers.

## New shared widgets awaiting approval (kit rule: new core widgets need OK)

Dashed-outline painter (three private copies), back link (two copies), section header (several), stepper bar, radio choice card, bordered row group with hairlines, grid backdrop (two copies), password field with Show/Hide + autofill, segmented control, scrolling page frame with width cap (two copies), `AuroraPressable` export from the barrel.
