# Sprint 4 (Emergency) pre-flight

Read-only research, 2026-10-23. Sources: the 12 `design/source/*.dc.html` (read in full; PNGs for all 12 in `design/screens/s04-emergency/01..12` viewed), Implementation_Notes, BUILD_ORDER Sprint 4 (lines 217-251), legacy code, `supabase/migrations/20260307161636_007_emergency_hub.sql`. The live DB was NOT queried; the insurance_info columns below come from the migration file and must be re-checked against information_schema before a track starts.

**Kit-wide facts**
- All 12 files are static mocks. Hub, Empty, Water, Gas, InsuranceList have an empty `renderVals()`; the rest only keep local form state. Every number, name and date is demo data (1428 Elm Hollow, J&R Plumbing, Statewide Mutual).
- Style: white page, no tinted fills, coral `#FF3B62` only for the Call 911 card (one coral surface) plus a few coral outlines/pills, cobalt `#2540D8` for actions/call buttons, lime text `#4A6604` READY pill, amber `#B08A00`/`#6B4F00` NOT SET UP and renewal. 44 pt call buttons.
- Back link text: Hub says "Home", every other screen says "Emergency" (or "Who to call" for ContactDetail).
- Every shutoff screen and the Setup/Local sheets carry the footer "SAVED ON THIS PHONE · WORKS WITHOUT INTERNET" (wifi-off icon). Hub header says "WORKS OFFLINE · SYNCED 4 MIN AGO". Contacts header: "EMERGENCY · WORKS OFFLINE".
- The bottom tab bar is drawn with Home highlighted (coral) on all 12; the Emergency Hub is not a tab (CLAUDE.md).
- Sheets (ShutoffSetup, ShutoffLocal, AddContact, AddInsurance): 22 pt top radius sheet over the parent screen, scrim 45%, grabber, grid header `Cancel | title | Save/Mark as ready`. Save is a disabled grey pill until valid. (Pitfall in CLAUDE.md: dismiss with the sheet's own context.)
- Call buttons all point to `href="#"`: tel: links are not defined by the kit. Must be `tel:` via `url_launcher` (already a dependency, used in `contact_card.dart:112`, `insurance_policy_card.dart:55`).

---

## 1. Per screen

### 4.1a EmergencyEmpty (2.7) `EmergencyEmpty.dc.html`
Shown when nothing is set up (0 of 5 ready). Not a state of the Hub in the HTML; it is its own file.
- Back "‹ Home" -> `Tabbed.dc.html`.
- Header: eyebrow `NOTHING SET UP YET`, H1 "Emergency", address line (no "N of 5 ready" suffix).
- Coral card, `aria-label="Call 911"`, 84 pt min: white circle with phone icon, "Call 911", "Fire, a gas smell, or anyone hurt — call first, then use this page". href `#` (needs `tel:911`).
- H2 "Be ready before you need it"; body "Ten minutes now saves panic later. Everything here works without internet — right when you need it most."
- 5-segment progress bar + `0 OF 5 READY`; segment 1 has a cobalt outline (current), others grey outline.
- Checklist (5 rows, 64 pt, each icon tile + title + mono caption + empty circle, all `href="#"`, first circle cobalt = next):
  1. Water shutoff · `WHERE IT IS · WHICH WAY TO TURN · 2 MIN`
  2. Gas shutoff · `USUALLY AT THE METER · 2 MIN`
  3. Electrical panel · `WHERE IT IS · WHICH BREAKER IS MAIN · 2 MIN`
  4. Who to call · `A PLUMBER, AN ELECTRICIAN, A NEIGHBOR · 3 MIN`
  5. Insurance · `POLICY NUMBER · CLAIMS LINE · 1 MIN`
- Cobalt pill CTA "Set up the water shutoff" (`#`; target = ShutoffSetup for water).
- Implied logic: "N of 5 ready" = water + gas + electrical `is_complete`, plus at least one contact, plus at least one policy. The CTA text names the next unfinished item (only "water" is drawn; other variants of the CTA copy are NOT defined).
- Hub vs Empty: the 5-item model here is not the same as the Hub's "SHUTOFFS · 2 OF 3 READY" header (3 shutoffs) and "4 of 5 ready" subtitle (Hub line 26).

### 4.1a EmergencyHub (2.8) `EmergencyHub.dc.html`
- Back "‹ Home". Eyebrow `WORKS OFFLINE · SYNCED 4 MIN AGO` (the last-synced stamp). Sub line `1428 Elm Hollow · 4 of 5 ready`.
- Call 911 card (same as Empty).
- Section `SHUTOFFS · 2 OF 3 READY`: 3 rows (72 pt min), order Water, Electrical panel, Gas (not fixed by the kit: gas is last because it is the not-set-up one; the Empty list order is water, gas, electrical).
  - Row = icon tile (dashed border when not set up), title, location text 13 pt (`location_description`), mono summary line, status pill, chevron.
  - Water: "Basement, left of the water heater", `BALL VALVE · TURN CLOCKWISE · +3 LOCAL`, READY pill (lime outline with check) -> `ShutoffWater`.
  - Electrical: "Garage, next to the side door", `MAIN BREAKER AT THE TOP · FLIP DOWN`, READY -> `ShutoffElectric`.
  - Gas not set up: "Usually at the meter outside", blue text "Set it up · 2 min", amber outline pill `NOT SET UP` -> `ShutoffSetup` (gas sheet).
  - Note the row 1 location is shorter than the Water detail's "WHERE" text; the Hub uses a shortened string. Either a separate short field or truncation of `location_description`; the kit shows different text (Hub "Basement, left of the water heater" vs Water "Basement, on the pipe left of the water heater — about knee height.").
  - `+3 LOCAL` = count of local shutoffs for water.
- Section `WHO TO CALL · 2 PINNED`, right link "All 6" -> `EmergencyContacts`. Rows 64 pt: initials avatar (outline, not coral here), name (+ `24/7` pill when `is_24x7`), mono `CATEGORY · (phone)` or `CATEGORY · hours` (J&R shows phone; Ridgeline shows "MON–FRI 7–5": rule is not stated; likely phone when 24/7, hours otherwise, or just inconsistent), 44 pt cobalt-outline round call button. Row tap -> ContactDetail (only J&R linked; Ridgeline `#`).
- Section `INSURANCE`: one row, shield icon, "Homeowners · Statewide Mutual", `POLICY HO-4471-882 · CLAIMS LINE`, call button (claims phone). Row -> `InsuranceList`. Only one policy shown (rule for several policies not defined).
- No bottom empty/other states drawn (no premium prompt, no offline banner).

### 4.2a ShutoffSetup (2.9) `ShutoffSetup.dc.html` (sheet, drawn for GAS; title "Set up gas shutoff.")
Used for water, gas (and electrical presumably) but only the gas version is drawn. Title text comes from the type; the gas-only note is the first block ("Gas only: say the safe thing first").
- Header: Cancel -> Hub; Save pill labelled "Mark as ready" (disabled until WHERE IS IT is non-empty; ready -> `ShutoffGas.dc.html`).
- Gas-only coral-outline note: "**Smell gas?** Leave the house and call 911 from outside. Only turn this off if it's safe to reach."
- Fields:
  - WHERE IS IT * (textarea, 2 rows, placeholder "e.g. Outside, left side of the house at the gas meter", help `THIS IS WHAT YOU'LL READ FIRST IN AN EMERGENCY — BE SPECIFIC`) -> `location_description`.
  - VALVE TYPE segmented: "Lever" / "Ball valve" (default Lever) -> `valve_type`.
  - WHICH WAY TO TURN IT: "Clockwise" / "Counterclockwise" (default Clockwise), help `A QUARTER TURN, UNTIL THE HANDLE IS CROSSWISE TO THE PIPE` -> `turn_direction`.
  - TOOLS NEEDED (single-line, "e.g. 12-inch adjustable wrench", help `WHERE THE TOOL IS KEPT HELPS TOO`) -> `tools_required` (jsonb array; a single string here).
  - ANYTHING ELSE (textarea 3 rows, placeholder "e.g. Don't turn it back on yourself — call the gas company to relight the pilots", help `WARNINGS · TURNING IT BACK ON · WHO TO CALL`) -> `special_instructions`.
  - PHOTOS: two dashed 4:3 tiles with camera icon: "WIDE SHOT OF THE AREA" and "CLOSE-UP OF THE VALVE", help `A PHOTO FINDS IT FASTER THAN WORDS IN THE DARK` -> `shutoff_photos` with two `photo_type`s (live values; migration default `location`). Camera/library choice, replace/remove, upload progress: not drawn.
  - Footer: `SAVED ON THIS PHONE · WORKS WITHOUT INTERNET`.
- Water variant: not drawn (no gas note, probably no gas company phone). Electrical variant: not drawn at all (main breaker label/amps, breaker map entry would be needed; see Gaps).
- NOT in the form but shown on the detail screens: step-by-step HOW list, LAST TESTED / LAST CHECKED date, USES GAS, power-company/gas-company phone. See gaps.

### 4.2b ShutoffWater (2.10) `ShutoffWater.dc.html`
- Top bar: "‹ Emergency" -> Hub; "Edit" (`#`; target = ShutoffSetup for water).
- Eyebrow `WATER SHUTOFF` + READY pill. H1 "Turn off the water" (28/800).
- WHERE: location text 22/700 ("Basement, on the pipe left of the water heater — about knee height."), 16:10 photo tile labelled WIDE SHOT (blueprint-grid placeholder when no photo).
- HOW: numbered 1-3 list (17 pt): "Find the yellow-handled ball valve on the main pipe." / "Turn the handle **a quarter turn clockwise**, until it sits crosswise to the pipe." / "Open the laundry-room faucet to drain the pressure." 16:9 tile `VALVE CLOSE-UP`.
- DETAILS key/value card: VALVE "Ball valve"; TURN "Clockwise · ¼ turn"; TOOLS "None needed"; LAST TESTED "Sep 12, 2026".
- Section `SHUT OFF JUST ONE AREA · 3` + "For a leak in one spot. Water keeps running everywhere else." List of local shutoffs (68 pt rows: name, location, mono `OVAL HANDLE · TURN CLOCKWISE`, chevron; hrefs `#`, so detail/edit of a local shutoff is NOT defined). Dashed button "+ Add a local shutoff" -> ShutoffLocal.
- Blue outlined call card "Call J&R Plumbing · YOUR PINNED PLUMBER · 24/7" -> `ContactDetail` (in the HTML) while its label says Call (a tap should dial; kit href goes to ContactDetail; PNG same). Ambiguous: follow the PNG/label: dial. Decision D6.
- Footer offline note.
- Bottom nav is drawn on this screen.

### 4.2b ShutoffGas (2.31) `ShutoffGas.dc.html`
Shares the Water layout: back/Edit (Edit -> ShutoffSetup), eyebrow+READY, H1 "Turn off the gas", WHERE, HOW (3 steps + close-up tile), DETAILS, call card, offline footer. Differences:
- Coral-FILLED alert card (this is the screen's one coral surface) "Smell gas? Get out first." / "Don't flip switches, light anything or use the garage door. Once you're outside, call 911 or the gas company. Only shut it off if it's safe to reach." + white button "Call 911".
- Steps: "Grab the 12″ adjustable wrench — it hangs on the garage pegboard." / "Find the flat tab on the pipe by the meter. Right now it lines up **with** the pipe." / "Turn it **a quarter turn** so the tab sits crosswise to the pipe."
- Amber-outline card (between HOW and DETAILS): "Don't turn it back on yourself" / "The gas company checks for leaks and relights the pilots on your <a>furnace</a> and water heater." furnace link -> `SystemDetail.dc.html` (cross-link into Home profile systems; needs system ids).
- DETAILS: VALVE "Quarter-turn tab"; TURN "Crosswise to the pipe"; TOOLS "12″ wrench · garage pegboard"; USES GAS "Furnace · water heater · range" (derived from systems/appliances with fuel = gas? no column known); LAST CHECKED "Oct 5, 2026".
- Call card: "Call Valley Natural Gas / GAS COMPANY · 24/7 LEAK LINE · (256) 555-0144" -> `gas_company_phone` (utility_shutoffs column exists) but the name "Valley Natural Gas" has no column; kit also lists Valley Natural Gas as a contact (EmergencyContacts: category utility).
- Gas valve type options differ from the form: form offers Lever / Ball valve; detail says "Quarter-turn tab".

### 4.2c ShutoffElectric (2.32) `ShutoffElectric.dc.html`
- Back/Edit (`#`), eyebrow + READY, H1 "Turn off the power".
- WHERE "Garage, on the wall next to the side door. Gray metal box at eye level." + WIDE SHOT tile (no close-up tile).
- `TURN OFF EVERYTHING`: 3 steps (Open the panel door. / Find the big breaker at the top marked **MAIN 200**. / Push it firmly to **OFF**. The whole house goes dark.). Coral-outline warning: "**Standing water near the panel?** Don't touch it. Call the power company to cut it at the meter."
- Breaker map `JUST ONE ROOM · FIND A BREAKER` with count (`18 BREAKERS`, or `N BREAKER(S)` when filtered): scrolling chips All, Kitchen, Heat & AC, Water, Laundry, Baths, Rooms, Garage, Outside; MAIN bar "MAIN · 200 A · WHOLE HOUSE"; two-column grid of 18 numbered breakers (44 pt min) each showing number, label, amps ("20 A"); selected area fills matches in cobalt and dims others to 35%; footnote `LABELS FROM YOUR PANEL PHOTO · TAP EDIT TO FIX ONE`.
  - Data: `circuit_directory` jsonb (number, label, amps, area). Area is a kit concept (7 areas + All) not in the live schema description; derive from a stored `area` key in each jsonb element or from a label keyword map. "Labels from your panel photo" implies an OCR/vision step: not specified (see decisions). The existing `circuit_directory_editor.dart` (375 lines) edits this already.
  - Layout in HTML is 2 columns x 9 rows (positions 1 left, 2 right, ...).
- Two call cards: "Call Ridgeline Electric / YOUR PINNED ELECTRICIAN · MON–FRI 7–5" -> ContactDetail; "Call the power company / OUTAGES + EMERGENCIES · (256) 555-0170" (`#`). No column holds the power company phone (see gaps).
- Footer offline note. No DETAILS table on this screen; the Hub row summary `MAIN BREAKER AT THE TOP · FLIP DOWN` comes from `main_breaker_location` + something (the "FLIP DOWN" part has no field).

### 4.2d ShutoffLocal (2.11) `ShutoffLocal.dc.html` (sheet over ShutoffWater)
- Cancel -> ShutoffWater, title "Add a local shutoff.", Save disabled until CONTROL and WHERE are filled.
- Context note: water icon, "Water · your **main shutoff** in the basement stays first on the page." (drawn for water only; whether gas/electric can have local shutoffs is not stated: the screen name and the water screen's local section suggest water only).
- Fields: WHAT DOES IT CONTROL * (text; quick chips Bathroom, Toilet, Kitchen sink, Washer, Water heater, Irrigation, Outdoor spigot, which set the field); WHERE IS IT * (textarea, "e.g. Behind the toilet, low on the wall"); HANDLE: Oval knob / Lever / Wheel (default Oval knob; differs from the main form's Lever / Ball valve); WHICH WAY TO TURN IT: Clockwise / Counterclockwise, help `RIGHTY-TIGHTY · LEVERS GO CROSSWISE TO THE PIPE`; ANYTHING ELSE (textarea "e.g. Sticks a little — turn firmly"); PHOTO: two tiles "WHERE IT IS" and "CLOSE-UP OF THE VALVE"; footer offline note.
- Maps to a child of the water shutoff: name, location, handle, turn, notes, photos. No table/column exists for this (see gaps).

### 4.3a EmergencyContacts (2.33) `EmergencyContacts.dc.html`
- Back "‹ Emergency"; "+ Add" (cobalt outline pill) -> AddContact. Eyebrow `EMERGENCY · WORKS OFFLINE`, H1 "Who to call".
- Search field "Search names or trades" (searches name + meta text; 300 ms debounce per CLAUDE.md).
- Filter chips (scroll): `All 6` (count dynamic), Pinned, Plumber, Electrician, HVAC, Utilities, Insurance, Contractors (HTML filter keys: plumber, electric, hvac, utility, insurance, contractor).
- Sections: `PINNED · SHOWN ON THE EMERGENCY PAGE` (avatar filled coral with white initials: pinned = coral avatars) and `EVERYONE ELSE` (outline avatars). Rows 64 pt: initials, name, `24/7` pill, meta line, 44 pt cobalt call button.
  - Meta line examples: `PLUMBER · ASK FOR ROB` (person to ask for), `ELECTRICIAN · MON–FRI 7–5` (hours), `HVAC · SERVICES THE FURNACE` (linked system/relationship), `CONTRACTOR · BATH RENOVATION` (linked project), `GAS COMPANY · LEAK LINE`, `INSURANCE · POLICY HO-4471-882`. Source of each is not one column (see gaps).
  - Row targets: only J&R -> `ContactDetail`; Mike's Tile -> `ContractorDetail.dc.html` (Projects screen, 5.18); Statewide Mutual -> `InsuranceList.dc.html`; others `#`.
- No-match: "No one matches. **Add someone**" (link -> AddContact).
- Usage meter card: "6 of 10 contacts on Free" + progress bar + `PREMIUM HAS NO LIMIT · YOU'RE ON THE TRIAL`. (Free limit of 10 contacts: confirm vs Sprint Plan.)
- Empty list (0 contacts), no-property, loading, error: not drawn.

### 4.3b ContactDetail (2.34) `ContactDetail.dc.html`
- Back "‹ Who to call"; "Edit" -> AddContact (the same sheet in edit mode).
- Hero: large coral circle with initials (coral when pinned; not pinned color not drawn), name H1, mono line `PLUMBER · ROB JENKINS` (category + person), `24/7` pill, `PINNED`/`NOT PINNED` pill.
- Action row: Call (cobalt filled, `#`), Text (outline, `#`; sms: / mailto? icon is an envelope but label "Text"), Pin toggle (coral filled "Pinned" when on; outline "Pin" when off; `aria-pressed`).
- NUMBERS card: MAIN (phone_primary), AFTER HOURS (phone_secondary), EMAIL, HOURS ("Office M–F 7–5 · emergencies 24/7" = `available_hours`).
- NOTES card (free text: callout fee, license).
- `WORK AT YOUR HOME · 3` with `$2,954 TOTAL`: rows with title, mono `SEP 8–19, 2026 · PROJECT` / `FEB 2026 · TASK` / `AUG 2025 · REPAIR`, amount, chevron -> ProjectDetail / TaskDetail / `#`. Aggregates across projects, tasks and "repairs" tied to the contact.
- `SHOWS UP ON` chips: Water shutoff -> ShutoffWater, Water heater -> SystemDetail, Bath renovation -> ProjectDetail. Reverse-link list of every place the contact is referenced.
- Red text "Remove contact" (`#`; confirm dialog and Undo not drawn). Shared with Projects: ContractorDetail is a separate Projects screen (5.18); this screen is the generic contact page, per BUILD_ORDER 4.3b "shared with Projects".
- Pin rule from AddContact: "UP TO 3 PINNED" (see below).

### 4.3b AddContact (2.35) `AddContact.dc.html` (sheet over EmergencyContacts; same sheet for Edit)
- Cancel / "Add a contact" / Save (disabled until name + 10-digit phone).
- Cobalt outline button "Pick from my phone's contacts" (no `flutter_contacts` / contacts permission package in pubspec: new dependency + iOS usage string).
- NAME * ("e.g. Ridgeline Electric") -> `name` (also `company_name`? kit has one name field; see gaps).
- PERSON TO ASK FOR (Optional) -> no column (could go to `company_name` inverted, or notes).
- WHAT THEY DO chips: Plumber, Electrician, HVAC, Utility, Insurance, Contractor, Other (default Electrician in demo) -> `category` enum `contact_category` (live enum values not checked; legacy list in `emergency_contact.dart:78`).
- PHONE * (tel keyboard, "(256) 555-0100"; help `LOOKS GOOD` / `NEEDS 10 DIGITS · 9 SO FAR`; US 10-digit rule only) -> `phone_primary`.
- "+ Add an after-hours number" (reveals a second phone) -> `phone_secondary`.
- EMAIL (Optional) -> `email`.
- Switch "Answers 24/7 · SHOWS A 24/7 TAG" -> `is_24x7`.
- Switch "Pin to the Emergency page · UP TO 3 PINNED · 2 USED" (default on) -> `is_favorite`; a cap of 3 (not enforced by schema).
- NOTES (3 rows, "License number, callout fee, gate code…", help `NOTES ARE SAVED ON YOUR PHONE TOO`) -> `notes`.
- Footer `6 OF 10 CONTACTS ON FREE`.
- Not in the form but shown elsewhere: HOURS text (`available_hours`) has no input in AddContact (ContactDetail shows it); drawing says Edit uses the same sheet.

### 4.4a InsuranceList (2.36) `InsuranceList.dc.html`
- Back "‹ Emergency"; "+ Add" -> AddInsurance. Eyebrow `1428 ELM HOLLOW · 3 POLICIES`, H1 "Insurance".
- Two stat tiles: "$2,638 / A YEAR, ALL 3" (sum of annualised premium; the warranty is monthly $54 = $648; $1,680 + $310 + $648 = $2,638) and "8 days / NEXT RENEWAL" (amber outline).
- Renewal nudge card (amber outline, chevron): "Homeowners renews in 8 days" / "Last year it went up 11%. Worth getting one other quote." (needs previous-year premium history; see gaps).
- Policy cards (3 types drawn):
  - Header: icon, kind name, mono `CARRIER · POLICY NO.`, chevron (card `#`: policy detail/edit not drawn).
  - Homeowners: DWELLING $385,000, DEDUCTIBLE "$2,500 · 1% WIND" (second deductible, wind %), PREMIUM "$1,680 / yr", pill `RENEWS OCT 13 · IN 8 DAYS` (amber when within window, grey outline otherwise; card outline amber).
  - Umbrella: COVERAGE $1,000,000, PREMIUM $310 / yr, `RENEWS MAR 2, 2027`.
  - Home warranty: COVERS "HVAC · plumbing · 6 appliances", SERVICE FEE "$100 a visit", PREMIUM "$54 / mo", `RENEWS JUN 30, 2027`.
  - Footer buttons: "Claims line" (call; `#`) and "Policy PDF" (-> `DocDetail.dc.html`, the Documents feature; uses `linked_document_id`).
- `NOT COVERED` dashed card: "Flood" / "Homeowners doesn't cover flooding. Your ZIP is low-risk, so it's usually cheap if you want it." / link "Add a flood policy" -> AddInsurance. Needs a flood-risk-by-ZIP data source (not in schema) and a rule for which gaps to show (Flood only is drawn; Earthquake?).
- 0 policies, loading and error states not drawn (Hub says INSURANCE section row; empty Insurance screen unspecified).

### 4.4a AddInsurance (2.37) `AddInsurance.dc.html` (sheet)
- Cancel / "Add a policy" / Save (disabled until Company, Policy number and a valid MM / DD / YYYY renewal date).
- Scan block at top (coral outline when empty, lime outline "Filled in from your scan" once scanned): "Scan the declarations page / We'll fill in the company, policy number, dates and amounts." with `★ PREMIUM` tag; after scan sets type=flood and fills fields; sub "Check each field — tap any to fix it." No Edge Function exists for this (functions: generate-item-tasks, generate-maintenance-tasks, scan-label, schedule-next-task).
- KIND OF POLICY chips: Homeowners, Flood, Umbrella, Home warranty, Earthquake, Other -> `policy_type` (migration CHECK allows homeowners, flood, earthquake, umbrella, home_warranty; "Other" is not allowed).
- COMPANY * -> `carrier`. POLICY NUMBER * ("On your declarations page") -> `policy_number` (nullable in DB).
- COVERAGE ($) -> `coverage_amount`; DEDUCTIBLE ($) -> `deductible`.
- PREMIUM ($) + PAID chips Yearly / Monthly -> `premium_annual` (monthly needs a frequency column or converting x12; list shows "$54 / mo" so frequency must be stored).
- RENEWS ON * (text MM / DD / YYYY; help `WE'LL REMIND YOU TO SHOP AROUND BEFORE THIS DATE` / `REMINDER SET FOR 30 DAYS BEFORE` / `USE MM / DD / YYYY`) -> `expiration_date`.
- CLAIMS PHONE ("Shows a call button in Emergency") -> `claims_phone`. AGENT / AGENT PHONE (Optional) -> `agent_name`, `agent_phone`.
- REMIND ME BEFORE IT RENEWS chips: 60 days, 30 days (default), 2 weeks -> no column; implies a scheduled notification / maintenance task.
- Not in the form but shown in the list: dwelling value (`coverage_amount`), wind deductible %, covers text, service fee, Policy PDF attach (the list has a "Policy PDF" button but the form has no way to attach one), effective date.

---

## 2. Shared between screens

- **Water, Gas, Electrical detail** share a skeleton: back/Edit bar, eyebrow + READY pill, H1, WHERE paragraph + photo tile, numbered HOW list, call card(s), offline footer. Water and Gas additionally share DETAILS (key/value) and a close-up tile; Electrical replaces DETAILS with the breaker map and uses a 2nd call card.
- **ShutoffSetup** serves all 3 types (gas drawn), **ShutoffLocal** is water-only. Different handle choices: main = Lever/Ball valve; local = Oval knob/Lever/Wheel.
- **Call row/card** patterns: (a) 44 pt cobalt-outline round button inside a list row (Hub, Contacts), (b) full-width blue outlined card with filled cobalt phone circle (Water, Gas, Electric), (c) coral "Call 911" card (Hub, Empty) and white button inside the gas alert, (d) filled Call button (ContactDetail), (e) "Claims line" text button (InsuranceList).
- **Pinned contacts** feed: Hub "Who to call", Water "Call J&R Plumbing (your pinned plumber)", Electric "Call Ridgeline Electric (your pinned electrician)". Rule for choosing which pinned contact appears on a shutoff (by category plumber / electrician) is implied, not stated.
- **ContactDetail + AddContact** are the generic contact screens; Projects' ContractorDetail/ProjectContractors (5.17/5.18) read the same pool (BUILD_ORDER 4.3b, 5.5a). Legacy callers into emergency (section 5e).
- **Offline footer + "WORKS OFFLINE"** strings are on 9 of 12 screens (all except AddContact (has "NOTES ARE SAVED ON YOUR PHONE TOO"), InsuranceList, AddInsurance).
- Sheets share: header grid, disabled Save, scrim, 36x4 grabber.

---

## 3. (a) Kit-vs-schema gaps

Live columns as given: utility_shutoffs, shutoff_photos, emergency_contacts. insurance_info per migration (re-verify).

| # | Kit needs | Schema | Impact |
|---|---|---|---|
| G1 | HOW steps (numbered, free text per shutoff; Water/Gas/Electric) | none; `special_instructions` is one text, `tools_required` jsonb | Either generate steps from fields (valve/turn/tools) or store steps; kit steps contain unique prose ("yellow-handled", "open the laundry faucet"), not derivable. Likely: steps = `special_instructions` split by line, or a new `steps jsonb`. |
| G2 | Local shutoffs (name, where, handle type, turn, notes, 2 photos), count `+3 LOCAL` | none (utility_shutoffs is one row per type; no parent id) | New table or `parent_shutoff_id` + `label` + handle values. Migration needs approval. |
| G3 | LAST TESTED / LAST CHECKED date | no column (`updated_at` exists but is not "tested") | New column `last_verified_at` or reuse `updated_at`. |
| G4 | USES GAS (Furnace · water heater · range) | none | Derive from systems/appliances (fuel type) or drop. |
| G5 | Power company phone ("OUTAGES + EMERGENCIES · (256) 555-0170") and name | `gas_company_phone` only for gas | Need `utility_company_name/phone` for water/electrical, or store as a contact (category utility). |
| G6 | Gas company name "Valley Natural Gas" | only phone | as G5. |
| G7 | "READY" status | `is_complete` boolean | OK. Who sets it: "Mark as ready" button; validity = location non-empty. |
| G8 | Photo slots: WIDE SHOT / VALVE CLOSE-UP / panel photo | `photo_type` text default `location`; allowed values unverified | Define `wide` and `closeup` (or keep `location` + new). Electrical panel: "PANEL PHOTO" used for label extraction. |
| G9 | Breaker `area` (Kitchen, Heat & AC, Water, Laundry, Baths, Rooms, Garage, Outside), number, label, amps | `circuit_directory` jsonb, shape unspecified (legacy `circuit_directory_editor.dart`) | Confirm element shape; add `area`. "LABELS FROM YOUR PANEL PHOTO" implies a vision extraction (no Edge Function). |
| G10 | Main breaker "MAIN 200" / "200 A" | `main_breaker_amperage`, `main_breaker_location` | OK. "FLIP DOWN" / "AT THE TOP" copy has no field (derived from location text). |
| G11 | Contact "PERSON TO ASK FOR" | no column (`name`, `company_name` only) | Map kit NAME -> `company_name`? and person -> `name`? The legacy form may already pick one; define. Kit lists "J&R Plumbing" as the primary label and "ROB JENKINS" as the person. |
| G12 | Contact meta lines linked to systems/projects ("SERVICES THE FURNACE", "BATH RENOVATION") | no link table | Derive from Projects contractor links / system service history; else show category + hours only. |
| G13 | ContactDetail WORK AT YOUR HOME (projects, tasks, repairs with $ amounts) and SHOWS UP ON | no link from contacts to tasks/repairs; Projects has contractors table (not inspected) | Cross-feature aggregation; defer or show only what exists (see D9). |
| G14 | Contact Text action | `phone_primary` | sms: URL; fine. |
| G15 | Free limit "6 of 10 contacts" and "up to 3 pinned" | no DB constraint; RevenueCat entitlement | Client check (Premium service); confirm 10/3 vs Sprint Plan. |
| G16 | Insurance: policy kinds "Other" | CHECK excludes it | Drop "Other" chip or alter CHECK (migration). |
| G17 | Insurance premium frequency (Yearly/Monthly) | `premium_annual` only | New `premium_frequency` or convert on save and lose the "/ mo" display. |
| G18 | Insurance wind/second deductible ("1% WIND"), warranty COVERS, SERVICE FEE | none | New nullable text columns or drop from the card. |
| G19 | Renewal reminder (60 / 30 / 14 days) | none | `renewal_reminder_days smallint` + notification scheduling (Notification_Priority doc). |
| G20 | "Last year it went up 11%" | no premium history | Drop, or add history. |
| G21 | "NOT COVERED: Flood ... ZIP low-risk" | none (no flood-risk data) | Static rule (no flood policy => show card) with generic text; ZIP risk claim needs data. |
| G22 | Policy PDF | `linked_document_id` | OK; form needs doc picker (`document_link_picker.dart` exists). |
| G23 | Declarations-page scan (fills 6 fields) | no Edge Function | Premium feature; new function or defer. |
| G24 | Effective date | `effective_date` exists but kit never shows it | keep optional/unused. |
| G25 | Hub "last synced" | n/a | Client cache timestamp (4.5). |
| G26 | Insurance `deleted_at` exists; contacts/shutoffs have no deleted_at; soft delete RPCs per CLAUDE.md | contacts hard delete | "Remove contact" with Undo wants soft delete + RPC (migration) or hard delete with no Undo. |
| G27 | `utility_type` values: 'water','gas','electrical' | kit uses "electric" in chip keys only (HTML), route `:type` | Keep 'electrical'. |

---

## 4. (b) Offline requirement (4.5a)

`BUILD_ORDER.md:246-247`: "feat(emergency): SQLite cache + emergency-hub-sync, photos cached, last-synced stamp". Sprint Plan line ~897: Edge Function `emergency-hub-sync` "returns bundled payload"; API contract 1261 invokes it and 1508 "Called on app open | Bundle all emergency data for offline". The Edge Function does NOT exist (`supabase/functions` has only 4 functions + `_shared`). pubspec has NO SQLite package (only `shared_preferences`, `path_provider`, `connectivity_plus`, `cached_network_image`).

What it implies for the screens:
- All 12 screens (read side) must render from a local cache when offline: Hub, Water/Gas/Electric detail, Contacts list, ContactDetail, InsuranceList. Data = shutoffs (+ local shutoffs) + photos (files on disk, not network), contacts, insurance rows (+ linked policy PDF? "Policy PDF" opens Documents; offline not stated; recommend not cached).
- Hub eyebrow shows "WORKS OFFLINE · SYNCED N MIN AGO" always (not only when offline): needs a persisted `lastSyncedAt`; relative-time copy rule not defined (4 MIN AGO; hours/days not drawn).
- "SAVED ON THIS PHONE · WORKS WITHOUT INTERNET" on the forms implies writes are saved locally first. Kit and Implementation_Notes do not say if EDITS made offline queue and sync later (Notes only say task "Mark done" queues, and Scan/Add task are dimmed offline). Decision D3.
- Offline banner from Notes ("You're offline · Emergency still works · last synced", white bar with amber rule) is on Home, not on Emergency screens.
- Photos: tiles are blueprint placeholders in the kit; real implementation must download full + thumbnail to app documents dir (not `CachedNetworkImage` network-only; it does cache, but private-bucket signed URLs expire, so store files by `file_path` key). Bucket for shutoff photos: not found in migrations by grep (verify; CLAUDE.md says create buckets before upload code).
- `tel:` works offline; Call 911 must never depend on data.
- Sync triggers: app open, after each write, pull-to-refresh, connectivity regained.
- Sprint 3 note (Implementation_Notes) puts the gate "emergency still works" on Home, so Hub must open with no property fetch: needs cached `propertyId`/address.

---

## 5. (c) Not defined by the kit

- Skeleton, error-with-retry and offline variants for every one of the 12 screens (CLAUDE.md requires skeleton/error/empty/pull-to-refresh). Legacy skeletons exist: `emergency_hub_skeleton.dart`, `shutoff_detail_skeleton.dart`, `contacts_list_skeleton.dart`, `insurance_list_skeleton.dart`.
- Empty states: Hub fully-empty (EmergencyEmpty covers it), partial (e.g. 1 of 5, only the CTA text for water drawn), Contacts with 0 contacts, ContactDetail without email/notes/work, Insurance with 0 policies, Electric with no breaker map, Water with 0 local shutoffs, photo slots empty (a blueprint grid is shown as the placeholder).
- Edit variants of ShutoffSetup (title/Save label when editing an existing ready shutoff), Water/Electric Setup titles, unsaved-changes confirm on Cancel.
- Detail/edit of a local shutoff (rows have `#`), policy detail/edit (card `#`, route `insurance/edit/:policyId` exists in legacy), delete flows for contact/policy/shutoff and Undo.
- Photo capture UI (camera vs library sheet), upload progress, permission-denied, replace/remove.
- Error states: invalid phone beyond the 10-digit rule (international numbers rejected), invalid date message exists, duplicate contact, limit reached (10th contact, 4th pin) -> upsell sheet not drawn.
- What "READY" requires for gas/electrical (electrical form not drawn).
- Pick-from-phone-contacts permission flow.
- Text action target (sms vs message app), long-press behaviors (none specified for Emergency).
- Hub state when offline AND never synced.
- Hub order for 3 shutoff rows and what happens when electrical is not set up (dashed row copy for water/electrical not drawn; only gas "Usually at the meter outside" / "Set it up · 2 min"). Needed strings: water, electrical not-set-up location hint lines.
- Home tab entry points (quick action, banner "emergency setup") are Sprint 6.
- Golden/PNG discrepancy check: Hub PNG matches HTML. In the ShutoffSetup PNG the back label reads "Home" behind the sheet (it is the Hub's), fine. The AddContact PNG is cropped (shows to the "Answers 24/7" row only).

---

## 6. (d) Decisions for the user (recommended default first)

| # | Decision | Recommended default |
|---|---|---|
| D1 | Local shutoffs storage (G2) | New table `shutoff_local` (shutoff_id FK, label, location, handle_type, turn_direction, notes) + reuse `shutoff_photos` via nullable `local_id` or `photo_type`; additive migration with rollback and SQL test. Needs Caleb's OK. |
| D2 | HOW steps (G1) | Add `steps jsonb` (array of strings) generated client-side from valve/turn/tools/location as a default, editable in Setup as "Steps" later; for this sprint show steps = generated lines + `special_instructions`. Avoid inventing prose. |
| D3 | Offline writes | Read-only offline cache for 4.5a (writes require a connection; a clear snackbar offline); queue writes in a later sprint. Cheaper, avoids conflict logic. Forms still say "SAVED ON THIS PHONE" only after the sync; consider changing the footer copy only with approval (kit copy is exact). |
| D4 | SQLite package | `drift` + `sqlite3_flutter_libs` (typed, codegen already used) or `sqflite`; recommend `drift`. New dependency needs OK. |
| D5 | `emergency-hub-sync` Edge Function | Create it (single bundled payload: property, shutoffs, local, photo paths + signed URLs, contacts, insurance, `synced_at`), per the API contract; verify token with `auth.getUser`. Alternative: client assembles from existing queries (slower, skip function). Recommend the function as specified. |
| D6 | Shutoff-screen call cards | Tapping dials (`tel:`) the pinned contact for the category (plumber/electrician) as the label says; not the kit's `ContactDetail` href. Long-press or secondary link for detail is not required. If no pinned plumber: hide card. |
| D7 | Power company & gas company phone (G5/G6) | Store as a `utility` category contact tagged to the shutoff; gas keeps `gas_company_phone` for the call card name from contact; add `utility_company_name` only if wanted. Simplest: add `company_name`, `company_phone` columns to `utility_shutoffs` (migration). |
| D8 | Insurance extra fields (G16-G19) | Migration adding `premium_frequency`, `renewal_reminder_days`, `wind_deductible_pct`/`details jsonb`; drop "Other" chip; hide flood-risk text claim (show "Homeowners doesn't cover flooding" without the ZIP statement); drop "Last year it went up 11%". Present all as one migration for approval. |
| D9 | ContactDetail "WORK AT YOUR HOME" and "SHOWS UP ON" | Implement with what exists (Projects contractors join, shutoff references by category) and hide the sections when empty; revisit after Sprint 5. |
| D10 | Contact name model (G11) | kit NAME -> `company_name`, PERSON TO ASK FOR -> `name`? Risky: legacy code may use `name` as title. Recommend: title = `company_name ?? name`; person stored in `name` only when company present. Confirm with legacy `contact_form_screen.dart`. |
| D11 | Free limits | 10 contacts, 3 pins, enforced client side from RevenueCat entitlements; paywall sheet reuses `UpgradeSheet`. Verify numbers against Sprint Plan. |
| D12 | Insurance scan (G23) | Defer: show the scan block disabled/"Premium" tag only if Premium, behind a `// note:`, stub per CLAUDE.md `throw UnimplementedError`, list in FOLLOW_UPS. |
| D13 | Breaker map labels from photo | Manual entry/edit via existing `circuit_directory_editor.dart` logic restyled; no OCR this sprint. Add `area` per breaker with an area picker. |
| D14 | Pick from phone's contacts | Add `flutter_contacts` (permission) in Track C, or defer. Recommend include (kit draws it). |
| D15 | Route names | Keep existing `/emergency/...` paths; add `/emergency/shutoffs/:type/local/add`, `/emergency/contacts/:id`, `/emergency/contacts/:id/edit`, `/emergency/shutoffs/:type/edit`. Router changes need Caleb's OK. |
| D16 | Photo bucket | Verify/create `shutoff-photos` private bucket + RLS before upload code. |

---

## 7. (e) Legacy files under `apps/keystona/lib/features/emergency` (7,400 lines incl. generated)

| File | Lines | Replaced by |
|---|---|---|
| screens/emergency_hub_screen.dart | 422 | EmergencyHub + EmergencyEmpty |
| widgets/emergency_hub_skeleton.dart | 243 | new Hub skeleton |
| widgets/contacts_section.dart | 203 | Hub "WHO TO CALL" block |
| widgets/insurance_section.dart | 210 | Hub "INSURANCE" block |
| screens/shutoff_detail_screen.dart | 840 | ShutoffWater/Gas/Electric detail AND ShutoffSetup (form + detail are in one file today) |
| widgets/shutoff_detail_skeleton.dart | 160 | new detail skeleton |
| widgets/circuit_directory_editor.dart | 375 | breaker map (ShutoffElectric) + editor in Setup |
| screens/contacts_list_screen.dart | 266 | EmergencyContacts |
| widgets/contact_card.dart | 211 | contact row (Hub + Contacts) |
| widgets/contacts_list_skeleton.dart | 100 | new |
| widgets/contacts_empty_state.dart | 80 | no-match / empty |
| screens/contact_form_screen.dart | 520 | AddContact (+ edit) |
| screens/insurance_list_screen.dart | 162 | InsuranceList |
| widgets/insurance_policy_card.dart | 308 | InsuranceList card |
| widgets/insurance_list_skeleton.dart | 127 | new |
| widgets/insurance_empty_state.dart | 68 | new empty |
| screens/insurance_form_screen.dart | 784 | AddInsurance |
| widgets/document_link_picker.dart | 206 | KEEP (shared; "Policy PDF" attach). Used by `home_profile/screens/appliance_form_screen.dart:294` via `showDocumentLinkPicker`. |
| providers/emergency_hub_provider.dart | 369 | split; keep API (see below) |
| providers/contacts_list_provider.dart | 86 | contacts list |
| models/emergency_contact.dart, insurance_policy.dart, utility_shutoff.dart, emergency_hub_overview.dart | 102, 70, 58, 35 | extend (+ .freezed/.g generated) |

Callers into emergency from other features (do not break):
- `lib/features/projects/widgets/contractor_form_sheet.dart:79-108`: `EmergencyContact` type + `getContactsForPicker()` (`emergency_hub_provider.dart:194`).
- `lib/features/maintenance/providers/task_repositories_provider.dart:23`: `getContactsForPicker()`.
- `lib/features/home_profile/screens/appliance_form_screen.dart:294`: `showDocumentLinkPicker(context)`.
- Router `lib/core/router/app_router.dart:28-35,133-139,551-600+`: routes `emergency`, `shutoffs/:type`, `contacts`, `contacts/add` (name `contact-add`, `extra` = EmergencyContact for edit, fullscreenDialog), `insurance`, `insurance/add` (name `insurance-add`), `insurance/edit/:policyId`. Home tab entry points are Sprint 6 (grep `AppRoutes.emergency` outside the feature found none besides the router; re-verify).
- Provider API in `EmergencyHubNotifier` (lines 34-262): getShutoff, saveShutoff, addContact, updateContact, deleteContact, getContactsForPicker, addInsurance, updateInsurance, deleteInsurance; fetch overview at 276. The repository-interface rule (CLAUDE.md) is not yet met: data access sits in the notifier.

---

## 8. (f) Proposed 3-track split (disjoint file sets)

Pre-work (before tracks, needs approval): migrations from D1/D3/D7/D8 (shutoff local table, steps/last_verified/company phone, insurance columns), `emergency-hub-sync` function, packages (drift, flutter_contacts), router entries, shutoff-photos bucket check. Each track adds tokens only in its own new `aurora_*.dart`.

**Track A: Hub + shutoffs (4.1a, 4.2a-d)**
- Owns: `screens/emergency_hub_screen.dart`, `shutoff_detail_screen.dart` (split into `emergency_hub_screen`, `emergency_empty_view`, `shutoff_detail_screen`, `shutoff_setup_sheet`, `shutoff_local_sheet`, `breaker_map.dart`), hub/shutoff skeletons, `circuit_directory_editor.dart`, `contacts_section.dart`, `insurance_section.dart`, `models/utility_shutoff.dart`, `emergency_hub_overview.dart`, `providers/emergency_hub_provider.dart` (shutoff + overview parts), shutoff photo handling.
- Contracts consumed: `PinnedContacts.forCategory(String)` (Track B), `ReadinessProvider` count rules.

**Track B: Contacts (4.3a-b)**
- Owns: `contacts_list_screen.dart`, `contact_form_screen.dart` (AddContact + Edit), new `contact_detail_screen.dart`, `contact_card.dart`, contacts skeleton/empty, `models/emergency_contact.dart`, `providers/contacts_list_provider.dart`, `callContact(String phone)` helper (shared `tel:` launcher).
- Contract with Projects (do not break): `getContactsForPicker()` signature `Future<List<EmergencyContact>>`, `EmergencyContact` fields; keep file path/name for the picker.
- Exposes: `pinnedContactsProvider` (list), `pinnedContactForCategory(category)`; the `tel:` launcher; free-limit check (10 contacts / 3 pins).

**Track C: Insurance + offline (4.4a, 4.5a)**
- Owns: `insurance_list_screen.dart`, `insurance_form_screen.dart`, `insurance_policy_card.dart`, insurance skeleton/empty, `models/insurance_policy.dart`, `document_link_picker.dart` (keep signature), plus the new offline layer under `lib/features/emergency/services/` and `repositories/` (SQLite/drift schema, `emergency_cache_repository`, sync service, photo cache, `lastSyncedAtProvider`), and the `supabase/functions/emergency-hub-sync` function + SQL test.
- Contract to A and B: abstract `EmergencyRepository` (read from cache first, then remote; `Stream`/`Future` of overview, shutoffs, contacts, policies) and `lastSyncedAtProvider`; A and B call repository methods rather than Supabase directly (this fixes the repository-interface rule).
- Because the cache must wrap A and B's data, sequence C's repository interface first (signatures in the briefs), then A and B code against it; C lands the SQLite implementation last. Router file is touched once by integration, not by tracks.

Shared fixed paths (suggested): `lib/features/emergency/repositories/emergency_repository.dart`, `providers/emergency_repository_provider.dart`, `services/phone_launcher.dart`, `services/readiness_service.dart` (pure `abstract final class`, counts of 5).

Verification after merge: analyze, full test, `tool/check_hardcoded.sh lib/features/emergency`, `tool/check_state_leaks.sh`, duplicate router paths grep, file sizes (legacy `shutoff_detail_screen.dart` 840 and `insurance_form_screen.dart` 784 should shrink), and SQL tests for new migrations; run advisors after applying.
