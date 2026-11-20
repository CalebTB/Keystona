# Sprint 7 (Settings & Premium) pre-flight

Read-only research, 2026-11-18. Sources: BUILD_ORDER Sprint 7 (lines 337-364), the 9 PNGs in `design/screens/s07-settings-premium/` (all viewed) plus `s00-foundation/04-TierLimit.png` (the UpgradeSheet the 7.2b gates open), the 9 `design/source/Settings*.dc.html` + `TierLimit.dc.html` (read, stripped to copy/links/logic), Implementation_Notes, `docs/product/requirements.md` §6.2-6.4 + App. A, `docs/history/sprint-plan.md` §6.1-6.2, `docs/engineering/api-contract.md` §4.4-4.6, §11, §13, §14, `docs/engineering/security-guide.md` §2.5, §4.3, §5, §7.2-7.3, `docs/engineering/error-handling.md` §10, `docs/engineering/database-schema.md` Migration 008, `docs/product/empty-states-catalog.md` §2.5, legacy `lib/features/{settings,subscription}`, every premium call site, `main.dart`, `config.dart`, `pubspec.yaml`, `supabase/functions/`, and the LIVE schema (`hmvsiiicjwygayekwaor`: information_schema, pg_policies, pg_proc, pg_constraint, storage.buckets, enum_range; SELECT only; nothing applied).

Kit-wide facts
- 9 static mocks, 390 pt wide, "today" Oct 5 (trial charge "Nov 4", deletion "Nov 4"). Settings tab active (coral) on Hub, Help, Plan, Household, Export. Premium is a full-screen modal (close ✕, no tab bar). Invite is a sheet over Household; Delete is an alert dialog over the Hub (not a screen).
- Pushed screens share a header: back link "‹ Settings", mono eyebrow (`SETTINGS`, `SETTINGS · DATA`, or the address), H1. Rows are bordered row groups with hairlines, a 44 pt outlined icon tile, title, grey value, chevron.
- Kit numbers to reuse in fixtures: 12 of 50 docs / 340 MB, 2 of 2 projects, 8 of 10 contacts, 5 reminders off, 3 of 5 household, 9 systems, 34 tasks done, 5 projects $27K, $79.99 yearly / $9.99 monthly, trial day 27 reminder, day 30 charge.
- **6.3 is `SettingsNotifications`**: BUILD_ORDER Sprint 8, commit 8.1a (FCM + push tokens + preferences). Not in this sprint. The Hub's Notifications row links to the existing `settings_notifications_screen.dart` (legacy, kept) until then. `SettingsReminders` (6.11) was built in Sprint 2 (2.5d) and is kept.

---

## 1. Per screen

### 6.1 SettingsHub (7.1a)
- Mono `KEYSTONA`, H1 "Settings".
- Ink account card -> SettingsProfile: cobalt initial avatar, name, email, mono `OWNER · 1428 ELM HOLLOW LN`, chevron.
- Coral-outline Premium card -> SettingsPremium (free users only; see D9): mono coral `FREE PLAN` + coral pill `30 DAYS FREE`; "Keep the whole record with Premium"; "Unlimited documents, Smart scan, and the Home History Report you can hand to a buyer."; `DOCUMENTS` / `12 OF 50` + cobalt bar; coral button "See Premium".
- `HOME`: "1428 Elm Hollow Ln" · "Built 1998" (`href=#`; route to Home profile) · "Household" · "2 people" -> SettingsHousehold · "Turned-off reminders" · "5 off" -> SettingsReminders (built).
- `APP`: "Notifications" · "4 on · quiet at night" -> SettingsNotifications (Sprint 8) · "Appearance" · "Light" (`#`) · "Lock with Face ID" + mono `EMERGENCY STAYS OPEN WITHOUT IT` + cobalt switch (default on).
- `SUBSCRIPTION`: "Plan" · "Free" -> SettingsPlan · "Restore purchases" (action).
- `DATA`: "Export your record" + coral outline pill `PREMIUM` (lock icon) -> SettingsExport · "Storage" · "12 docs · 340 MB" (`#`, no screen).
- `SUPPORT`: "Help & FAQ" -> SettingsHelp · "Contact support" · "Replies in a day" (`#`) · "Terms & privacy" (`#`).
- Outline full-width "Log out" (icon) -> AuthWelcome; coral text "Delete account" -> SettingsDelete dialog; mono `KEYSTONA 1.0 (42) · MADE FOR HOMEOWNERS`.

### 6.2 SettingsProfile (7.1a)
- Back "‹ Settings" + "Save" pill (grey disabled until dirty; enabled when name changed or a valid password change is filled). Eyebrow `SETTINGS`, H1 "Profile".
- 72 pt cobalt initial avatar + cobalt outline button "Change photo" + mono `SHOWS TO YOUR HOUSEHOLD`.
- `NAME *` text field. `EMAIL` dashed, locked (lock icon) + mono `TIED TO YOUR SIGN-IN · CONTACT SUPPORT TO CHANGE IT`.
- `• PASSWORD` + "Change" link (toggles "Cancel"); closed: "Last changed in June. Signed in on this iPhone."; open (HTML only): `CURRENT PASSWORD`, `NEW PASSWORD`, help `8+ CHARACTERS · MIX IN A NUMBER OR SYMBOL` -> `TOO SHORT/WEAK/OKAY/GOOD/STRONG`, 4-segment strength bar (coral/amber/cobalt/olive).
- `SIGNED IN ON`: "This iPhone" `ACTIVE NOW · HOME WIFI` + olive outline pill `THIS DEVICE`; "iPad" `LAST SEEN SEP 28` + coral "Sign out". No tab bar drawn.

### 6.10 SettingsHelp (7.1a)
- Back, `SETTINGS`, H1 "Help". Search field "Search help" (filters question + answer).
- 2x2 topic tiles (tap toggles a filter; selected = 2 pt ink ring): Getting started `2 ARTICLES` · Documents `2 ARTICLES` · Emergency `1 ARTICLE` · Plans & billing `1 ARTICLE`.
- Section title `COMMON QUESTIONS` (topic name upper case when filtered, `RESULTS` when searching). 6 accordions, first open; full Q/A text is in the HTML script (copy exactly). No match: "Nothing matches — ask us below."
- Cobalt-outline card: cobalt circle mail icon, "Still stuck? Email us", mono `A REAL PERSON REPLIES WITHIN A DAY`. Links "Terms" · "Privacy" · "What's new".

