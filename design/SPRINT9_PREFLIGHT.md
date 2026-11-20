# Sprint 9 (Home History Report) pre-flight

**Decision (Caleb, 2026-11-18): the Home History Report SHIPS AT LAUNCH as a Premium feature.** This settles BUILD_ORDER's "launch or v2.0?" (SRS §5.1 had it in v2.0; HR-007 Premium stands). The paywall (SettingsPremium) and the Export card already sell it.

Read-only research, 2026-11-18. Sources: BUILD_ORDER Sprint 9 (lines 382-394), the 5 PNGs in `design/screens/s09-home-history-report/` (all viewed), `design/source/{ReportBuilder,ReportProjects,ReportPreview,ReportShare,ProjectShare}.dc.html` (read, stripped to copy/links/logic), `HomeProfile.dc.html` / `ProjectDone.dc.html` / `SettingsExport.dc.html` / `SettingsPremium.dc.html` (entry points), `Keystona_Implementation_Notes.md` "Home History Report", `docs/product/requirements.md` §5.1-5.3, `docs/engineering/api-contract.md` §13.3, `docs/engineering/error-handling.md` §10.3, `docs/engineering/security-guide.md` §1, §3.6, §4 (storage), §5.1 (PII), `docs/product/homeowner-guide.md` (report sections), FOLLOW_UPS, Sprint 7 Export/Premium code, Sprint 5 ProjectDone/PhotoComparison, `pubspec.yaml`, `supabase/functions/{purge-deleted-accounts,export-user-data}`, Supabase docs (Edge Function limits), and the LIVE schema (`hmvsiiicjwygayekwaor`: information_schema, pg_enum, pg_proc, pg_constraint, storage.buckets, cron.job; SELECT only; nothing applied).

Kit-wide facts
- 5 static mocks, 390 pt wide, "today" Oct 5, 2026, report id `KS-7HX2Q`, link `keystona.app/r/7HX2Q`. Kit numbers for fixtures: 86% record complete, 23 of 47 entries with proof, 41 of 47 tasks on time, $9,070 across 3 improvements since 2024, 2 transferable warranties, 6 systems rows (Furnace Northline 2021, Central AC Ridgeway 2026, Water heater Calder 2014, Roof Shingle 2012, Electrical panel Square D 1998, Appliances 6 avg 4 yrs), projects $6,450 / $2,240 / $380 / $310, 3 pages, 1.2 MB PDF, opened 3 times.
- ReportBuilder has the tab bar with **Settings** active but a back link "‹ Home profile" (C1). ReportProjects and ReportShare are sheets (grabber, Cancel left, title centre). ReportPreview is full screen with no tab bar. ProjectShare is a sheet over ProjectDone.
- Storyboard (Implementation Notes): HomeProfile History Report card -> 6.12 builder -> 6.15 pick projects -> 6.13 preview -> 6.14 share; 5.22 finished project -> 5.24 share one project.

---

## 1. Per screen

### 6.12 ReportBuilder (9.1a)
- Back "‹ Home profile". Eyebrow mono `1428 ELM HOLLOW LN` + coral pill `★ PREMIUM`. H1 "Home History Report". "One clean report of how this house has been cared for. You choose what goes in."
- Record card (outlined): olive ring `86%`, "Record is 86% complete", "23 of 47 entries have a receipt or document behind them.", cobalt link "Add the roof install receipt → 91%" -> DocAddFrom (Sprint 1 add flow, prefilled).
- `WHO IT'S FOR` 2x2 radio cards (selected = ink fill, white text): Selling my home / For buyers and their agent · Insurance or a claim / Proof of condition and belongings · Refinance or appraisal / Upgrades and upkeep that add value · Just for me / Everything, nothing hidden. Mono help `PICKS SENSIBLE SECTIONS AND PRIVACY · CHANGE ANYTHING BELOW`.
- `WHAT'S IN IT` + right `{n} PAGES`; bordered row group, each row title, grey sub, mono page count (`1 PAGE` / `2 PAGES`, `OFF` when off; title greys when off), cobalt switch:
  - The house at a glance / Facts, record score, totals, anything worth knowing (1)
  - Systems & upkeep / Ages, how they've been kept up, warranties, what's coming (1)
  - Improvements / "3 of 4 finished · you pick" + cobalt "Choose projects ›" (only when on) -> ReportProjects (1)
  - Full maintenance log / Every entry, one line each · 47 entries (2)
  - Belongings & photos / Room-by-room photos for claims (2)
  - Emergency info / Shutoffs, contacts — never for buyers (1)
  - Preset matrix (HTML): glance, systems, improvements on for all; log only "Just for me"; belongings only "Insurance"; emergency only "Just for me". Overrides are remembered per purpose.
- `MONEY` 3 chips-cards: Every cost / `EACH RECEIPT` · Totals only / `BY SYSTEM + PROJECT` · No money / `DATES AND WORK ONLY`. Defaults: sell totals, insurance every, refi totals, me every.
- `PRIVACY` 4 switches: Hide what I paid for the house / `PURCHASE PRICE AND MORTGAGE` (on unless "Just for me") · Show "Owner" instead of names / `HOUSEHOLD AND CONTACT NAMES` (on for Selling only) · Mask serial and policy numbers / `SHOWS ••••7719 INSTEAD` (on unless "Just for me") · Leave out photos of the inside / `KEEPS SYSTEM LABELS AND BEFORE/AFTERS` (off).
- `THE ACTUAL DOCUMENTS` radio cards: Just a list of them / Titles and dates in the report · the files stay in Keystona (default) · Add them to the end / Receipts, warranties and permits as extra pages · about +18 pages · Separate download / A ZIP of the original files next to the report.
- Cobalt full-width "👁 Preview · {n} pages" -> ReportPreview. Page count = sum of section pages (+ document pages when "Add them to the end").