### 6.4 SettingsPlan (7.2a)
- Back, `SETTINGS`, H1 "Your plan". The dashed Free/Premium toggle and `STORYBOARD ONLY · FLIP TO SEE BOTH STATES` are prototype devices: do not ship.
- Free: card with `FREE` pill + `SINCE JUN 2026`; "What you're using": Documents `12 OF 50` (cobalt), Projects `2 OF 2 · AT LIMIT` (coral text + full coral bar), Contacts `8 OF 10` (amber), Smart scans `PREMIUM ONLY` (empty bar). Coral CTA "Try Premium free for 30 days" -> SettingsPremium; line "You're at the project limit — Premium lifts every cap."
- Premium (HTML only, not drawn): `PREMIUM` + `FREE TRIAL · 26 DAYS LEFT`, "$79.99 a year", rows `FIRST CHARGE` Nov 4, 2026 / `THEN RENEWS` Every Nov 4 / `PAID WITH` Apple · App Store / `REMINDER` Nov 1, before you're charged; button "Manage in the App Store"; links "Switch to monthly" · "Cancel trial"; mono `CANCEL BEFORE NOV 4 AND YOU WON'T BE CHARGED · YOUR RECORDS STAY EITHER WAY`.

### 6.5 SettingsPremium (paywall, 7.2a)
- Full-screen, coral grid backdrop behind the header; ✕ (left) -> back, "Restore" (right).
- Logo + "Keystona" + coral pill `★ PREMIUM`; H1 "Keep the whole record."; "Everything you've added stays free. Premium removes the limits and does the busywork for you."
- 5 features (coral outline icon tiles): Unlimited everything / Smart scan / Home History Report / Recall watch / Weather heads-ups (copy exact in HTML).
- Plan radios: Yearly + lime `SAVE 33%` + `$6.67 A MONTH · BILLED ONCE` + $79.99 (default); Monthly `CANCEL ANY TIME` $9.99.
- Trial timeline: `TODAY` Everything unlocks · `DAY 27` We remind you · `DAY 30` "$79.99 for the year" / "$9.99, then monthly".
- Coral CTA "Start my free month" (both plans). Fine print: "Free for 30 days, then $79.99 a year. Cancel in the App Store any time before Nov 4 and you won't be charged." + Terms · Privacy links.

### 6.6 SettingsHousehold (7.3a)
- Back + cobalt outline "+ Invite" (top right). Eyebrow `1428 ELM HOLLOW LN`, H1 "Household", mono `3 OF 5 · EVERYONE SEES THE SAME HOME`.
- Rows: owner (filled cobalt avatar, "Caleb · you", mono email, ink pill `OWNER`); member (outline avatar, "Alex", `JOINED AUG 2 · ADDED 9 NOTES`, role pill-select `EDITOR`/`VIEWER`); pending (dashed avatar + envelope, email, amber mono `INVITED 2 DAYS AGO · VIEWER · NOT ACCEPTED`, cobalt "Resend" -> olive "Sent ✓" + `INVITE RESENT JUST NOW · VIEWER`).
- `WHO CAN DO WHAT` matrix (lime dots): See everything O/E/V; Mark tasks done O/E; Add docs & photos O/E; Edit budgets O/E; Invite people O.
- Footer: "Only the owner can see billing or delete the home. Anyone can open Emergency — even without the app's lock." No remove-member UI drawn.

### 6.7 SettingsInvite (sheet, 7.3a)
- "Cancel" / "Invite someone." header. `THEIR EMAIL *` "name@email.com", help `THEY'LL GET A LINK TO JOIN YOUR HOME` (invalid: `THAT DOESN'T LOOK LIKE AN EMAIL YET`, coral border).
- `WHAT THEY CAN DO`: radio cards Editor "Can add docs, photos and notes, and mark tasks done." (default) / Viewer "Can see everything, change nothing. Good for a parent or a house-sitter."
- "Send invite" (grey until valid email); status "Invite sent to {email}"; mono `THE LINK WORKS FOR 7 DAYS · 2 SPOTS LEFT`.

### 6.8 SettingsExport (7.4a)
- Back, `SETTINGS · DATA`, H1 "Export your home's record".
- Coral-outline Home History Report card: mini report preview, "The CarFax for your house. Hand it to a buyer, an insurer or an appraiser.", `PREMIUM` pill; 2x2 stat tiles `9 SYSTEMS + AGES`, `34 MAINTENANCE DONE`, `5 PROJECTS · $27K`, `12 DOCS · WARRANTIES`; coral "🔒 Unlock with Premium" -> SettingsPremium.
- `MORE EXPORTS`: "All documents" `ZIP · 12 FILES · 340 MB` `PREMIUM`; "Tasks you've done" `SPREADSHEET (CSV) · 34 ROWS` `PREMIUM`.
- Card (olive shield) "Your data is always yours" / "On any plan, you can ask for a full copy of everything you've added. We email it within 2 days." / outline "Request a copy" -> "Requested ✓ · check your email Wednesday".
- Premium (unlocked) state is not drawn.

### 6.9 SettingsDelete (dialog over the Hub, 7.4a)
- Coral ring warning icon; "Delete your account?"; "This removes your home's whole record — **12 documents, 34 completed tasks, 5 projects** and every photo. Your household loses access too."
- Outline box: "**30 days to change your mind.** Log back in before Nov 4 and everything comes back. After that it's gone for good."
- Cobalt link "Save a copy of your record first →" -> SettingsExport. `TYPE DELETE TO CONFIRM` field (case-insensitive, trimmed). "Delete my account" (grey until DELETE; coral when enabled), outline "Keep my account".

---

## 2. Conflicts and ambiguities (PNG wins)

| # | Conflict | Decision |
|---|---|---|
| C1 | Free document limit: code + SRS + Error Handling = 25 (`kFreeDocumentLimit`, FOLLOW_UPS L78 "code wins for now"); kit Hub, Plan and Help FAQ = 50. | PNG wins: 50. One constant + the copy that prints it. D3. |
| C2 | Price/trial: SRS $7.99/mo, $59.99/yr, 7-day trial, Family $14.99; Error Handling 30 days card-upfront at $7.99; kit $9.99/mo, $79.99/yr, 30-day trial on both plans, no Family tier. | Kit. Prices on screen come from RevenueCat `StoreProduct.priceString` (store-localised), not literals. Family dropped for launch (enum value stays). D2. |
| C3 | Trial end: Error Handling §10 = 14-day grace then archive docs beyond the limit (day 44); `PremiumAccess.resolve` grants 14 days of grace. Kit: "Everything you've added stays free", "If you cancel, everything you added stays", FAQ "Nothing gets deleted if you go over — you just can't add more". | Kit: no grace, no archive. Over-limit = read-only, no adds. Remove the grace branch. D4. |
| C4 | Household limits: SRS free 1 / premium 2 / family 5 + "full access"; kit: FREE PLAN user with `3 OF 5` and Owner/Editor/Viewer roles. | Kit: 5 per home (owner + 4), roles. Whether household is Premium is not drawn (Hub has no PREMIUM pill on Household). D7. |
| C5 | TierLimit (s00) says "Free covers two at a time. Finished projects don't count ... archive it to free a spot"; Sprint 5 decided "2 projects TOTAL whatever their status"; Plan says `2 OF 2 · AT LIMIT`. | Needs a call; the kit wins => active (not completed/cancelled) projects count. D5. |
| C6 | Smart scan: kit paywall "Point at a label or receipt" + Plan "Smart scans PREMIUM ONLY"; today only document smart scan is gated, label Scan (ScanFlow / `scan-label`) is free and the FAQ files it under Getting started. | Recommend: gate document/receipt/insurance smart scan only; label Scan for systems stays free (onboarding depends on it). D6. |
| C7 | Account deletion: SRS DEL-003/Security §7.3 "user can log in and cancel" + banner; kit "Log back in before Nov 4 and everything comes back". | Kit: signing in during the window restores the account (RPC on sign-in) and shows one snackbar. D11. |
| C8 | Export: Security §7.2 = async ZIP + push + 24 h link; SRS PRIV-005 PDF/ZIP; kit = free "Request a copy", emailed within 2 days; Premium ZIP of documents + tasks CSV + Home History Report (Sprint 9). | Kit. D12/D13. |
| C9 | Security §5 webhook snippet verifies an HMAC `X-RevenueCat-Signature`; RevenueCat actually sends a dashboard-configured `Authorization` header value. | Verify the Authorization header (constant-time compare). |
| C10 | Hub row values need data that does not exist yet: Notifications "4 on · quiet at night" (Sprint 8), Appearance "Light" (no dark theme exists), Face ID (no `local_auth`), version `1.0 (42)` (no `package_info_plus`). | D15. |
| C11 | Profile "Signed in on" names devices ("iPad") and network ("HOME WIFI"); Supabase sessions carry only user agent/IP, Wi-Fi name needs location permission. | D10. |
| C12 | "One coral surface per screen": Hub has the coral Premium card + coral "Delete account" text; Premium has coral grid + 5 coral icon tiles + coral CTA; Export coral card + coral CTA. | Follow the PNGs. |
| C13 | Delete dialog says nothing about an active App Store subscription; Apple requires telling subscribers that billing continues until they cancel. | Add one line + "Manage subscription" link for Premium users only (invented copy, flagged). D11. |
| C14 | Plan premium state, Android ("Google Play"), non-trial premium, monthly, trial-ineligible ("Start my free month" when the Apple ID already used the intro offer), Export unlocked state: none drawn. | Derive from the drawn variants; list the invented copy in FOLLOW_UPS. |
| C15 | Apple's intro offer is "1 month", not 30 days (Oct 5 -> Nov 5, kit says Nov 4); Google allows 30 days. | Show dates from RevenueCat (`expirationDate`, `periodType`), never local arithmetic. Copy says "30 days" per kit. |

---

## 3. Legacy and reusable code

### 3.1 Replaced
| File | Lines | Does | Fate |
|---|---|---|---|
| `features/settings/screens/settings_screen.dart` | 682 | Old Cupertino hub: `_AccountCard`, `_ProUpgradeCard`, groups, `_ToggleRow`, `_SignOutButton`; reads `trialStatusProvider` | Replace (Track A) |
| `features/settings/screens/settings_profile_screen.dart` | 238 | "Profile & Home" info rows, link to `homeEdit` | Replace (Track A) |
| `features/settings/screens/settings_household_screen.dart` | 124 | Static placeholder | Replace (Track D, or a minimal owner-only screen; D7) |
| `features/settings/screens/settings_export_screen.dart` | 214 | Static list, no backend | Replace (Track C) |
| `features/settings/screens/settings_delete_account_screen.dart` | 251 | **Fake delete: waits 1 s and signs out; nothing is deleted** (App Store 5.1.1(v) failure today) | Replace with a dialog; delete the route (Track C) |
| `features/subscription/screens/paywall_screen.dart` | 713 | Custom paywall: `Purchases.getOfferings/purchase/restorePurchases` | Replace with SettingsPremium (Track B); keep its purchase/error handling logic in a repository |
| `features/subscription/screens/subscription_screen.dart` | 257 | Tier card, restore, `RevenueCatUI.presentCustomerCenter()` | Replace with SettingsPlan (Track B); `purchases_ui_flutter` then unused (pubspec change needs OK) |
| `core/widgets/trial_banner.dart` | 218 | Trial/grace banners; no callers since Sprint 6 | Delete (Track B) |
| `core/widgets/upgrade_sheet.dart` | 273 | Old coral-hero sheet with bullet list; dismissal throttle (threshold set to 99 for dev, per memory) | Rebuild to the TierLimit PNG (core change: needs OK; Track B) |
Total hand-written replaced/deleted: ~2,970 lines.

### 3.2 Keep
- `settings_notifications_screen.dart` (170): Sprint 8 replaces it. `settings_reminders_screen.dart` (169): Sprint 2, kit-built.
- `subscription/providers/subscription_provider.dart` (160 + `.g` 174): keep `customerInfoStream`; move limits/exceptions to `subscription/models/free_limits.dart`; replace `trialStatus` (reads `profiles` directly) with a repository-backed provider.
- `subscription/models/premium_access.dart` (112) + `test/features/premium_access_test.dart` (236): keep; drop the grace branch (D4), keep entitlement > server tier > trial order.
- `services/providers/service_providers.dart` `isPremiumProvider`: keep name and signature (30+ call sites).
- `onboarding/screens/trial_screen.dart` (297) + `onboarding_services.dart` `TrialStarter`/`MockTrialStarter`: keep the screen; swap the provider to a RevenueCat `TrialStarter` (one line in `onboarding_provider.dart`). `OnbPlans` literals must read offerings.
- `core/config.dart`: `revenuecatAppleKey` default is a `test_` key; `revenuecatGoogleKey` empty.
- Sprint 0 widgets: `aurora_sheet`, `aurora_button`, `aurora_text_field`, `aurora_toggle_row`, `aurora_card`, `aurora_pressable`, `snackbar_service`, `error_view`.

### 3.3 Premium gates today (7.2b inventory)
All read `isPremiumProvider`; none is enforced in the database.
- Documents limit (25 -> 50): `documents_provider.dart:91-99`, `document_upload_repository.dart:97` (count + `DocumentLimitException`), `document_upload_provider.dart:282`, `documents_screen.dart:57,80` (`DocsCopy.limitSheet` `docs_copy.dart:166`, usage line `docs_copy.dart:21`), `document_upload_screen.dart:45,201`, `add_from_sheet_body.dart:75-81`, `upload_form_body.dart:102,207`, `document_file_section.dart:26,32`, `models/document_quota.dart:8`. Receipts count too: `projects/providers/budget_receipt_uploader.dart:72`.
- Smart scan (documents): `document_camera_screen.dart:40,57`, `upload_source_sheet.dart:18,42,77`. Insurance scan: `emergency/screens/insurance_form_screen.dart:136`.
- Full-text search: `document_search_provider.dart:19`, `document_search_screen.dart:118,199`, `widgets/search/search_premium_gate.dart`.
- Custom categories: `document_categories_screen.dart:82,191` (`CategoriesCopy.premiumSheet`), `category_picker_sheet.dart:71`, `widgets/categories/premium_badge.dart`.
- Projects (2): `projects_repository_provider.dart:22` (repo throws `ProjectLimitException`), `services/project_limit.dart`, `projects_screen.dart:84,101`, `project_form_body.dart:151`, `ProjectsCopy.limitSheet` (`projects_copy.dart:90`).
- Contacts (10) and pins (3): `emergency/presenters/contact_limits.dart`, `contact_actions.dart:49,53`, `contacts_list_screen.dart:75,161`, `contact_form_sheet.dart:138,174,203`, `contact_detail_screen.dart:179`.
- Item photos (4): `appliance_form_screen.dart:301-312,469`, `system_form_screen.dart:128-132,285`, `item_photos_screen.dart:78,142,263`.
- Sprint 3 set-aside lock: `home_lifespan_screen.dart:50,109` (`set_aside_locked_card.dart`, `lifespan_set_aside.dart`), monthly sentence `home_profile_screen.dart:149`.
- New this sprint: Export rows, Household invite (if gated), Plan usage meters, Hub Premium card.
7.2b work: one `FreeLimits` source (50/2/10/3/4), every `UpgradeSheetConfig` rewritten to the TierLimit shape (eyebrow `FREE PLAN · N OF M ...`, headline, body, optional item list, coral CTA, mono fine print from offerings, "Not now"), throttle back to 3 dismissals / 7 days (Error Handling §10.4), Upgrade CTA -> SettingsPremium. Also FOLLOW_UPS L134 (usage meter during trial).

### 3.4 Missing in code
- **RevenueCat identity**: `Purchases.configure(PurchasesConfiguration(AppConfig.revenuecatAppleKey))` with no `appUserID`, no `Purchases.logIn(uid)` / `logOut()` anywhere: purchases sit on anonymous RC IDs (a webhook cannot map them to a profile; the next account on the device inherits the entitlement). The Apple key is also used on Android. Fix in Foundation (`main.dart` + an auth listener).
- No trial is ever written (`handle_new_user` inserts only id/email; 0 profiles have `trial_ends_at`; onboarding trial is mocked), so `isPremium` is true only through a live RC entitlement.
- No sign-out cleanup of RC/user-scoped providers (`auth_service.signOut` only calls Supabase).
- No `local_auth`, `package_info_plus`, `device_info_plus`; no dark theme (`AppTheme.light` only).

---

## 4. Live schema check (read-only, 2026-11-18)

- `profiles`: id, display_name, email, avatar_url, subscription_tier (enum, default free), subscription_id, trial_started_at, trial_ends_at, account_status (enum, default active), deletion_requested_at, deletion_scheduled_at, onboarding_completed, onboarding_step, timezone, climate_zone, created_at, updated_at, last_app_open, setup_guide_hidden_at, reminders_reviewed_at. `authenticated` may UPDATE only: avatar_url, climate_zone, display_name, email, last_app_open, onboarding_*, reminders_reviewed_at, setup_guide_hidden_at, timezone (migration 20261029130000). All live rows are `free`.
- Enums: `subscription_tier` = free, premium, family; `account_status` = active, deactivated, pending_deletion.
- Tables (32): no household/member/invite, export, subscription-event, device or notification-preference table.
- Buckets: documents (private, 100 MB, pdf/images), emergency-photos, property-photos (PUBLIC), system-photos, project-photos, item-photos. No `avatars`, no `exports`. Storage RLS: 19 policies keyed on `(storage.foldername(name))[1] = auth.uid()`.
- RLS: 74 policies, 70 use `auth.uid()`, 67 match `user_id = auth.uid()`, 23 also check `properties.user_id = auth.uid()`. 27 tables carry `user_id`, 12 carry `property_id` (project children reach the property through `projects`).
- SECURITY DEFINER functions that check ownership with `properties.user_id = auth.uid()`: `get_home_health_score`, `get_home_score_breakdown`, `get_project_budget_summary`, `soft_delete_{task,document,system,appliance}`, `restore_{task,document,system,appliance}`. No deletion/export/household RPC.
- FKs: profiles -> auth.users CASCADE; properties -> profiles CASCADE; feature tables -> properties CASCADE; **11 project child tables -> auth.users NO ACTION** (project_photos, project_journal_notes, project_documents, project_budget_categories/items, project_trips, project_contractor_payments, project_contractors, project_photo_pairs, project_steps; project_phases CASCADE).
- `documents.file_size_bytes` exists (Storage "340 MB" derivable).
- Extensions: no `pg_cron`, no `pg_net` (needed for a scheduled purge).
- Edge Functions deployed: generate-maintenance-tasks, scan-label, document-ocr, emergency-hub-sync, generate-item-tasks, schedule-next-task. No `revenuecat-webhook`.

Gaps (no migration applied)

| # | Need | Live state | Suggestion |
|---|---|---|---|
| G1 | Server knows the tier/trial | Nothing writes `subscription_tier`/`trial_*` | `revenuecat-webhook` + `sync-subscription` Edge Functions (§5). |
| G2 | Plan premium details (first charge, renews, store, reminder) | Not in DB | Read from RC `CustomerInfo` on the client (`expirationDate`, `periodType`, `willRenew`, `store`, `productIdentifier`). Server columns only for enforcement: add `subscription_expires_at timestamptz`, `subscription_period text` (trial/normal), `subscription_product_id text`, `subscription_store text` (service_role-only like the rest). |
| G3 | Webhook idempotency/audit | none | `subscription_events (event_id text pk, user_id uuid, type text, received_at, payload jsonb)`, RLS on, no client policies. |
| G4 | Avatar ("Change photo") | `avatar_url` exists, no bucket | Private `avatars` bucket `{uid}/avatar.jpg` + signed URL (household needs read: policy via membership later). Or ship initials only. D10. |
| G5 | "Last changed in June" | No password-change timestamp | Store `profiles.password_changed_at` (client-writable) on success, or drop the date. Password section only for email-provider users. |
| G6 | "Signed in on" device list + per-device sign out | `auth.sessions` (user_agent, ip, refreshed_at) not client-readable; no device names | SECURITY DEFINER `list_my_sessions()` / `revoke_my_session(id)` + a `user_devices` table (device name, platform, session_id, last_seen; Sprint 8 push tokens can share it). D10. |
| G7 | Household, invites | none | §6. |
| G8 | Deletion request / cancel / purge | Columns exist, client cannot write them, no RPC, no cron | §7. |
| G9 | Export request + email | none | §7. |
| G10 | Notifications row value | No preferences table (Sprint 8, Schema Migration 009) | Row shows no value until Sprint 8. |
| G11 | Hub/Plan/Export/Delete counts | Derivable: documents (count, sum `file_size_bytes`), projects, emergency_contacts, `maintenance_tasks.notifications_enabled = false`, task_completions, systems + appliances, `projects.actual_spent`, `properties.year_built` | One `get_account_summary()` RPC (SECURITY INVOKER, own rows) returning all counts in one round trip; or reuse feature providers (more queries). Recommend the RPC. |
| G12 | Server-side free limits | Client/repository only (FOLLOW_UPS L152) | Once the tier is trustworthy: `is_premium(uid)` + BEFORE INSERT triggers on documents/projects/emergency_contacts. D8. |
| G13 | Purge can delete the auth user | 11 NO ACTION FKs to auth.users | Delete the user's properties first (cascade), then `auth.admin.deleteUser`; with household, member-authored rows on another home block it: change those FKs to SET NULL/CASCADE in the household migration. |

---

## 5. RevenueCat design (7.2a)

1. **Identity**: configure with the platform key (`Platform.isIOS ? apple : google`), `Purchases.logIn(supabaseUid)` on every sign-in/restored session, `Purchases.logOut()` on sign-out (and invalidate `customerInfoStream`). The webhook then receives `app_user_id = profiles.id`; ignore `$RCAnonymousID:*` events (use `original_app_user_id`/`aliases` only to match a known uid).
2. **Client source of truth for access**: RC entitlement (instant, offline-cached), as `PremiumAccess.resolve` does now; the server tier is the fallback and the source for server-side checks (limits, household, export).
3. **`revenuecat-webhook`** Edge Function (`verify_jwt = false`): constant-time compare of the `Authorization` header with secret `REVENUECAT_WEBHOOK_AUTH`; insert `event.id` into `subscription_events` (conflict = already processed, return 200); then **re-fetch** `GET /v1/subscribers/{app_user_id}` with `REVENUECAT_SECRET_KEY` and write the derived state with the service role: `subscription_tier` (premium if the entitlement is active, else free), `subscription_period`, `subscription_expires_at`, `subscription_product_id`, `subscription_store`, `subscription_id`, `trial_started_at`/`trial_ends_at` when `period_type = TRIAL`. Re-fetching makes event order irrelevant (INITIAL_PURCHASE, RENEWAL, PRODUCT_CHANGE, CANCELLATION, UNCANCELLATION, EXPIRATION, BILLING_ISSUE, TRANSFER all handled the same way; TRANSFER also re-syncs the previous user). Always 200 after logging, so RC does not retry forever; Sentry on failures; never log emails.
4. **`sync-subscription`** Edge Function (JWT, `auth.getUser` first): same re-fetch for `auth.uid()`; the client calls it after purchase and restore, so the server is right even if the webhook lags or is misconfigured.
5. **Products** (one subscription group "Keystona Premium"): `keystona_premium_annual` $79.99 and `keystona_premium_monthly` $9.99, both with a free-trial intro offer (Apple: 1 month; Google: 30 days). RC offering `default` with `$rc_annual` + `$rc_monthly`. Entitlement: keep `Keystona Pro` (code constant + tests) unless renamed in the dashboard. "SAVE 33%" and "$6.67 a month" computed from the two prices.
6. **Trial eligibility**: `checkTrialOrIntroductoryPriceEligibility` (iOS); when ineligible, CTA/fine print drop the trial (invented copy). Hub pill `30 DAYS FREE` only when eligible.
7. **Manage / switch / cancel**: "Manage in the App Store", "Cancel trial" -> `Purchases.showManageSubscriptions()` (falls back to `managementURL`); "Switch to monthly" purchases the monthly package (crossgrade in the same group) with a confirmation. "Restore" (paywall + Hub row) -> `restorePurchases()` then `sync-subscription`, snackbar result.
8. **Day 27 reminder**: the kit promises it; schedule a local notification at trial start (`flutter_local_notifications` is present) or leave to Sprint 8. D14.

---

## 6. Household (7.3a): blast radius

Kit wants: shared access to one home for up to 5 people, roles Owner / Editor / Viewer with the matrix above, invite by email with a 7-day link, resend, role change, pending state, "ADDED 9 NOTES" attribution, "Your household loses access" on owner deletion. SRS adds remove member (HM-004), not drawn.

What full sharing touches (honest count):
- **Database**: new `household_members` (property_id, owner_user_id, member_user_id null until accepted, invited_email, role enum owner/editor/viewer, status pending/accepted/removed/expired, token_hash, expires_at, invited_at, accepted_at, last_sent_at); a STABLE SECURITY DEFINER `property_role(p_property_id)` helper; **rewrite ~74 RLS policies on 27 tables** from `user_id = auth.uid()` to role checks (read = any member, write = owner/editor, budgets editor+, delete property / billing = owner); project child tables have no `property_id`, so every one needs a join through `projects`; **19 storage policies** keyed on the uploader's uid folder (files are `{uid}/{propertyId}/...` for documents; every bucket's path scheme must be checked and switched to property-based reads); **11 SECURITY DEFINER RPCs** with owner checks; 11 NO ACTION FKs (G13).
- **Edge Functions**: generate-*-tasks, scan-label, emergency-hub-sync check ownership; new `invite-household-member` (limit + email), `accept-household-invite`, resend.
- **Client**: 24 `.eq('user_id', ...)` filters in 18 files, 24 `from('properties')` lookups that find "my home" by owner (a member would land in onboarding), 67 inserts writing `user_id` (becomes "created by", fine), free limits counted per home not per user, per-user offline caches (emergency), role-aware UI (viewer: hide every add/edit/complete; editor: no invite), accept-invite deep link + public route, "Who did it" on Log (FOLLOW_UPS L38).
- **Risk**: one wrong policy leaks a home's documents to another user; every feature's test suite needs a second-user/role pass. Realistically a sprint of its own (backend first, then a regression pass on all 6 feature areas).

Options
- **H1 (recommended)**: move 7.3a to its own sprint ("Sprint 7H") after 7.1/7.2/7.4, with its own pre-flight of every policy, bucket and RPC. In Sprint 7 hide the Hub's Household row (and "SHOWS TO YOUR HOUSEHOLD", "Your household loses access too" stay as kit copy, harmless).
- H2: build the screens, `household_members`, invite/accept now, but members get no data access until H1 lands. Misleading (an accepted member sees an empty app); not recommended.
- H3: full sharing in this sprint as Track D. Largest blast radius; would delay 7.2 (revenue) and 7.4 (App Store blocker).

---

## 7. Export and Delete (7.4a)

**Export**
- Free "Request a copy" (all plans): insert `data_export_requests (id, user_id, status requested/processing/sent/failed, requested_at, completed_at, file_path)` through an RPC (one open request at a time; rate limit 1/day). An `export-user-data` Edge Function (service role) builds `export.json` (profile, property, systems, appliances, tasks + completions + skips, emergency incl. contacts/insurance, projects + phases + budget + notes, document metadata incl. OCR text per Security §7.2) + CSVs, writes them to a private `exports` bucket, and emails a link page with signed URLs to every original file (7-day expiry). ZIP-ing hundreds of MB inside one Edge Function invocation risks the memory and wall-clock limits, so files are linked, not zipped. "Within 2 days" leaves room for a retry or a manual run. Button turns to "Requested ✓ · check your email {weekday}". Needs an email provider (none exists).
- Premium "Tasks you've done" CSV: build on the device from `task_completions` + task names and hand to `share_plus` (no backend).
- Premium "All documents" ZIP: either the same job with `kind = documents` (link page, not a ZIP) or an on-device download + zip with progress (340 MB on a phone is slow). D13.
- Home History Report card: free -> SettingsPremium; Premium -> Sprint 9 ReportBuilder (stub until then; open launch-or-v2 decision in BUILD_ORDER).

**Delete**
- `request_account_deletion()` RPC (SECURITY DEFINER, `auth.uid()` only, REVOKE PUBLIC/anon): sets `account_status = pending_deletion`, `deletion_requested_at = now()`, `deletion_scheduled_at = now() + 30 days`, returns the date. Client then `signOut(scope: global)` (all sessions), `Purchases.logOut()`, clears user-scoped state (Security §2.5), and lands on AuthWelcome.
- `cancel_account_deletion()` RPC, called right after any sign-in when the profile is `pending_deletion` (kit: logging back in restores), plus a snackbar with the restored state.
- While pending: the owner is signed out; household members (once H1 exists) lose access via the role helper checking the owner's `account_status = active`.
- `purge-deleted-accounts` Edge Function, daily via `pg_cron` + `pg_net` (extensions to enable) or an external scheduler: for each profile past `deletion_scheduled_at`, delete storage objects in all 6 buckets (+ avatars/exports), delete properties (cascades), revoke the Sign in with Apple token (Apple REST `/auth/revoke`, required for SIWA apps), `DELETE /v1/subscribers/{uid}` on RevenueCat, PostHog/Sentry deletion requests (optional), then `auth.admin.deleteUser(uid)` (cascades profile). Idempotent, logs counts only.
- App Store 5.1.1(v): in-app initiation is met by the dialog; a 30-day window is allowed if the app says so (it does). Tell subscribers to cancel billing (C13). DEL-007 confirmation email needs the email provider.

---

## 8. Proposed tracks (disjoint file sets) and Foundation

New code under `lib/features/settings/` and `lib/features/subscription/`.

### Foundation (one agent, before tracks; needs Caleb's OK on migrations, Edge Functions, router, core, pubspec)
1. Migrations (additive, rollback block, SQL test): subscription columns + `subscription_events` (G2-G3); `get_account_summary()` (G11); `request_account_deletion()`, `cancel_account_deletion()`; `data_export_requests` + `request_data_export()`; `exports` (+ `avatars` if D10) buckets with policies; optional `password_changed_at`; limit triggers if D8. Every function `REVOKE ... FROM PUBLIC, anon`. Advisors after.
2. Edge Functions: `revenuecat-webhook`, `sync-subscription`, `export-user-data`, `purge-deleted-accounts` (deploy with secrets; the purge schedule waits for D12).
3. RevenueCat wiring: `main.dart` platform key; `subscription/services/revenuecat_identity.dart` (logIn/logOut on auth changes); `AuthService.signOut` cleanup hook.
4. Contracts fixed by path and signature:
   - `subscription/models/free_limits.dart` (`FreeLimits.documents = 50`, projects 2, contacts 10, pins 3, itemPhotos 4; exceptions moved here; `subscription_provider.dart` re-exports for one sprint).
   - `subscription/repositories/subscription_repository.dart` (abstract: `Stream<SubscriptionState> watch()`, `Future<PaywallOffer> offer()`, `purchase(PlanChoice)`, `restore()`, `manage()`, `syncServer()`, `trialEligible()`), `revenuecat_subscription_repository.dart`, `providers/subscription_repository_provider.dart`.
   - `settings/repositories/account_repository.dart` (abstract: `summary()`, `updateName()`, `changePassword()`, `requestDeletion()`, `cancelDeletion()`, `requestExport()`, `signOut()`), Supabase impl + provider.
   - `settings/models/account_summary.dart` (@freezed), `PlanUsage`.
   - `settings/widgets/delete/show_delete_account_dialog.dart` signature `Future<void> showDeleteAccountDialog(BuildContext context)` (Track C fills it; Track A calls it).
   - Tokens: `core/theme/aurora_settings_a.dart` (Foundation), tracks add `aurora_settings_b/c.dart`.
5. Fixtures in `test/support/settings_fixtures.dart` (kit numbers; free, trial day 4, premium yearly, at-limit).

### Track A (7.1a): Hub, Profile, Help
Owns `settings/screens/settings_screen.dart` (rewrite), `settings_profile_screen.dart` (rewrite), new `settings_help_screen.dart`, `settings/widgets/{hub,profile,help}/*`, `settings/settings_copy.dart`, `settings/help_content.dart` (6 FAQs verbatim), providers for the hub. Deletes the legacy private widgets.

### Track B (7.2a + 7.2b): Plan, Premium, gates
Owns `subscription/**` (rewrites `paywall_screen.dart` -> `premium_screen.dart`, `subscription_screen.dart` -> `plan_screen.dart`), `core/widgets/upgrade_sheet.dart` (rebuild, OK needed), deletes `core/widgets/trial_banner.dart`, the one-line `trialStarterProvider` swap in `onboarding_provider.dart`, `onb_plans.dart` price source, and, for this sprint only, every `UpgradeSheetConfig` constant and limit reference in §3.3 (no other edits to those features).

### Track C (7.4a): Export, Delete
Owns `settings/screens/settings_export_screen.dart` (rewrite), `settings/widgets/{export,delete}/*`, `settings/services/tasks_csv.dart`, the sign-in restore hook (`settings/providers/pending_deletion_guard.dart`, started from Foundation's auth listener). Deletes `settings_delete_account_screen.dart`.

### Track D (7.3a): Household
Only if H3; otherwise its own sprint (H1).

### Tests (written by `keystona-qa-specialist`, NOT run until the end)
- Unit: `PremiumAccess` without grace (update the existing test), `FreeLimits` usage colours (cobalt < 80 %, amber >= 80 %, coral at limit, words with colour), paywall price maths (`SAVE 33%`, `$6.67`), trial timeline dates from an injected `expirationDate`, Help search/topic filter, DELETE confirmation matcher, tasks CSV escaping.
- Widget (responsive harness, fakes): each screen at curated viewports; positions (Save top right, "+ Invite" top right, Restore top right / ✕ top left, chevrons at the right edge, value text right-aligned, CTA full-width, Delete button disabled until DELETE), 44 pt targets, Plan free/trial/premium/at-limit states, UpgradeSheet layout per TierLimit, Restore success/failure snackbars, purchase cancelled = no error.
- Provider: RC `logIn`/`logOut` on auth changes (fake), `customerInfoStream` reset on sign-out (state-leak guard), optimistic name save with rollback, `sync-subscription` called after purchase/restore.
- SQL: `supabase/tests/sprint7_account.sql` (BEGIN ... ROLLBACK; `select 'PASS'`): user cannot write tier/trial/deletion columns directly; `request_account_deletion` only affects `auth.uid()` and sets +30 days; `cancel_account_deletion` restores; anon cannot execute; `get_account_summary` returns only own counts; `request_data_export` rate limit.
- Edge: webhook rejects a wrong Authorization header, dedupes `event.id`, ignores anonymous ids (Deno test or a curl script).
- End-of-sprint (CLAUDE.md step 3): analyze, full test, `tool/check_hardcoded.sh lib/features/settings lib/features/subscription lib/core/widgets/upgrade_sheet.dart`, `tool/check_state_leaks.sh`, duplicate router paths, file sizes, advisors; a sandbox purchase on a device (cannot be done by an agent).

---

## 9. Router / shared widgets / approvals / external setup

- Router (needs OK): add `AppRoutes.settingsHelp = '/settings/help'`; keep `/settings/subscription` (Plan) and `/settings/subscription/paywall` (Premium; consider `fullscreenDialog`); remove `settingsDeleteAccount` (dialog); later `/invite/:token` public route (household sprint). Hub "home" row -> existing Home profile route. Grep for duplicate `path:` after the change.
- Core widgets (need OK): UpgradeSheet rebuild (TierLimit). Candidates already listed in FOLLOW_UPS L197 that this sprint needs again: back link, mono section label, bordered row group with hairlines, radio choice card (paywall plans + invite roles), grid backdrop (paywall), segmented usage bar. Recommend promoting row group + radio card + back link now.
- pubspec (needs OK): remove `purchases_ui_flutter` if unused; add `package_info_plus` (version line) and `local_auth` only if D15 says so.
- **External setup by Caleb**
  1. App Store Connect: Paid Apps agreement, tax, banking; subscription group + 2 products with 1-month free-trial intro offers; In-App Purchase key (.p8) and App Store Server Notifications V2 URL pointed at RevenueCat; sandbox testers.
  2. Google Play Console: 2 subscriptions/base plans with a 30-day free-trial offer; service-account JSON linked to RevenueCat; Real-time developer notifications (Pub/Sub); license testers.
  3. RevenueCat: iOS + Android apps, production public keys (`appl_...`, `goog_...`) as `REVENUECAT_APPLE_KEY` / `REVENUECAT_GOOGLE_KEY` dart-defines (current default is a `test_` key); entitlement id; offering `default`; webhook URL `https://hmvsiiicjwygayekwaor.supabase.co/functions/v1/revenuecat-webhook` with an Authorization header value; a secret REST API key.
  4. Supabase secrets: `REVENUECAT_WEBHOOK_AUTH`, `REVENUECAT_SECRET_KEY`, email provider key, Apple SIWA revoke credentials (team id, key id, .p8, client id); enable `pg_cron` + `pg_net` for the purge; production SMTP for Auth emails.
  5. Email: a provider (e.g. Resend/Postmark) with a verified sending domain, a support address, Terms/Privacy/"What's new" URLs. For household later: a universal-link domain (apple-app-site-association / assetlinks.json).

---

## 10. Decisions (D1..D16, each with recommended default)

| # | Decision | Recommended default |
|---|---|---|
| D1 | Source of truth for Premium | RC entitlement on the client (instant, offline); server tier written only by `revenuecat-webhook` + `sync-subscription` (re-fetch subscriber, idempotent); add the 4 service-role subscription columns + `subscription_events`. |
| D2 | Prices, trial, tiers | Kit: $79.99/yr and $9.99/mo, free trial on both, card via the store; prices from offerings; no Family tier at launch. |
| D3 | Free document limit | 50 (kit), one constant. |
| D4 | After a trial lapses | No grace, no archive (kit "stays free"): over-limit items stay readable, adds blocked. Remove the grace branch from `PremiumAccess`. |
| D5 | Project limit rule | Kit TierLimit: 2 active at a time; completed/cancelled don't count. (Reverses the Sprint 5 "2 total" default; confirm.) |
| D6 | What "Smart scan" gates | Document, receipt and insurance auto-fill only; label Scan for systems stays free. |
| D7 | Household | H1: own sprint after this one, with a full RLS/storage pre-flight; hide the Hub row in Sprint 7. When built: 5 per home on every plan (kit shows a free user with 3 of 5), roles per the matrix. |
| D8 | Server-side limits | Add `is_premium()` + insert triggers for documents/projects/contacts in this sprint (tier is now trustworthy); client checks stay for UX. |
| D9 | Hub Premium card for trial/premium users | Hide for Premium; during a trial show nothing in the card slot (Plan shows the trial). |
| D10 | Profile photo and device list | Ship initials only + "Change photo" hidden; "Signed in on" shows "This device" + "Sign out of other devices" (`signOut(scope: others)`) until Sprint 8 adds `user_devices` with push tokens. Password section only for email sign-ins; drop "Last changed" unless `password_changed_at` is added. |
| D11 | Delete flow | RPC request + global sign-out; sign-in during 30 days auto-restores (kit); one invented line for subscribers about cancelling billing. |
| D12 | Purge scheduler | Enable `pg_cron` + `pg_net` and run `purge-deleted-accounts` daily; the first real purge is 30 days after the first request, so the function can ship after the screens. |
| D13 | Exports | Free copy = async JSON/CSV + signed file links emailed (no ZIP); Premium tasks CSV on device; Premium "All documents" = same job with documents only (link page) for launch. |
| D14 | Day-27 trial reminder | Local notification scheduled at trial start, cancelled on purchase change; server push in Sprint 8. |
| D15 | Hub rows with no feature yet | Notifications: row without value until Sprint 8. Appearance: hide (no dark theme). Face ID: hide until a biometric lock is built (`local_auth` + lock screen that keeps Emergency open: its own commit). Storage: show the value, no chevron. Version: `package_info_plus`. |
| D16 | Delete route vs dialog | Dialog (kit); remove `AppRoutes.settingsDeleteAccount`. |

### Caleb's answers (2026-11-18)
All recommended defaults approved, except:
- **D3: free documents stay at 25** (not the kit's 50). `FreeLimits.documents = 25`; kit copy that says 50 uses the constant.
- **D5: 2 projects TOTAL regardless of status** (Sprint 5 rule stands; deleting a project frees the slot). Kit copy saying "active" must not imply finished projects are free.
- D7 = H1: Household is its own sprint; hide the Hub row now.
- External setup (App Store Connect, Google Play Console, RevenueCat dashboard, email provider) is deferred: build everything so it works once keys/secrets exist and degrades cleanly without them. Supabase-side setup (extensions, cron, secrets we can generate) is done now through the MCP.

## 11. Risks

1. The fake delete screen ships today (signs out, deletes nothing): an App Store rejection and a privacy-law problem until 7.4a lands.
2. Without `Purchases.logIn`, existing test purchases are on anonymous RC ids; a second account on the same device inherits Premium. Fix before any sandbox testing.
3. The webhook and the sync function are the only writers of the tier; a wrong RC Authorization header or secret leaves every server-side check (limits, household, export) on "free" while the client shows Premium. Alert in Sentry on non-200 sync.
4. Household sharing touches every RLS policy, storage policy and ownership RPC; a partial rollout leaks data or locks members out. Keep it out of this sprint (D7).
5. Raising the doc limit to 50 and changing the project rule changes Sprint 1/5 copy and tests; the throttle (99 for dev) must return to 3 before release.
6. Store dates differ from "30 days" (Apple 1 month); any locally computed charge/reminder date can be off by a day: always use RC dates.
7. Large exports may exceed Edge Function limits; links instead of a ZIP keeps the job small, but the email provider is a new external dependency.
8. Purge depends on deleting properties before the auth user (NO ACTION FKs) and on Apple token revocation credentials; a failed purge must retry without partial deletes leaving orphaned storage.
9. Nothing in this sprint can be fully verified by agents: purchase, restore, webhook and deletion need a device, sandbox accounts and the external setup above.