### 6.15 ReportProjects (sheet, 9.1b)
- "Cancel" · "Projects in the report" · cobalt pill "Done". "Each one gets a short entry: a before & after, what it cost, who did it and what's on file."
- Checkbox cards (checked = 1.5 pt ink border, cobalt box): name + right cost; mono `{when} · {duration} · {N PHOTOS | NO PHOTOS}`; olive mono `{x} OF {y} DOCUMENTED[ · PERMIT + 10-YR WARRANTY]` or grey `OWNER-REPORTED`. Unchecked owner-reported DIY job shows "Small DIY jobs can make a report look padded."
- `STILL GOING` dashed card: "Primary bath renovation" / `PHASE 3 OF 5 · SHOWS AS "IN PROGRESS" IF YOU ADD IT` + switch (off). Mono `HANDY IF YOU LIST BEFORE IT'S FINISHED · BUYERS SEE THE PLAN AND THE PERMIT`.

### 6.13 ReportPreview (9.1d)
- Header: cobalt "Edit" (left) -> builder; "Preview" / mono `FOR BUYERS · 3 PAGES`. Grey backdrop, white pages with shadows.
- Page 1: Keystona logo + mono `REPORT KS-7HX2Q · OCT 5, 2026`; **coral band** (the screen's one coral surface) `HOME HISTORY REPORT`, "1428 Elm Hollow Ln", "Springfield, AL 35758 · built 1998 · 2,140 sq ft · 4 bed / 2.5 bath · climate 4A"; 4 stat tiles (86% Record complete · 23 entries have proof [olive outline]; 41 of 47 Maintenance tasks done on time; $9,070 3 improvements since 2024; 2 Warranties that go to the next owner); `WORTH KNOWING` amber-outline callout "Water heater is at the end of its expected life" / "Installed 2014, flushed every year. Plan on replacing it in the next year (about $1,400–1,900)."; trust key "✓ Documented — proof on file" / "○ Owner-reported"; QR + "Every line in this report opens to its receipt or photo at keystona.app/r/7HX2Q. Prepared by the owner using Keystona. Not a home inspection."; footer `1428 ELM HOLLOW LN · HOME HISTORY REPORT` `1 / 3`.
- Page 2 "Systems & upkeep": table `SYSTEM` (name + brand · year) / `LIFE USED` (bar; amber when near end) / `UPKEEP` (olive check or empty circle + "Serviced every fall · 4×", "Installed Jun 2026", "Flushed yearly · 3×", "Looked over Apr 2026", "Nothing on record yet", "Washer, dryer, fridge +3") / `WARRANTY` ("Parts to 2031", "Parts + labor to 2036", "Replace soon", "—", "1 under warranty"). `COMING UP · NEXT 5 YEARS`: 2027 Replace the water heater $1,400–1,900 · 2029 Repaint the exterior trim $2,000–3,000 · 2031 Roof nears 20 years · get it inspected —. "47 maintenance entries since Mar 2024 are summed up above. The full log, with every date and receipt, is at the link."
- Page 3 "Improvements": per project before/after thumbnail pair (`BEFORE` / lime `AFTER` badges), name + cost, dates · duration, "who · what's on file", olive `✓ 3 OF 3 DOCUMENTED`. "Every photo, invoice and permit for these projects is at the link."
- Below pages: mono `THAT'S THE WHOLE REPORT · THE LINK OPENS ANY LINE TO ITS RECEIPT, PHOTOS OR FULL LOG`. Bottom bar: outline "Change" -> builder; cobalt "⤴ Share the report" -> ReportShare.

### 6.14 ReportShare (sheet over the preview, 9.1d)
- "Cancel" · "Share the report". Radio cards with 42 pt icon tile (selected = ink tile, 2 pt ink border): A live link / Best for buyers and agents. You can turn it off any time. · A PDF file / Email it, AirDrop it, or print it for the folder at closing. · A QR code / For the listing flyer — scans open the live link.
- Link panel: grey field `keystona.app/r/7HX2Q` + cobalt "Copy"; `WHAT THEY SEE` chips Stays up to date (default) / Today's version, help `NEW RECORDS SHOW UP AS YOU ADD THEM · SAME SECTIONS AND PRIVACY` or `FROZEN AS OF OCT 5 · GOOD FOR A SIGNED DISCLOSURE PACKET`; `LINK STOPS WORKING` chips In 30 days (default) / After closing / Never; eye icon "Opened 3 times · last by someone in Huntsville, 2 hrs ago" + coral text "Turn off".
- PDF panel (HTML only): mono `PDF`, "1428-Elm-Hollow-Home-History.pdf", `3 PAGES · 1.2 MB · A SNAPSHOT OF TODAY`. QR panel (HTML only): QR image, "For the listing flyer or the counter at an open house", buttons "Save image" / "Print a sign".
- CTA (cobalt): "Copy & share link" / "Share PDF" / "Share QR code". Mono `EVERY REPORT HAS AN ID BUYERS CAN CHECK · KEYSTONA.APP/R/7HX2Q`.

### 5.24 ProjectShare (sheet over ProjectDone, 9.1e)
- Behind: "‹ Projects" + "Share" (top right), `FINISHED MAY 24, 2026 · TOOK 5 WEEKS`, "Guest bath refresh".
- "Cancel" · "Share this project". Thumbnail + "Guest bath refresh" + mono `FINISHED MAY 24 · $2,240 · 31 PHOTOS`.
- Radio cards: Just this project / A one-page link you can send to anyone (default) · The before & after photo / One image with the badges, ready for anywhere · In my Home History Report / One short entry on the Improvements page.
- Page option -> `SHOW` switches: What it cost / `TOTAL ONLY · $2,240` (off) · Who did the work / `RIDGELINE ELECTRIC · YOU + ALEX` (on) · My "next time" notes / `HIDDEN BY DEFAULT` (off).
- Report option (HTML): "It's already in your Home History Report. Anyone with your report link sees it on page 3, under Improvements."
- CTA: "Copy link" / "Share image" / "Open the report" (-> ReportPreview).

---

## 2. Conflicts and ambiguities (PNG wins)

| # | Conflict | Decision |
|---|---|---|
| C1 | ReportBuilder PNG: Settings tab active, back "‹ Home profile"; Notes: reached from the Home profile card; Export (Settings) card also leads here. | One route in the Home branch; the Export card switches tab with `context.go`. Back always "Home profile". D14. |
| C2 | SRS v2.0 + HR-002 six sections (Overview, System Inventory, Maintenance Timeline, Improvements, Investment Summary, Active Warranties) vs kit 3 pages (+ optional log / belongings / emergency). | Kit. Decided launch (top of file). |
| C3 | Kit link/ID `7HX2Q` (5 chars, ~25 bits) is both the public link and the "ID buyers can check". Guessable: a 5-char space can be walked, and the link carries an address, systems, photos. | Split: secret 128-bit link token + public 5-char report code for verification. D5. |
| C4 | `keystona.app/r/...` domain: does not exist; no web host; Supabase Edge Functions rewrite `text/html` GET responses to `text/plain` unless a custom domain is configured (Supabase docs, Functions limits). | Launch link = Edge Function serving the PDF; base URL configurable; HTML viewer on keystona.app later. D1. |
| C5 | "Every line in this report opens to its receipt or photo", "The link opens any line to its receipt, photos or full log", "Every photo, invoice and permit ... is at the link": needs an HTML viewer with per-line drill-down. | Not possible on Supabase alone (C4). Until the viewer exists the link opens the PDF; these 3 lines get invented interim copy (listed in FOLLOW_UPS). D1. |
| C6 | "last by someone in Huntsville": IP-to-city needs an external geo service; storing IP is PII (Security §5.1). | Count + relative time only. D7. |
| C7 | "Stays up to date" is the kit default; the brief recommends a frozen snapshot; the PDF is rendered on device (D4), so the server cannot refresh content by itself. | Every publish is a frozen, server-built snapshot; "Stays up to date" = the app republishes automatically when the data changes. D3. |
| C8 | Record numbers are inconsistent: 86% vs "23 of 47 entries have proof" (= 49%); 47 = maintenance entries elsewhere. | One formula, computed; kit copy shape kept. D12. |
| C9 | "Warranties that go to the next owner", "Parts to 2031", "Parts + labor to 2036": no transferable flag and no coverage type on systems/appliances/documents (live schema). | Show active warranties with invented label until columns exist. D11. |
| C10 | ReportProjects HTML computes per-project photo options (Before & after / Best 6 / No photos) that the template never renders; PNG has none. | PNG: checkbox only (Notes agree). |
| C11 | Next-time notes: Notes "never included in the report"; ProjectShare has a "My next time notes" switch. | Both hold: never in the home report; optional (off) on a one-project link. |
| C12 | "YOU + ALEX" (household member) on ProjectShare; household is deferred (Sprint 7 D7 = H1). | Contractors + "You" only until household ships. |
| C13 | "climate 4A": `properties.climate_zone` is a smallint (no moisture letter). "$1,400–1,900" ranges: `estimated_replacement_cost` is one number. | "climate 4"; "about $X" from the single value (or ±15 % band; D-lite in §4 G5). |
| C14 | Emergency section: allowed in "Just for me" (default on) and togglable anywhere, but a link/QR is public and shutoff locations, contacts and insurance are sensitive. | Emergency info only in a PDF file; when on, Link and QR are disabled with a line of invented copy. D8. |
| C15 | Paywall feature copy says "as a PDF"; kit share also offers link + QR. | Not a conflict; copy kept. |
| C16 | "One coral surface": Builder has the coral `★ PREMIUM` pill + coral tab; Preview's coral band is inside the report page; Share's coral "Turn off". | Follow the PNGs. |

---

## 3. Existing code

### 3.1 Touched (no legacy report feature exists; nothing to delete wholesale)
| File | Lines | Today | Fate |
|---|---|---|---|
| `settings/screens/settings_export_screen.dart` | 277 | `_onReport` (52-54): Premium -> snackbar `reportSoon`, free -> SettingsPremium | Keep; Premium branch goes to the builder (one line). Track A |
| `settings/widgets/export/home_history_report_card.dart` | 92 | Kit card, `isPremium` switches "Build my report" / "Unlock with Premium" | Keep as is |
| `settings/widgets/export/report_preview.dart` | 147 | Static mini preview (no address, FOLLOW_UPS L198) | Keep; optional address from summary |
| `settings/widgets/export/report_stats_grid.dart` | 74 | 4 stat tiles from `get_account_summary` | Keep |
| `settings/settings_copy.dart` | — | `openReport` (invented), `reportSoon` (174-178) | Delete `reportSoon`. Track A |
| `home_profile/screens/home_profile_screen.dart` | 176 | Docstring (line 30): History Report card left out (FOLLOW_UPS L93 "hidden until Sprint 9") | Add the kit's ink card "Home History Report" / "Your home's record, ready to share when you sell. Add the roof's install receipt to finish it." -> builder (free -> paywall). Track A |
| `projects/screens/project_done_screen.dart` | 268 | "Share" action (147-151) -> snackbar `ProjectsCopy.shareSoon` | Opens ProjectShare. Track C |
| `projects/screens/photo_comparison_screen.dart` | 314 | `onShare` (232) -> snackbar `PhotosCopy.shareSoon` | Reuses the before/after image composer. Track C |
| `projects/projects_copy.dart` / `photos_copy.dart` | — | `shareSoon` (167 / 40) | Delete. Track C |
| `subscription/widgets/premium/premium_feature_list.dart` | — | "Home History Report" feature row | Keep |
| `supabase/functions/export-user-data/index.ts` | 235 | `USER_TABLES` list | Add `home_reports` (owner's own data export). Foundation |

### 3.2 Reusable
- `home_profile/lifespan/{lifespan_reading,lifespan_forecast}.dart` (221 + 91): life used %, aging 75 / end-of-life 90 / past 100, next-5-years forecast. The SQL builder must mirror these (parity test).
- `_home_score_pillars` (SQL): on-time rule `completed_date <= due_date` (the "41 of 47" tile mirrors it).
- `get_account_summary()` (SECURITY INVOKER): Export tiles. `is_premium(uid)` (SECURITY DEFINER, service_role only): use inside the publish RPC.
- `pdfx` (in pubspec): renders PDF pages to images (preview and "Add them to the end" rasterising). `share_plus`, `path_provider`, `flutter_image_compress` (drops EXIF incl. GPS by default), `url_launcher`, `package_info_plus` are present.
- `purge-deleted-accounts` deletes `{uid}/` in **every** bucket it lists and then properties (cascade): a new `reports` bucket and an FK-cascaded table are covered with no code change.
- Sprint 0 widgets (`aurora_sheet`, `aurora_button`, `aurora_toggle_row`, `aurora_card`, `snackbar_service`, `error_view`).

### 3.3 Dependencies
Not present: `pdf`, `printing`, `qr_flutter`, `archive`. Present: `share_plus ^12.0.1`, `pdfx ^2.9.2`, `path_provider`, `flutter_image_compress`. No associated domains / app links configured (none needed: the public link opens in a browser).

---

## 4. Data: what feeds each section (live schema verified 2026-11-18)

| Section | Source (columns verified) | Notes |
|---|---|---|
| Header facts | `properties`: address_line1/2, city, state, zip_code, year_built, square_feet, bedrooms, bathrooms, climate_zone, property_type | Never: `purchase_price`, `down_payment` unless "Just for me" with "Hide what I paid" off. `exterior_photo_path` lives in the PUBLIC `property-photos` bucket: never link it; embed only. |
| Record % / suggestion | `task_completions` (linked_document_ids, completion_photos), `item_service_log.document_id`, finished `projects` + `project_documents`, `project_budget_items.receipt_document_id` | Computed (D12). |
| Tasks on time | `maintenance_tasks.due_date/status/deleted_at/notifications_enabled` + `task_completions.completed_date/due_date` | Mirror `_home_score_pillars`; window: all time (kit "since Mar 2024"). |
| Improvement spend | `projects.actual_spent`, `actual_end_date`, `status = completed` (+ selected ids) | Only included projects (Notes). |
| Warranties | `systems/appliances.warranty_expiration`, `warranty_provider`, `linked_warranty_doc_id` | No transferable / coverage columns (G2). |
| Worth knowing | systems/appliances life used ≥ 90 % (LifespanReading), `estimated_replacement_cost`, upkeep counts | Generated sentence from data, no free text. |
| Systems & upkeep | `systems`: category, system_type, name, brand, installation_date, expected_lifespan_min/max, lifespan_override, status (`active`/`needs_repair` only), serial_number (masked or omitted), warranty_*; `appliances` aggregated (count, avg age, warranty count); upkeep = completions of tasks with `linked_system_id` + `item_service_log` (kind, service_date) | "Serviced every fall · 4×" = count + dominant season from completion months. |
| Coming up | LifespanForecast replacements + `maintenance_tasks` with `recurrence_interval_years` and `estimated_cost` due within 5 years | |
| Full maintenance log | `task_completions` (completed_date, task name, contractor_company, service_cost + materials_cost) + `item_service_log` (service_date, title, provider, cost) | Never: `notes`, `findings` free text, `completed_by`, `contractor_name` (person) when names hidden, `contractor_phone`. |
| Improvements | `projects` (name, description, actual_start/end_date, actual_spent, status, work_type), `project_photo_pairs` -> `project_photos.storage_path` (before/after), `project_contractors` -> `emergency_contacts.company_name`, `project_documents.link_type` (receipt/permit/contract/invoice/warranty/general), budget items + `project_contractor_payments.receipt_document_id` | Never `next_time_notes`, `review_notes`, `rating`, contract amounts, payment schedule. In progress: status `in_progress`/`on_hold` + `project_phases`. Cancelled never. |
| Belongings & photos | No inventory model (SRS v2 Home Inventory). Nearest: `appliances` (name, brand, model, location, purchase_date, purchase_price) + `item_photos` (file_path, photo_type) | D10. |
| Emergency info | `utility_shutoffs` + `shutoff_photos`, `emergency_contacts` (name, company, phone), `insurance_info` (carrier, policy_number masked, coverage) | PDF only (D8). |
| Documents list / appendix / ZIP | `documents` (name, document_type_id -> type/category, created_at, page_count, file_path, mime_type, deleted_at) | Eligible categories only: Warranties & Manuals, Maintenance Records, Permits & Compliance. Never Ownership (deed, closing disclosure), Insurance, Financial (mortgage, tax return). Never `ocr_text`, `notes`, `metadata`. |

Live data: 2 properties, 13 projects, **0 photo pairs**, 27 completions, 28 documents. Seed a pair before testing improvements.

Gaps (no migration applied)

| # | Need | Live state | Suggestion |
|---|---|---|---|
| G1 | Reports table, bucket, RPCs, link endpoint | None (`report`/`share`/`link` tables: none; buckets: 7, no `reports`) | §5. |
| G2 | Transferable warranty + coverage | Absent | Launch: count active warranties, label "Warranties still active", show "Warranty to 2031" (invented). Later: `warranty_transferable bool`, `warranty_coverage text` on systems/appliances + form fields. D11. |
| G3 | Belongings room-by-room | No inventory model | D10. |
| G4 | Climate "4A" | smallint | "climate 4". |
| G5 | Cost ranges | single `estimated_replacement_cost` | "about $1,600" (invented form) unless Caleb wants ±15 %. |
| G6 | "After closing" | No closing date anywhere | Ask a date in a small sheet (invented); expire closing + 7 days. D6. |
| G7 | Report code/token generation | `pgcrypto` installed (`gen_random_bytes`) | Server-side only. |
| G8 | Rate limiting on a public endpoint | Nothing | `report_rate_limits` table keyed by salted IP hash; pruned by `pg_cron` (installed). |
| G9 | Household names on ProjectShare | Household deferred | C12. |

---

## 5. Public-link model

**Principle: the server decides what is in a report; the client only chooses options.** Redaction happens in SQL, so a stored snapshot, a PDF and any future web view can only contain what the owner previewed.

Tables (one migration, additive, rollback block, SQL test):
- `home_reports`: `id uuid pk`, `user_id uuid NOT NULL -> auth.users ON DELETE CASCADE`, `property_id uuid NOT NULL -> properties ON DELETE CASCADE`, `kind text CHECK (home|project)`, `project_id uuid NULL -> projects ON DELETE CASCADE` (kind = project), `code text UNIQUE NOT NULL` (5 Crockford base32 chars, shown `KS-7HX2Q`), `link_token text UNIQUE NOT NULL` (22 chars, 128 bits from `gen_random_bytes`), `purpose text CHECK (sell|insurance|refi|me)`, `config jsonb NOT NULL` (whitelisted keys), `mode text CHECK (live|frozen)`, `snapshot jsonb NOT NULL`, `snapshot_hash text`, `snapshot_built_at timestamptz`, `pdf_path text`, `pdf_pages smallint`, `pdf_bytes int`, `pdf_hash text`, `expiry text CHECK (days30|closing|never)`, `closing_date date`, `expires_at timestamptz`, `revoked_at timestamptz`, `view_count int DEFAULT 0`, `last_viewed_at timestamptz`, `created_at`, `updated_at`. Partial unique index: one active home report per property, one active link per project (`WHERE revoked_at IS NULL`). Index on `link_token`, `code`.
- RLS: owner SELECT only (`user_id = auth.uid()`); no INSERT/UPDATE/DELETE policies; writes through RPCs. `REVOKE ALL ... FROM PUBLIC, anon`.
- `report_rate_limits (ip_hash text, window_start timestamptz, hits int, PK(ip_hash, window_start))`: service_role only.

Functions (every one `REVOKE ... FROM PUBLIC, anon`, then grant):
- `build_home_report(p_property_id uuid, p_config jsonb) RETURNS jsonb`, **SECURITY INVOKER** (runs under the owner's RLS; also used by the preview): structured data only (numbers, dates, names of things), never sentences; applies money mode, privacy switches, eligible document categories, deleted_at filters, and the always-excluded list (D8). Mirrors LifespanReading and the on-time rule.
- `build_project_page(p_project_id uuid, p_config jsonb)`: same for one project (cost, who, notes switches).
- `publish_home_report(p_property_id, p_config, p_mode, p_expiry, p_closing_date) RETURNS jsonb` SECURITY DEFINER: `auth.uid()` owns the property, `is_premium(auth.uid())`, config whitelist; builds the snapshot itself (explicit property filter), inserts or updates the active row (same link on republish), returns `{id, code, link_token, snapshot, snapshot_hash}`. `publish_project_link(...)` likewise.
- `attach_report_pdf(p_id, p_path, p_pages, p_bytes, p_snapshot_hash)`: owner only; rejects a stale hash (PDF must match the stored snapshot); path must be `{uid}/{id}/report.pdf`.
- `update_report_link(p_id, p_mode, p_expiry, p_closing_date)`, `revoke_home_report(p_id)` (sets `revoked_at`; re-sharing after "Turn off" makes a new token).
- `report_for_link(p_token)` / `report_for_code(p_code)` / `record_report_view(p_id)`: service_role only (Edge Function).

Storage: private bucket `reports`, 25 MB, `application/pdf` + `image/jpeg` (project before/after image + future viewer images); path `{uid}/{report_id}/report.pdf`; policies copy the `(storage.foldername(name))[1] = auth.uid()` pattern. Photos are **embedded** in the PDF (downscaled, re-encoded so EXIF/GPS is gone); no public or long-lived photo URLs are ever produced.

Edge Function `r` (`verify_jwt = false`), URL `https://hmvsiiicjwygayekwaor.supabase.co/functions/v1/r/<token>`:
- `GET /r/<22-char token>`: look up via service role; 410 plain text when revoked, expired, or the owner's `account_status <> 'active'` (pending deletion stops links at once); else stream the PDF from storage with `Content-Type: application/pdf`, `Content-Disposition: inline; filename="1428-Elm-Hollow-Home-History.pdf"`, `Cache-Control: private, no-store`, `X-Robots-Tag: noindex, nofollow`, `Referrer-Policy: no-referrer`, `X-Content-Type-Options: nosniff`. Streaming (not a redirect) keeps storage paths and signed URLs out of the browser.
- `GET /r/KS-XXXXX` (verify): plain text "Keystona report KS-7HX2Q · issued Oct 5, 2026 · 3 pages · active (or turned off) · a home in Springfield, AL". City only, never the street; no content.
- Views: `record_report_view` unless HEAD or a link-preview bot UA (iMessage/Facebook/Slack/Twitter/WhatsApp/Discord/LinkedIn crawlers). Rate limit 60 req/min per salted IP hash (daily salt in Vault); IP never stored raw. Logs carry the report id only, never token, IP or address.
- Premium lapse: existing links keep serving to their expiry; publishing and auto-refresh need Premium (D6).

Deletion and export: FK cascades + the purge's all-bucket sweep remove reports and PDFs; pending deletion blocks links immediately; `home_reports` joins the owner's data export. SQL test proves the cascade.

Upgrade path (when Caleb buys a domain; nothing in the app changes except `AppConfig.reportBaseUrl`): (a) `keystona.app` on a static host (Cloudflare Pages / Vercel) with a small viewer that fetches a JSON variant of `r` (CORS) and renders the stored snapshot as HTML with per-line drill-down (short-lived signed URLs to eligible documents, issued per view), OG preview image, and "verify" page; or (b) Supabase custom domain add-on so `r` may return HTML directly. Old function URLs keep working, so printed QR codes do not break.

---

## 6. PDF: device vs Edge Function

**Recommend: render on device with the `pdf` package (+ `printing` for print/share), preview the real PDF with `pdfx` (already a dependency).**
- One layout implementation: the preview shows the exact bytes that get shared (no Flutter-widget copy of the report to keep in sync).
- Edge limits: 2 s CPU per request, 256 MB memory, no headless browser on Supabase (HTML-to-PDF impossible); Deno options (`pdf-lib`, `jsPDF`) are low-level drawing with manual text wrapping, would duplicate the design in TypeScript and need bundled fonts anyway.
- Photos are already reachable on device via the owner's signed URLs; embedding them server-side would mean service-role reads of every photo per render.
- Works offline-ish (render) and costs no server CPU.
Costs: render in an isolate (`compute`), 1-3 s with photos (skeleton page meanwhile; exceeds the 1 s interaction budget for this one step, flagged); "Add them to the end" rasterises document PDFs with `pdfx` (larger file, image pages). The server cannot attest a device-rendered PDF (risk 2); `attach_report_pdf` binds it to the server snapshot hash, and the future HTML viewer renders from the server snapshot.
Font: the `pdf` package cannot use the platform font. Bundle Inter (OFL, 3 weights, ~0.9 MB) **for the PDF only** (exception to "never bundled", needs OK), or use built-in Helvetica (Latin-1 only: "·", "–", "•" fine, "✓", "→" drawn as vectors). D16.

## 7. QR, share sheet, ProjectShare

- Link: "Copy & share link" -> `Clipboard` + `SharePlus.share(uri)`. The field shows the real URL, middle-truncated.
- PDF: write to a temp file named `{street}-Home-History.pdf` and `SharePlus.shareXFiles` (Mail, AirDrop, Files, Print). Panel copy uses the real page count and size.
- QR: `qr_flutter` in the app; the PDF cover uses the `pdf` package's built-in `BarcodeWidget` (QR). "Share QR code" / "Save image" -> PNG via `RepaintBoundary` through the share sheet (its "Save Image" covers saving, no Photos permission). "Print a sign" -> one-page PDF (address + QR + code) via `Printing.layoutPdf`.
- ZIP ("Separate download"): on-device `archive` ZIP of eligible original files, shared with the PDF; never on the link. D9.
- Live refresh: `ReportRefresher` service on app resume (signed-in user only, at most every 6 h): for each live report call `build_home_report`; if the hash differs, re-render, upload, `attach_report_pdf`. Listed in `tool/keepalive_allowlist.txt` if it holds state; reset on sign-out.
- ProjectShare reuses the pipeline: "Just this project" = `kind = project` row, `build_project_page`, one-page PDF from the shared pdf kit, same `r` endpoint, default 30-day expiry, "Turn off" shown when a link exists (invented; not drawn). "The before & after photo" = on-device composite (pair side by side with BEFORE / AFTER badges, EXIF stripped) shared as an image; disabled with a line of copy when the project has no pair. "In my Home History Report" = shows the drawn sentence when the active report includes the project, otherwise invented copy + "Open the report" -> builder with the project preselected.

---

## 8. Proposed tracks (disjoint file sets)

New feature folder `lib/features/report/`.

### Foundation (one backend agent + one Flutter agent, before tracks; needs OK on migrations, Edge Function, router, pubspec)
1. Migration `2026112xxxxxxx_sprint9_home_reports.sql`: tables, RLS, indexes, bucket + storage policies, `build_home_report`, `build_project_page`, publish/attach/update/revoke RPCs, service-role lookups, rate-limit table + prune cron. SQL test `supabase/tests/sprint9_reports_test.sql`. Advisors after.
2. Edge Function `supabase/functions/r/index.ts` (+ `_shared` reuse of sentry); add `home_reports` to `export-user-data` `USER_TABLES`.
3. Contracts (by path and signature):
   - `report/models/report_config.dart` (@freezed: purpose, sections, money, privacy, attachments, projectIds, includeInProgress), `report/services/report_presets.dart` (`ReportPresets.forPurpose(...)`, page counting; pure).
   - `report/models/report_snapshot.dart` (@freezed parse of builder JSON), `report/models/home_report.dart` (row).
   - `report/repositories/report_repository.dart` (abstract: `build(propertyId, config)`, `buildProject(projectId, config)`, `publish(...)`, `publishProject(...)`, `attachPdf(...)`, `updateLink(...)`, `revoke(id)`, `watchActive(propertyId)`, `activeForProject(projectId)`), Supabase impl, provider.
   - `report/services/pdf/pdf_kit.dart` (fonts, colours from tokens, page frame, trust marks, header/footer, QR) and signature `Future<Uint8List> buildReportPdf(ReportSnapshot s, ReportRenderInput input)` (Track B fills) and `Future<Uint8List> buildProjectPdf(...)` (Track C fills).
   - `report/services/report_link.dart` (`Uri linkFor(token)`, `String displayCode(code)`) from `AppConfig.reportBaseUrl` (dart-define, default the `r` function URL).
   - Tokens `core/theme/aurora_report_a.dart`; tracks add `_b`, `_c`.
4. Fixtures `test/support/report_fixtures.dart` (kit numbers above; sell / insurance / me; with and without pairs).

### Track A (9.1a + 9.1b): Builder, Projects picker, entry points
Owns `report/screens/report_builder_screen.dart`, `report/widgets/builder/*`, `report/widgets/projects/*` (ReportProjects sheet), `report/providers/report_draft_provider.dart` (autoDispose; seeded once in `initState` from the active report's config or the preset), `report/report_builder_copy.dart`, the Home profile card (`home_profile/widgets/profile/history_report_card.dart` + 1 line in `home_profile_screen.dart`), the Export hook (`settings_export_screen.dart` line 52-54, `settings_copy.dart` `reportSoon`).

### Track B (9.1c render + 9.1d): PDF, Preview, Share, refresh
Owns `report/services/pdf/report_pages/*`, `report/screens/report_preview_screen.dart`, `report/widgets/preview/*`, `report/widgets/share/*` (ReportShare sheet: link / PDF / QR, expiry, mode, views, Turn off), `report/services/report_zip.dart`, `report/services/report_refresher.dart`, `report/report_share_copy.dart`.

### Track C (9.1e): ProjectShare
Owns `report/services/pdf/project_page.dart`, `report/services/pair_image_composer.dart`, `projects/widgets/share/*` (ProjectShare sheet), `projects/screens/project_done_screen.dart` (Share action), `projects/screens/photo_comparison_screen.dart` (onShare), `projects_copy.dart` / `photos_copy.dart` (`shareSoon` removal), `projects/project_share_copy.dart`.

### Tests (written by `keystona-qa-specialist`, NOT run until the end)
- Unit: preset matrix (4 purposes x 6 sections, money and privacy defaults, per-purpose overrides), page counting (+ document pages), money formatting (every / totals / none), serial mask `••••7719`, snapshot parsing (missing optionals), link/code formatting, live-refresh throttle and hash compare, documented-count and record-% rules, pair composer (badge positions), expiry dates (30 days, closing + 7).
- PDF: build with `compress: false` and assert bytes do NOT contain serials, policy numbers, owner name/email, next-time notes, purchase price when hidden; page count matches the builder; trust marks present.
- Widget (responsive harness, fakes): Builder (radio cards 2x2, switches at the right edge, page count right-aligned, "Choose projects ›" only when Improvements is on, Preview button full width), ReportProjects (Done top right, cost at the right edge, owner-reported unchecked with the hint), Preview (Edit top left, Change + Share bottom, skeleton while rendering, error + retry), Share (3 options, Link/QR disabled when Emergency is on, Turn off right-aligned, CTA label per option), ProjectShare (3 options, switches per option, image option disabled without a pair), free user -> paywall.
- Provider: draft not leaking between properties/sign-ins (state-leak guard), optimistic Turn off with rollback, invalidation of active report after publish.
- SQL (`BEGIN ... ROLLBACK`; `select 'PASS'`): anon cannot execute any report function or read `home_reports`; user B cannot build/publish/revoke user A's report; publish requires Premium; config whitelist rejects unknown keys; builder excludes deleted rows, ineligible document categories, notes/OCR/next-time/phones/emails; masking and money modes; stale `attach_report_pdf` hash rejected; one active report per property; property delete cascades; `report_for_link` hides revoked/expired/pending-deletion.
- Edge (Deno test or curl script): 410 cases, bot UA not counted, headers present, verify response has no street, rate limit trips.
- End of sprint (CLAUDE.md step 3): analyze, full test, `tool/check_hardcoded.sh lib/features/report lib/features/projects/widgets/share`, `tool/check_state_leaks.sh`, duplicate router paths, file sizes, advisors; open a real link in Safari/Chrome on a phone (an agent cannot).

---

## 9. Router / shared widgets / approvals / external setup

- Router (needs OK): `AppRoutes.reportBuilder = '/home/report'`, `AppRoutes.reportPreview = '/home/report/preview'` in the Home branch (static segments, no params). ReportProjects, ReportShare, ProjectShare are sheets (no routes). Export card -> `context.go(AppRoutes.reportBuilder)` (tab switch). Grep duplicate `path:` after.
- Core widgets (need OK): none required. Candidates already waiting in FOLLOW_UPS (radio choice card, bordered row group, back link, segmented chips) are used heavily here again; promoting radio card + row group now would save three private copies.
- pubspec (needs OK): `pdf`, `printing`, `qr_flutter`, `archive` (if D9 ZIP); Inter TTF assets for the PDF (if D16).
- **External setup by Caleb**: **none required for launch.** Links work on `https://hmvsiiicjwygayekwaor.supabase.co/functions/v1/r/<token>` with Supabase alone. Upgrade path (deferred with the other external setup): buy `keystona.app`; host a static viewer (Cloudflare Pages / Vercel, free tier) or enable the Supabase custom-domain add-on (paid) so HTML can be served; set `REPORT_BASE_URL` dart-define; later universal links (`apple-app-site-association`, `assetlinks.json`) if links should open the app for owners. Supabase-side (doable via MCP, needs OK): bucket, migration, `r` deploy, a Vault salt for IP hashing. Legal: the "Not a home inspection" disclaimer and a Privacy Policy line about shared reports.

---

## 10. Decisions (D1..D16, each with recommended default)

| # | Decision | Recommended default |
|---|---|---|
| D1 | Where public links live at launch | Edge Function `r` streams the PDF (no HTML possible without a custom domain); base URL in `AppConfig.reportBaseUrl`; drill-down copy (C5) replaced by interim invented copy until the keystona.app viewer exists. |
| D2 | Snapshot vs live data | Server-built snapshot (SQL, SECURITY INVOKER builder) stored at every publish; client sends options only; redaction in SQL; the link never reads live tables. |
| D3 | "Stays up to date" | Kit default kept; means the app republishes when the snapshot hash changes (checked on resume, max every 6 h, Premium only). "Today's version" never refreshes. Cover shows "Updated {date}". |
| D4 | PDF renderer | On device (`pdf` + `printing`); preview = the real PDF via `pdfx`; render in an isolate. |
| D5 | Link and ID | Secret 22-char token in the URL; public `KS-XXXXX` code for verification (city, issue date, pages, status only). Footer copy shows the code. |
| D6 | Expiry / revoke / lapse | 30 days default; "After closing" asks the date, expires closing + 7 days; "Never" allowed; "Turn off" revokes at once (new token if re-shared). Lapsed Premium: links serve to expiry, no publish/refresh. Pending account deletion: links stop at once. |
| D7 | View stats | Count + "last opened {relative}" ; no city, no IP stored; bots and HEAD excluded. |
| D8 | Always-excluded data | Owner name/email, contact phones/emails, every free-text note (task, completion, findings, document, project next-time, contractor review), OCR text, Ownership/Insurance/Financial documents, down payment; Emergency section only in a PDF file (Link/QR disabled when it is on). |
| D9 | Original documents | List = eligible categories by title + date; Appendix = eligible files rasterised (with a warning line); ZIP = on-device `archive`, shared with the PDF, never on the link. |
| D10 | Belongings & photos | Source from appliances grouped by `location` + item photos; "Leave out photos of the inside" drops the photos. (Alternative: hide the row until Home Inventory.) |
| D11 | Transferable warranties | Launch: "Warranties still active" + "Warranty to {year}" (invented); add `warranty_transferable` / `warranty_coverage` columns + form fields in a later sprint. |
| D12 | Record % | Documented entries / all entries (completions + service log + included finished projects); suggestion = the undocumented entry with the highest cost (or an active system with no install document), with the % it would reach. |
| D13 | Project rules | Documented = paid lines (budget items with actual cost, not returns, + paid contractor payments) with a receipt / all paid lines; permit/warranty tags from `project_documents.link_type`; owner-reported = no docs and no receipts; default unchecked = owner-reported and no contractor; in-progress = `in_progress`/`on_hold`, off by default; cancelled never. |
| D14 | Routes and entry points | `/home/report` + `/home/report/preview` in the Home branch; Home profile ink card (all users; free -> paywall) and the Export card (tab switch). |
| D15 | How many links | One active home report per property (republish keeps the link); one active link per project (30-day default, Turn off in ProjectShare, invented). |
| D16 | New deps and PDF font | Add `pdf`, `printing`, `qr_flutter`, `archive`; bundle Inter for the PDF only (exception to the system-font rule) rather than Helvetica. |

### Caleb's answers (2026-11-19)
All recommended defaults D1-D16 approved, including the migration, the `r` Edge Function, the router change (`/home/report`), the four packages and bundling Inter for PDFs only. External setup (domain `keystona.app`, web viewer or Supabase custom domain) is deferred with the other store setup.

## 11. Risks

1. **PII on a public link.** Address, system condition ("water heater past its life"), interior/project photos and costs leave the app. Mitigated by server-side redaction, eligible-category whitelist, 128-bit tokens, noindex/no-store, expiry and Turn off; not mitigable: a downloaded PDF or a messaging app's cached preview stays after Turn off (say so in the share sheet: invented copy).
2. **Forgery / trust.** A device-rendered PDF is uploaded by the owner; the server binds it to its own snapshot hash but cannot prove the bytes match. The trust marks are only as strong as the eventual HTML viewer (renders from the server snapshot). Disclaimer "Prepared by the owner ... Not a home inspection" stays.
3. "Stays up to date" refreshes only when the owner opens the app; a forgotten link can be weeks stale (cover shows the update date).
4. The SQL builder duplicates Dart lifespan/on-time logic; drift changes numbers between Home profile and the report. Parity test with shared fixtures.
5. Render time 1-3 s with photos breaks the 1 s budget for Preview; appendix mode can produce large PDFs (cap pages/size, warn).
6. The Supabase function URL is printed on flyers and PDFs; moving projects would break them. Get the domain before marketing the feature; keep `r` alive forever.
7. Link-preview bots and unfurlers fetch the PDF (counts, third-party caches).
8. Biggest single file risk: the builder SQL (many tables, privacy branches). Keep it in one migration with a thorough SQL test; review with `security-sentinel`.
9. Before/after features cannot be tested on the live DB (0 pairs): seed one.
10. Nothing proves the public link works in a real browser until a person opens one on a phone.
