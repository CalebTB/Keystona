# Sprint 5 (Projects) pre-flight

Read-only research, 2026-10-24. Sources: BUILD_ORDER Sprint 5 (lines 255-313), all 19 Sprint 5 `design/source/*.dc.html` (read in full, stripped to copy, hrefs and script logic), the PNGs in `design/screens/s05-projects/` (viewed: 01 ProjectsMany, 02 ProjectsEmpty, 03 NewProject, 04 ProjectDetail, 05 ProjectDone, 08 BudgetTimeline, 13 ProjectPhotos; the other 12 were read from their HTML, whose structure the PNGs follow), Implementation_Notes, the legacy `lib/features/projects`, and the LIVE schema (information_schema, pg_constraint, pg_policies, storage.buckets queried 2026-10-24 through the Supabase MCP; read-only).

Which Sprint 5 files are NOT Sprint 5 work:
- `ProjectStatus.dc.html` (5.4) is Sprint 0 (`0.4b`, StatusBadge + status color map). Already implemented in `lib/core/widgets/status_badge.dart`. Gives the thresholds used everywhere here: budget bar cobalt under 80%, amber 80-100% (text shows what is LEFT), coral over (text "$620 OVER"), lime/olive for "finished under" ("SAVED $220"); phase: on track, slipping = 1-7 days past the phase end date, behind = 8+ days past (pushes the finish date), complete.
- `ProjectShare.dc.html` (5.24) is Sprint 9 (`9.1e`). `ReportProjects.dc.html` (6.15) is Sprint 9 (`9.1b`). ProjectDone's "Share" link just needs a stub route until then.
- `BudgetJars`, `BudgetReceipt`, `BudgetSquares` are retired budget options (Implementation_Notes "Budget": final design is 5.9 + 5.10). Do not build.
- `PairBadges.dc.html` is a design-options board; Option B ("Neutral -> win, with day count": BEFORE is a quiet outline pill with a hollow dot, AFTER is a lime pill with a check, both carry "DAY n") is already applied in the screens. Reference only.

**Kit-wide facts**
- All 19 are static mocks; every name, amount and date is demo data (Primary bath renovation $14,500, Basement finishing $18,000, Fence replacement, Mike's Tile & Bath, J&R Plumbing, Ridgeline ...). The "today" in the mocks is Oct 5, 2026.
- Photos are drawn as blueprint-grid placeholder tiles (cobalt hairlines on white). Real photos replace them; when a project has no cover, ProjectDetail shows the grid with a "+ PHOTO" pill and ProjectsMany shows the grid thumbnail.
- The tab bar is drawn on ProjectsMany, ProjectsEmpty, ProjectDetail, PhasesEditor, BudgetTimeline (both frames), ProjectContractors, ContractorDetail, ProjectPhotos, ProjectNotes, ProjectDocs, ProjectDone, BudgetScale (receipt frames) with Projects active (coral). Sheets (NewProject, PhaseEdit, AddExpense, PairMaker, PairAlign, LinkDocs) are drawn full-bleed with `Cancel | title | Save` header grids. PhaseEdit/AddExpense/NewProject headers: Cancel, "Edit phase." / "New expense." / "New project", Save pill (cobalt, disabled grey until valid).
- Back link text: parent screen name ("Projects", "Bath renovation", "Budget", "Contractors", "Photos").
- One coral surface: ProjectsMany = the cross-project Next step card (coral outline); ProjectDetail = Next step card (coral outline, coral hollow circle); BudgetTimeline = the "Fixtures is $620 over" cover card (coral outline). Done banners are solid lime with olive text (the "win").
- Copy uses the plain phrases "not paid yet", "left", "over", "behind", "slipping". Words always accompany color.
- No `href` is `tel:`/`mailto:`/`sms:` anywhere (Call, Text, Email, "Call Ridgeline Fence" are `#`): must be `url_launcher`.

---

## 1. Per screen

### 5.1 ProjectsMany (5.1) `ProjectsMany.dc.html`, tab root
- Header: eyebrow `2026 · $25,220 SPENT ON PROJECTS` (sum for the calendar year), H1 "Projects", sub `4 in progress · 1 behind · 1 slipping` (counts of in-progress projects by schedule status). 44 pt circular `+` button -> NewProject.
- Search field (44 pt, tap target, placeholder "Search projects, receipts, contractors"; HTML comment: "Search shows up once there are enough projects to need it"; href `#`; results screen not drawn; threshold not stated).
- NEXT STEP card, eyebrow `NEXT STEP · FENCE REPLACEMENT`: coral-outline card: title "Reschedule the fence crew", body "They missed the Sep 25 start. Every week it slips pushes the finish past Oct 31.", cobalt filled button "Call Ridgeline Fence" (dial the contractor), outline "Snooze", divider, row "3 more steps across your projects" + chevron (target not drawn). Exactly one next step (the most urgent across all projects).
- IN PROGRESS · 4 with a right-aligned sort control "Needs a look first v" (other sort options not drawn). Compact cards, 88-96 pt: cover thumbnail, name, mono line `CONTRACTOR · TARGET OCT 31` / `DIY · TARGET OCT 18` / `CONTRACTOR + DIY · TARGET NOV 6` (work_type + planned end), chevron; row 2: `PHASE 1/4` + segmented phase bar (done olive, current cobalt/coral/amber part-fill, rest outline) + status text right (`9 DAYS BEHIND` coral, `3 DAYS BEHIND` amber, `ON TRACK` cobalt); row 3: `$1,100` + budget bar + `OF $5,400` | `$160 LEFT` (amber text) | `OF $1,000` | coral outline pill `FIXTURES OVER` (a category over budget).
  - Colors per card follow ProjectStatus: Fence "9 DAYS BEHIND" coral (8+ = behind), Kitchen backsplash "3 DAYS BEHIND" amber (the header says 1 behind, 1 slipping, so 3 days = slipping, coral label in the PNG is for 9).
  - Only Primary bath renovation links (`ProjectDetail`); others `#`.
- LATER · 3: quiet 64 pt rows: name + mono meta + status pill (outline, grey): `ON HOLD` (`PAUSED SINCE AUG 12 · $3,900 SPENT`), `PLANNING` (`APR 2027 · DIY · $9,000`, `2028 · CONTRACTOR · $18,000`).
- Footer row: lime check + "6 projects completed this year" + `$9,250` + chevron -> `ProjectDone` (a sample finished project; the list of finished projects is NOT drawn).
- States: not drawn: loading, error, offline, search results, 1 project, all-finished, over free limit (kit shows 7 live projects, so it is drawn as a Premium/trial account; the empty screen says the Free plan includes 2).

### 5.3 ProjectsEmpty (5.3) `ProjectsEmpty.dc.html`
- Eyebrow `NO PROJECTS YET`, H1 "Projects" (no + button). Ghosted EXAMPLE card (dashed, 40% opacity): grid tile with pill `EXAMPLE`, "Kitchen refresh", `IN PROGRESS · TARGET DEC 12`, "Phase 2 of 4 · Cabinets", 4-segment bar, "$3,200 of $5,000" + bar.
- H2 "Plan your first project", body "Keep the budget, phases, receipts and before & after photos for any project in one place — and on your home's record when you're done."
- Cobalt pill "+ New project" (-> NewProject; href `#`).
- `OR START FROM A TYPE · PHASES INCLUDED`: 2x3 grid of 52 pt outline tiles with icon: Bathroom, Kitchen, Deck, Roof, Flooring, Paint. Target: NewProject prefilled with that type + its phase template (`project_phase_templates`, 20 rows: bathroom_remodel, deck_build, general_renovation, ... verified by count only; check which of kitchen_remodel, roofing, flooring, painting have templates before wiring the tiles).
- Footer `FREE PLAN INCLUDES 2 PROJECTS` (copy exact).
- Not drawn: the empty screen when the user has only finished projects (ProjectsMany with no in-progress; "6 completed" row only), loading/error.

### 5.21 NewProject (5.21) `NewProject.dc.html` (sheet over ProjectsMany)
- Header `Cancel | New project | Save` (Save -> ProjectDetail of the new project; disabled grey when NAME empty).
- Top row: 4:3-ish cover tile with pill `COVER PHOTO` (blueprint placeholder) + dashed 120 pt tile with camera icon `BEFORE PHOTO`. Camera/library choice, replace/remove not drawn. "Before photo" implies a photo with `photo_type = before` (also sets the cover? undefined).
- NAME * (default demo "Hall bath refresh").
- WHAT KIND chips: Renovation, Repair, Upgrade, Outdoor, Other (5 kit kinds, NOT the 13 `project_type` values); selecting a kind changes the phase template list and the phase help line `A RENOVATION TEMPLATE · BUDGET SPLIT IS A GUESS FROM SIMILAR PROJECTS`.
- WHO'S DOING IT chips: Me (DIY), A contractor, Both -> `work_type` diy / contractor / mixed (default Both).
- START / TARGET FINISH: two date fields (kit prints "11 / 02" "12 / 11" with no year; native date pickers) + derived label `6 WEEKS` under the finish field. -> planned_start_date / planned_end_date.
- BUDGET: TOTAL ($ field, "$6,500") + CUSHION chips None / 10% / 15% (default 10%). Help `$650 SET ASIDE FOR SURPRISES · $5,850 TO PLAN WITH`, or `A ROUGH NUMBER IS FINE` when empty.
- START WITH THESE PHASES · EDIT ANY TIME: numbered read-only list with a $ per phase (split = guess: reno: Demo & prep 12%, Rough-in 20%, Tile & fixtures 40%, Paint & trim 13%, Final walkthrough 15% of the plan amount (budget minus cushion); repair: Get quotes, Fix it, Check it works; upgrade: Pick it out, Install, Clean up; outdoor: Plan & permit, Ground work, Build, Finish; other: Plan, Do it, Wrap up). Rounded to $10.
- LINK IT TO: selected chip "Hall bath" + dashed chip "+ A system or appliance" (picker not drawn; no FK in schema).
- Not drawn: validation (end before start, budget non-numeric), failed save, the free-limit upsell (legacy shows `UpgradeSheet`, trigger `project_limit`), draft discard on Cancel.

### 5.2 ProjectDetail (5.2) `ProjectDetail.dc.html`
- Top bar "‹ Projects", "Edit" (`#` -> NewProject in edit mode; not drawn separately).
- Eyebrow `IN PROGRESS · STARTED AUG 31` (status + actual_start_date), H1 name, mono `CONTRACTOR + DIY · TARGET NOV 6 · ON TRACK`.
- Cover tile (grid until a photo exists, "+ PHOTO" pill bottom-right opens the add-photo flow; becomes the cover).
- Summary card: "Phase 3 of 5 · Tile & fixtures" + right `ENDS OCT 23`; 5-segment phase bar; divider; "$8,420 of $14,500" + coral outline chip `FIXTURES $620 OVER`; budget bar; `$6,080 LEFT · $520 NOT PAID YET`.
- NEXT STEP card (coral outline): hollow coral circle (tap marks done: strikethrough, lime check, chip `DONE`), "Choose grout color", mono `DECISION · YOUR TILER NEEDS IT`, chip `12 DAYS`. a11y label "Mark done: ...". Source of next steps undefined (see gap G3).
- Segmented control (36 pt): `Phases · 5` | `Budget` | `Photos · 24` (one panel, three views):
  - Phases: list card of 5 rows, 64 pt: 24 pt mark (done olive filled check / current cobalt ring with dot / future grey ring), name (done is grey), mono `AUG 31 – SEP 5 · $1,200` / `SEP 28 – OCT 23 · $4,580 SO FAR` / `OCT 26 – NOV 2 · DIY` / `NOV 6 · WITH CONTRACTOR`, right `DONE` / `NOW` (cobalt) / first date. Then outline pill "Manage phases" -> PhasesEditor. The meta's last part is: money spent (done), SO FAR (current), `DIY` or `WITH CONTRACTOR` (future; derived from the contractors on that phase: needs a phase<->contractor link, see G9).
  - Budget: 5 category rows (name, bar, `$4,200 OF $7,000` mono, `$1,620 OF $1,000` coral `$620 OVER`; amber when 80%+ shows `· $120 LEFT`), link "Open the full budget" -> BudgetTimeline.
  - Photos: mosaic of 6 tiles with captions (`BEFORE`, `DEMO · DAY 3`, `DEMO · DAY 5`, `PLUMBING`, `TILE · DAY 2`, `TILE · TODAY`), "See all 24 photos" -> ProjectPhotos, "Before & after" tile -> PhotoCompare.
  - PNG shows the Phases tab selected.
- MORE: three rows with icon tile + title + mono summary + chevron: Contractors `2 · MIKE'S TILE & BATH, J&R PLUMBING` -> ProjectContractors; Notes `8 · "TILE DELIVERED, 2 BOXES SHORT" · OCT 1` (newest/pinned note) -> ProjectNotes; Documents `6 · 5 RECEIPTS, 1 PERMIT` -> ProjectDocs.
- Not drawn: planning / on hold / completed variants of this screen (Done is its own screen), overflow (Delete / archive / put on hold / mark finished: the only entry is "Edit"), no phases yet, over-budget total, loading/error.

### 5.22 ProjectDone (5.22) `ProjectDone.dc.html`
- Bar: "‹ Projects", "Share" (share icon; -> ProjectShare, Sprint 9; stub for now).
- Eyebrow `FINISHED MAY 24, 2026 · TOOK 5 WEEKS`, H1 "Guest bath refresh".
- Solid-lime banner with olive trophy circle: "Done — and $260 under budget" / "Saved to your home's record and History Report." (the second sentence assumes the project is included in the Home History Report; Sprint 9 decides).
- Segmented tabs: `Photos · 31` (selected, shown), `Budget` -> BudgetTimeline, `Phases` -> PhasesEditor, `Notes` -> ProjectNotes (these three are navigation links, not panels).
- Before/after tile pair (BEFORE · DAY 1 pill, AFTER · DAY 35 lime pill with check, "DRAG TO COMPARE ›") -> PhotoCompare.
- 3 stat cards: `$2,240` OF $2,500 (olive), `5 wks` PLANNED 4 (amber), `3 of 3` PHASES.
- WHERE THE MONEY WENT + "Full budget" link: top 3 categories with bars (Tile $1,380 / $1,500; Tools & supplies $380 / $500; Electrician (outlets) $480 / $500, amber = 80%+). NOTE: these are item-or-category groupings with names that are not the enum labels ("Electrician (outlets)"): they look like top spending LINES, not categories.
- WHO WORKED ON IT: Ridgeline Electric (initials RE, `MOVED 2 OUTLETS · $480`, 5 gold stars = rating) and "You + Alex" (cobalt filled avatar C, `TILE AND GROUT · ABOUT 22 HOURS`: DIY helpers and hours; no schema).
- NEXT TIME: free-text reflection card ("Order 15% extra tile ..."). "Next time" notes are never included in the History Report (Implementation_Notes).
- LEFT BEHIND · 2: "Re-seal the grout" `NEW REMINDER · EVERY YEAR · NEXT MAY 2027` -> TaskDetail (a maintenance task created from the project); "Tile receipt + leftover count" `IN DOCS · 2 BOXES IN THE GARAGE FOR REPAIRS` -> ProjectDocs.
- Not drawn: the moment of finishing (who/what sets status completed, a "Finish project" confirmation, a celebration), over-budget finished variant ("$X over budget", amber/coral), a finished project with no photos.

### 5.5 PhasesEditor (5.5) `PhasesEditor.dc.html`
- Bar: "‹ Bath renovation" and a right button whose label toggles (`{{reorderLabel}}`: "Reorder" / "Done"); eyebrow PRIMARY BATH RENOVATION; H1 "Phases".
- Summary card: `{{sumTitle}}` (e.g. "3 of 5 done"), `{{sumRange}}` (date range), `{{planText}}` + `{{planChip}}` (plan status chip). Redraws when phases change.
- Helper text "Drag the handle to move a phase. Dates stay with the phase." (only in reorder mode).
- List of phase rows (64 pt, 16 radius group): number `01` (or `SKIP`), name, mono dates `AUG 31 – SEP 5 · 6 DAYS` / `NOT SCHEDULED YET`, money line `$1,200 · on budget` (done, olive) / `$2,640 · $160 under` / `$4,580 of $6,000` / `$600 planned` + thin bar (olive done, cobalt, amber at 80%, coral over), chevron expands inline.
  - Reorder mode: 44 pt drag handle per row, drag with pointer, keyboard up/down; drag lifts the row (shadow + cobalt ring).
  - Expanded row: Status segmented control Planned | Active | Done | Skip; conflict card (amber outline) "{Tile & fixtures} is still active. Mark it done?" with "Mark it done" / "Keep both active" when a second phase is set Active; the phase's note text; buttons "Edit details" (-> PhaseEdit) and red "Delete".
- Clash note (amber outline, calendar icon) when two phases overlap, `{{clash}}`.
- Add: dashed field "Add a phase" (60 chars max) + "Add" pill when typed; chips under `OFTEN IN A BATH REMODEL` (template names not yet in the list); footer `NEW PHASES START AS SCHEDULED · OPEN ONE TO SET DATES AND BUDGET`.
- Delete shows a dark snackbar `{undoText}` + `ITS BUDGET ITEMS STAY ON THE PROJECT` + "Undo" (5 s). Needs a restore: see gaps.
- Note the "note" text under each expanded phase is phase.description.

### 5.6 PhaseEdit (5.6) `PhaseEdit.dc.html` (sheet)
- `Cancel | Edit phase. | Save phase`. Fields: PHASE NAME *; WHAT HAPPENS (textarea -> description); SCHEDULE STARTS/ENDS (date inputs) with live help: `26 DAYS · PAINT & TRIM STARTS OCT 26`, amber `... RUNS INTO PAINT & TRIM (STARTS OCT 26)`, coral `ENDS BEFORE IT STARTS — PICK A LATER END DATE` (Save disabled); BUDGET `SET ASIDE FOR THIS PHASE` ($ field) with bar, "$4,580 spent", `$1,420 LEFT IN THIS PHASE · 76% USED` or coral `$X OVER — RAISE IT OR MOVE MONEY FROM CONTINGENCY`; STATUS 44 pt radios Planned / Active / Done / Skip where illegal moves are dashed and disabled (map: active -> active, done, skipped; scheduled -> scheduled, active, skipped; done -> done, active; skipped -> skipped, scheduled) with help `MARKS IT FINISHED · PAINT & TRIM BECOMES THE NEXT PHASE`, `STAYS IN THE LIST, CROSSED OUT · LEAVES THE PROGRESS BAR`, `PLANNED IS OFF — WORK ON THIS PHASE HAS STARTED`.
- Red "Delete this phase" + `BUDGET ITEMS AND NOTES STAY ON THE PROJECT` (FK is ON DELETE SET NULL, matches).
- Phase status enum in DB is `planning, in_progress, on_hold, completed, cancelled` (same as project_status). Kit maps Planned = planning, Active = in_progress, Done = completed, Skip = cancelled. `on_hold` unused by the kit.

### 5.9 BudgetTimeline (5.9) `BudgetTimeline.dc.html` (two frames in one file: overview -> category breakdown)
- Overview: bar "‹ Bath renovation", "Edit" (`#`; not drawn: edits project budget / category budgets); eyebrow PRIMARY BATH RENOVATION; H1 "Budget"; big "$8,420" 34/800 + "of $14,500"; bar; `$6,080 LEFT · $520 NOT PAID YET` + chip (`FIXTURES $620 OVER` coral, or lime `EVERY CATEGORY ON BUDGET`); amber-outline note "$2,740 ahead of the plan. Tile and fixtures were bought early — the line should flatten out in November." (the second sentence is demo; the first is computed; the explanation text is NOT derivable: recommend only the computed part or "behind the plan"/"on plan").
- Chart (358 x ~180): solid navy stepped line = cumulative spend by purchase date, dashed cobalt = plan by phase (each phase's planned money spread across its dates), dotted budget cap `BUDGET $14,500`, vertical TODAY line, coral dots for the selected category's purchases, phase strip under (DEMO / PLUMBING / TILE & FIXTURES / PAINT / FINAL with olive done, cobalt current, grey future top borders), legend `SPENT`, `PLAN BY PHASE`, `{CATEGORY}`, y-grid $5K/$10K.
- Category list (tap = breakdown frame): Labor $4,200 / $7,000, Materials $2,180 / $4,500, Fixtures $1,620 / $1,000 (coral), Permits $420 / $500 (amber), Contingency `$1,500 set aside` (grey bar, no spend).
- Breakdown (second frame): bar "‹ Budget", "Edit"; eyebrow `BUDGET · FIXTURES` + chip `$620 OVER` (or `$X LEFT`, `SAFETY NET` for contingency); H1 category name; "$1,620" (coral when over) "of $1,000"; `3 PURCHASES · $420 NOT PAID YET` / `NOTHING SPENT YET`; chart for this category vs its own budget with `WENT OVER ON OCT 1 — TOILET`; items list newest first: name, mono `ACE SUPPLY · OCT 3`, `OCT 1 · RECEIPT`, amount, pill `NOT PAID` (amber) / `PAID` (olive); empty copy: "No purchases yet." / "Nothing spent — this is your safety net for surprises behind the walls."
- Over: coral-outline card "Fixtures is $620 over. Contingency still has $1,500 untouched." + cobalt "Cover $620 from contingency". After: `Moved $620 from contingency` snackbar with Undo; contingency empty text "$620 moved to Fixtures today. $880 still set aside for surprises."
- Dashed "+ Add an expense" -> AddExpense (item rows are NOT linked to an edit screen: tap-through undefined).

### 5.10 BudgetScale (5.10) `BudgetScale.dc.html` (three frames in one file)
- Frame 1 (overview over time, a stalled big project: Basement finishing, ON HOLD): same overview as 5.9 plus `ONE DOT PER STORE TRIP · BIGGER = MORE`, a `PAUSED` marker on the chart (project on hold Aug 12), month ticks JUL / AUG / SEP, category rows with item counts (`Materials · 22 items`, `Labor · 1 item`, `Flooring Not started`, `Rentals · 2 items`, `Contingency $1,200 set aside`), subtitle `$X LEFT · 19 MATERIAL LINES ACROSS 5 TRIPS`.
- Frames 2 and 3 = the Materials category as an itemized receipt: bar "‹ Budget", "Add" -> AddExpense; H1 "Materials"; `19 LINES · 5 TRIPS · $2,822.80 OF $6,500`; segmented `By trip` | `By item`; "Open all / Fold all" or "Top 8 / Show all"; search "Search 19 lines — try “2×4” or “drywall”" (no-match: "Nothing matches “…”").
  - By trip: one receipt per store run (`JUN 14 · VALLEY LUMBER $1,xxx.xx`, meta `5 LINES · RECEIPT SAVED` / `NO RECEIPT`), newest open, older folded; lines `2×4×8′ stud $428.00 / 100 @ $4.28`, returns in olive `Return · 2×4×8′ stud / RETURNED 6 @ $4.28`, flat-fee lines `Delivery / FLAT FEE`.
  - By item: the same product across trips as one line (100 + 30 - 6 studs: `124 TOTAL · 100 + 30 − 6 · 3 TRIPS` in cobalt) with a proportional navy bar, top 8 then `N smaller items $X`.
  - Totals footer: `SUBTOTAL`, `RETURNS −$25.68`, `BUDGET $6,500.00`, `LEFT`.
- The data model behind this (quantity, unit, unit price, store trips, returns, flat fees, item identity across trips) is far richer than `project_budget_items`. See G6/G7. Applies to "big" projects; small projects (5.9) only show lines.

### 5.16 AddExpense (5.16) `AddExpense.dc.html` (sheet over the Materials receipt)
- `Cancel | New expense. | Save`.
- Cobalt-outline row "Scan a whole receipt / Every line gets added for you — quantities too." (OCR; Premium? not stated) href `#`.
- WHAT DID YOU BUY * (text) with a "Bought before · $4.28 each / VALLEY LUMBER · JUN 21 · 30 OF THEM" suggestion + "Use" (fills price/vendor/unit from prior purchases of the same item).
- CATEGORY * chips (Materials, Labor, Flooring, Permits, Rentals, Other); PHASE select (project phases + "No phase").
- COST toggle: `Quantity × price` (stepper − / + , UNIT select each, box, bag, sheet, sq ft, ft, gal, hour; PRICE PER ONE/UNIT with help `SAME AS JUN 21 AT VALLEY LUMBER` / `UP FROM $4.28 ON JUN 21`) or `One total` (AMOUNT, help `FOR LABOR, FEES, OR ANYTHING NOT COUNTED`).
- Switch "It's a return" `MONEY BACK · TAKES IT OFF THE TOTAL` (negative amount, olive).
- Live total card `TOTAL` + math `100 × $4.28`, then `Materials $2,822.80 → $3,250.80` with before/after bar (olive hatched when a return) and note `49% OF $6,500.00 · $3,249.20 LEFT` / `PUTS MATERIALS $X OVER BUDGET` / `GIVES $X BACK TO MATERIALS` / `NO BUDGET SET FOR OTHER`.
- PAID & RECEIPT (optional): WHERE (vendor text + recent chips Valley Lumber, Ace Supply, J&R Plumbing), WHEN (date; default today), switch "Paid in full" `COUNTS AS PAID` / `SHOWS AS NOT PAID YET · AMBER`; RECEIPT: "Take a photo" + "From Docs" (picker), help `4 OF 5 STORE TRIPS ON THIS PROJECT HAVE ONE`, result line `Receipt photo / SAVED TO DOCS · RECEIPTS` (so the photo becomes a `documents` row of type receipt, linked via `receipt_document_id` and `project_documents` link_type receipt).
- COMPARE TO AN ESTIMATE (collapsed): YOU EXPECTED ($) -> `estimated_cost`, `{estText}` shows the diff.
- Also opened from ContractorDetail ("Other payment") and BudgetScale ("Add").

### 5.17 ProjectContractors (5.17) `ProjectContractors.dc.html`
- Bar "‹ Bath renovation", "+ Add" (opens the shared contact picker/AddContact; "CONTRACTORS LIVE IN ONE SHARED LIST · ADD ONE HERE AND IT SHOWS IN EMERGENCY TOO"), eyebrow PRIMARY BATH RENOVATION, H1 "Contractors", `2 ON THIS JOB · $4,400 CONTRACTED · $3,000 PAID`.
- Rows (initials avatar, name, status chip `ON SITE TODAY` / `DONE`, mono `TILE & FIXTURES · MIKE ALVAREZ` (phase + contact person) or `PLUMBING ROUGH-IN · PINNED IN EMERGENCY`, payment line `$1,400 of $2,800 paid` + bar / `$1,600 · paid in full`). First row -> ContractorDetail, second `#`.
- Rating prompt card (after their phase is done): "How did J&R do on the rough-in?" 5 stars (labels Poor, Fair, Good, Great, Excellent) then `{rateNote}`: `THEIR PHASE WRAPPED SEP 19 · ONLY YOU SEE THIS` / `GREAT · SAVED TO THEIR CARD · YOU CAN CHANGE IT LATER`. -> `rating`.
- Footer note on the shared list (copy above). Contacts are `emergency_contacts` (FK `project_contractors.contact_id -> emergency_contacts(id)`, verified) = the Sprint 4 pool.

### 5.18 ContractorDetail (5.18) `ContractorDetail.dc.html`
- Bar "‹ Contractors", "Edit"; avatar `MT`, chip `TILE & BATH` + `ON SITE TODAY`, name, "Mike Alvarez · owner" (person + role; contact `name` vs `company_name`, see Sprint 4 G11/D10), buttons Call (filled), Text, Email (`#`, three channels: phone_primary, sms, email).
- ON THIS PROJECT: row `Tile & fixtures · install` `SEP 28 – OCT 23` -> PhasesEditor; `{paid} of $2,800 paid` + bar; payment schedule rows: `Deposit · 50` `PAID SEP 28 · ZELLE NO RECEIPT` `$1,400`; `Balance · when tile is done` `DUE OCT 23 · REMINDER OCT 21` `$1,400`; button "Mark balance paid" (cobalt) -> toggles to `PAID TODAY · ADD A RECEIPT` + outline "Undo"; "Other payment" -> AddExpense.
- WHEN THEY'RE HERE (key/value): DAYS Mon – Thu, HOURS 8 AM – 4 PM, NEXT UP Shower floor · this week, GATE CODE Shared · 4417 (sensitive: do not log).
- IN YOUR NOTES · 2 + "All notes" -> ProjectNotes (the 2 most recent notes that link to this contractor, e.g. `OCT 1 · FOLLOW UP`).
- PAPERWORK: Liability insurance `ON FILE · GOOD UNTIL MAR 2027`; Contractor license `CHECKED SEP 20 · ACTIVE`; amber "No written contract yet / ADD THE QUOTE OR CONTRACT BEFORE THE FINAL PAYMENT" -> ProjectDocs (contract link).
- Key facts: CONTACT PHONE, EMAIL, FOUND THEM `Neighbor referral`, ALSO DID `Kitchen backsplash · 2025`.
- Red text "Remove from this project" (no confirm/undo drawn).
- Differs from Sprint 4 ContactDetail (generic contact). Per BUILD_ORDER 4.3b, the generic one lists "Work at your home" with a row `SEP 8–19, 2026 · PROJECT` -> ProjectDetail (FOLLOW_UPS.md line 133: still omitted; needs a read over `project_contractors`; Sprint 5 should supply it).

### 5.11 ProjectPhotos (5.11) `ProjectPhotos.dc.html`
- Bar "‹ Bath renovation", cobalt-outline "Add" with camera; eyebrow PRIMARY BATH RENOVATION; H1 "Photos"; `24 PHOTOS · 3 PAIRS · AUG 31 – OCT 3`.
- Segmented control `Grid` | `Pairs · 3` | `Timeline`.
- Grid: sections per phase, newest first: dot (cobalt now / olive done / hollow upcoming), `TILE & FIXTURES · NOW` + `SEP 28 – NOW · 10`; 3-col square tiles (8 radius) with date pill bottom-left (`OCT 3`), `AFTER` lime pill / `BEFORE` outline pill top-left for tagged photos (tile with tag -> PhotoCompare; untagged `#` = PhotoViewer, Sprint 0), "+2 MORE" tile after 8 tiles (first section) / 5 tiles; empty upcoming phase: dashed row "Add photos when it starts" with camera.
- Pairs: cards per pair: before/after two-up thumbnail with divider handle (lime), pills `BEFORE · DAY 1` / `AFTER · DAY 34`, name (`Shower wall`) + gap (`33 DAYS`), meta `DEMO & PREP → TILE & FIXTURES`; pending pair (after missing): dashed right half, `AFTER NEEDED` (amber) + button "Take the after" + `VANITY ARRIVES OCT 14 · WE WILL REMIND YOU` (reminder tied to a phase/date); links: done -> PhotoCompare, pending -> PairMaker. Footer dashed "Make a pair" + `PICK A BEFORE AND AN AFTER · WE LINE THEM UP` -> PairMaker.
- Timeline: by day, newest on top: dot + rail, `OCT 3 · DAY 34`, note ("Shower wall tile done" = day title; where does it come from? phase name? a journal note for that date), meta `TILE & FIXTURES · 4 PHOTOS`, `PLUMBING ROUGH-IN · 2 PHOTOS · PERMIT LINKED`, `DEMO & PREP · 6 PHOTOS · 3 USED IN PAIRS`, thumbnails row.
- Reuses Sprint 0 `PhotoViewer` for plain photos (tap) with photo actions; ItemPhotos/Home profile has the same photo patterns (Sprint 3).

### 5.12 PhotoCompare (5.12) `PhotoCompare.dc.html`
- Full-bleed dark viewer: bar "‹ Photos", pair name (`Shower wall`); drag anywhere to move the lime divider (3 px, knob 48 pt with arrows, keyboard arrows +/-5%); pills `BEFORE · DAY 1` (outline) and `AFTER · DAY 34` (lime); hint `DRAG TO COMPARE` / `ALL AFTER` / `ALL BEFORE`; `33 days apart`; meta `AUG 31 · DEMO & PREP  →  OCT 3 · TILE & FIXTURES`; prev/next chevrons + dots between pairs; buttons "Share" and "Set as cover" (toggles "Project cover ✓", lime).
- Photos are full-screen: same photo may be a pair side or a normal photo; needs pinch zoom? not drawn.

### 5.13 PairMaker (5.13) and 5.14 PairAlign `PairMaker.dc.html`, `PairAlign.dc.html`
- PairAlign is the SAME component as PairMaker with a different starting step (diff shows only title, height and default `aId = 'c3'`). Build it as one 3-step flow (BEFORE -> AFTER -> LINE UP) in one screen file; the 2 BUILD_ORDER commits are 2 views of it.
- Header `Cancel | New pair. | Next / Save pair` (Next disabled until a photo is picked; Save pair disabled until NAME non-empty; Save -> ProjectPhotos).
- 3-step bar (done olive with ✓, current cobalt, next outline): BEFORE · AFTER · LINE UP.
- Two 4:3 slots: BEFORE (outline pill + date) and AFTER (lime pill with check + date); tapping a filled slot re-edits that step.
- Prompts: `Pick the before — the earliest shot of the spot.` / `Now pick the after. Only photos taken after Aug 31 can be used.` Picker: this project's photos grouped by phase (newest phase first), 3-col tiles; photos not later than the before are dimmed (opacity .28, `N TOO EARLY`), `SAME SPOT?` cobalt pill on a photo tagged with the same spot (suggestion; no schema: probably same `room_tag`), selected tile ring. "Take the after now" card: `THE BEFORE SHOWS AS A GHOST SO YOU CAN LINE IT UP` (camera with ghost overlay).
- Step 3 (LINE UP): `Slide` | `Fade` modes (slider divider / opacity slider 0-100 default 50), labels BEFORE/AFTER, `33 days apart`, phase text (`DEMO & PREP → TILE & FIXTURES`, or one phase name when same), NAME THIS PAIR * (+ suggestion chips Vanity wall, Shower niche, Doorway; `SHOWS UNDER THE PAIR AND IN THE SLIDER`), switch "Make it the project cover" `SHOWS ON THE PROJECTS LIST`, link "Change the photos".
- "Line up" is a visual preview only in the kit (slide / fade overlay). There is NO crop, pan, zoom, rotate or nudge control and no saved alignment offsets: nothing to store. Good news for the schema; flag it as a decision (D9).

### 5.19 ProjectNotes (5.19) `ProjectNotes.dc.html`
- Bar "‹ Bath renovation", eyebrow, H1 "Notes", `8 NOTES · 3 DECISIONS · 2 TO FOLLOW UP`.
- Quick composer (top): kind button cycles NOTE -> DECIDED -> FOLLOW UP, phase chip (`TILE & FIXTURES`, current phase default), single text field, "Post" (grey until typed; first sentence = title, rest = body per the script's split).
- Filter chips: All, Decisions, Follow up, With photos.
- Cards (14 pt radius 16): date `OCT 4`, kind pill (`NOTE` outline grey / `DECIDED` olive outline / `FOLLOW UP` amber outline), `PINNED` (pinned notes sort first), title, body (2-line clamp, tap expands), phase pill with dot, optional thumbnails (56 px) `photos`, link chips (`MIKE'S TILE & BATH` -> ContractorDetail, `RECEIPT · $1,500` -> ProjectDocs, `PERMIT`, `J&R PLUMBING`). Left 3 px accent bar on decided/follow up cards.
- Not drawn: edit/delete a note (long-press? the Implementation_Notes rule is long-press = context menu on task rows; for notes undefined), the empty state, composing a longer note / attaching photos / pinning, follow-up completion (does a FOLLOW UP get resolved?). Legacy has a full form (`note_form_screen.dart`).

### 5.20 ProjectDocs (5.20) `ProjectDocs.dc.html`
- Bar "‹ Bath renovation", "Link" -> LinkDocs; eyebrow, H1 "Documents", `6 LINKED · 5 RECEIPTS · 1 PERMIT · 0 CONTRACTS`; caption "Only what's tied to this project. Everything still lives in your Docs too." (link -> Docs tab).
- MISSING card (amber outline, collapsible): `MISSING · 4` "2 purchases have no receipt, and no contract yet" (computed: paid or unpaid budget items without `receipt_document_id`, and contractors without a contract link); rows `Tiler deposit` `MIKE'S TILE & BATH · SEP 28 · $1,400` [Add receipt], `Contract with Mike's Tile & Bath` `BEFORE THE $1,400 BALANCE ON OCT 23` [Add], `Shower trim kit` `ACE SUPPLY · OCT 3 · NOT PAID YET`, `Grout & sealant`; a tapped Add -> `Added ✓` lime (opens the Docs add flow `DocAddFrom` and links the result). Empty: `ALL CAUGHT UP` / "Every purchase has its paperwork".
- Filter chips with counts: `All 6`, `Receipts 5`, `Permits 1`, `Contracts 0`.
- Groups: `PERMITS & CONTRACTS · 1`, `RECEIPTS · 5` + `$4,480 OF $8,420 SPENT` (receipts coverage), rows: icon block, name (the vendor for a receipt: `Brightway Home`), mono `OCT 1 · VANITY + TOILET · FIXTURES`, amount `$1,200`, tag `PAID` / `PASSED` (permit) / `NEW` (lime, just added). Row tap `#` -> Sprint 1 DocumentDetail.
- Not drawn: warranty and general link types as groups (LinkDocs offers Warranties), unlink (remove from project), empty (no docs), permit status semantics (`PASSED`).

### 5.23 LinkDocs (5.23) `LinkDocs.dc.html` (sheet)
- `Cancel | Link documents | Done`; cobalt row "Scan or upload something new / IT'S SAVED TO DOCS AND LINKED HERE" -> `DocAddFrom` (Sprint 1) with the project preselected.
- Search + chips All, Receipts, Permits, Contracts, Warranties.
- Rows: 24 pt checkbox, icon, name, mono `RECEIPT · OCT 1 · $1,200`, `ALREADY ON THIS PROJECT` (olive, locked checked), `PERMIT · CITY OF SPRINGFIELD`, `CONTRACT · SIGNED AUG 28`, `WARRANTY · LIFETIME`.
- CTA: "Pick documents to link" (disabled) / "Link 2 documents" (cobalt, 54 pt).
- Shares the Sprint 1 documents list/search (`documents` table, document types) and the legacy `document_link_picker_sheet.dart`. The `project_documents.link_type` enum has `receipt, permit, contract, invoice, warranty, general`; kit chips map to receipt, permit, contract, warranty; `invoice` and `general` have no chip (a general doc shows under "All").

---

## 2. Shared between screens

- **Phase bar + status words** (ProjectsMany card, ProjectDetail summary, PhasesEditor summary, ProjectDone): one widget fed by `(phases, today)`; plus one budget bar rule (under 80% cobalt, 80-100% amber with `$X LEFT`, over coral `$X OVER`, finished-under lime `SAVED $X`). Sprint 0 `StatusBadge` covers the pills.
- **Money/status service**: `abstract final class ProjectStatusService` (pure): schedule status from phase end date (on track / slipping 1-7 days / behind 8+), budget tone, "X% used", `$ left`, `$ not paid yet`, "ahead of the plan" (needs the planned curve), day numbers (`DAY n` = days since actual/planned start + 1).
- **Contacts**: ProjectContractors/ContractorDetail/AddExpense vendor chips/Notes link chips all read the Sprint 4 `emergency_contacts` pool (`EmergencyContact`, `getContactsForPicker()`, `showAddContactSheet` per FOLLOW_UPS: "Projects does not yet call `showAddContactSheet`"). Dial/sms/mail through the Sprint 4 `phone_launcher`. ContractorDetail != ContactDetail: share the hero/actions widget, keep the project block separate. Sprint 4 `EmergencyContacts` row for Mike's Tile links to `ContractorDetail` (a contact tied to a project opens ContractorDetail of the most recent project? Undefined: D14).
- **Documents**: Sprint 1 `DocAddFrom`, `DocumentDetail`, doc picker; `project_documents` (link) and `budget_items.receipt_document_id`; receipts created from AddExpense are `documents` rows of type receipt. `document_links_provider.dart` (Sprint 1) already reads `project_documents` for "Linked to".
- **Photos**: Sprint 0 `PhotoViewer`, `lib/core/widgets/photo_picker.dart`; bucket `project-photos` (private, exists, with storage RLS policies). Tiles use `CachedNetworkImage` of signed URLs; thumbnail_path exists.
- **Sheets** (NewProject, PhaseEdit, AddExpense, LinkDocs, PairMaker): `AuroraSheet`; dismiss with the sheet's own context (CLAUDE.md).
- **Snackbar + Undo (5 s)**: phase delete, "Moved $620 from contingency", expense add/delete, note delete, unlink doc, remove contractor.
- **Segmented control** (36 pt, navy selected): ProjectDetail tabs, ProjectPhotos views, AddExpense cost toggle, BudgetScale By trip/By item, PairAlign Slide/Fade. Probably an existing Aurora widget; check `lib/core/widgets/aurora` before adding any (new shared widgets need Caleb's OK).
- **Chart**: BudgetTimeline, BudgetScale, breakdown. One custom painter (stepped actual line, dashed plan line, budget cap, today line, dots, phase strip); no chart package in the kit, `CustomPainter`. Offer one `BudgetChart` widget in the project feature (not core).
- **Next step card**: ProjectsMany (cross-project, with actions) and ProjectDetail (per-project, with a done circle).
- **Cover photo**: set from NewProject, ProjectDetail "+ PHOTO", PhotoCompare "Set as cover", PairAlign "Make it the project cover"; shown in ProjectsMany. Field: `projects.cover_photo_path`.
- **Date format** `AUG 31 – SEP 5`, `DAY n`, `$` with thousands separators; `$X.XX` with cents on the receipt screens only.

---

## 3. Kit-vs-schema gaps (live schema, verified 2026-10-24)

| # | Kit needs | Schema today | Impact / suggestion |
|---|---|---|---|
| G1 | Project kind chips Renovation/Repair/Upgrade/Outdoor/Other; type tiles Bathroom/Kitchen/Deck/Roof/Flooring/Paint | `project_type` enum has 13 values (kitchen_remodel, bathroom_remodel, deck_build, roofing, flooring, painting ... other) | Map: tiles -> enum values (bathroom_remodel, kitchen_remodel, deck_build, roofing, flooring, painting). Kit chips (kind) -> store in `project_type` as the best match (Renovation = general_renovation, Repair = other + `plumbing`? no) or add a `project_kind text` column. Recommend: keep `project_type` for the tile/type; add nullable `project_kind` (renovation/repair/upgrade/outdoor/other) that selects the phase template group. Needs approval (migration). |
| G2 | Cushion % (None/10/15) = Contingency | none; `estimated_budget` only | See G5. |
| G3 | Next steps (decision, due in N days, done circle; cross-project "Next step" with Call/Snooze; "3 more steps") | no table; `maintenance_tasks` may have no project link (not verified) | New `project_steps(project_id, phase_id, title, kind decision/todo, due_date, done_at, contact_id, snoozed_until)` or drop. Rules for system-made steps ("They missed the Sep 25 start" = phase planned start passed with no actual start) are derivable client-side. Recommend table + derived steps, with the derived ones never stored. |
| G4 | Phase budget "set aside" per phase; phase spent; plan-by-phase curve | `project_phases` has no budget column. Spent per phase = sum of items with `phase_id` (OK). | Add `project_phases.planned_budget numeric`. Needed by NewProject (guessed split), PhaseEdit, PhasesEditor money line, ProjectDetail meta `$1,200` and the plan line on the chart. |
| G5 | Category budgets (Labor $7,000, Materials $4,500, Fixtures $1,000, Permits $500, Contingency $1,500; sum = $14,500 total) and moving money between categories | none (only `estimated_budget` on the project and `estimated_cost` per item). Category enum: materials, labor, permits, fixtures, equipment_rental, design, other | New `project_budget_categories(project_id, category, planned_amount)` (one row per category used) + add enum values `contingency` and `flooring` (kit uses Flooring only in the big-project example; recommend flooring = a `label`? simplest: add the 2 enum values; Rentals copy = `equipment_rental`; Design stays hidden). "Cover $620 from contingency" = one atomic RPC `move_budget(project_id, from_category, to_category, amount)` + Undo. |
| G6 | Expense date (chart x-axis, AddExpense WHEN, `OCT 1` on rows, "Went over on Oct 1") | `project_budget_items` has NO date column (only created_at) | Add `purchased_on date` (default current date; backfill = created_at::date). Without it the Over-time chart can only use created_at. |
| G7 | Quantity, unit, unit price, returns (negative amounts), flat fees, store trip grouping (`JUN 14 · VALLEY LUMBER`), same item across trips, "Bought before" price memory, search by line | columns: name, category, estimated_cost, actual_cost, vendor, is_paid, receipt_document_id, notes, phase_id | Add `quantity numeric`, `unit text`, `unit_price numeric`, `is_return boolean` (or allow negative actual_cost: simplest, kit shows return as negative), `is_fee boolean`, and `trip_id uuid` (new table `project_trips(project_id, vendor, purchased_on, receipt_document_id)`; receipt belongs to the trip, not the line) or derive trips by (vendor, purchased_on). "By item" grouping key: normalized name (`item_key text`) or lower(name). Price memory ("Bought before") = query over the same project's/user's prior lines by item_key. All additive. Big migration; propose it as one reviewed migration (D2). |
| G8 | Receipt scan of a whole receipt ("every line gets added for you") | no Edge Function; Claude Vision exists in other flows | New function `extract-receipt` (verify token first, parse numbers with `num`); defer (D3): the button is shown disabled/hidden with a `// note:`; stub `throw UnimplementedError('scanReceipt() implemented by issue #N')`, list in FOLLOW_UPS. |
| G9 | Contractor payment schedule (Deposit 50% paid Sep 28 via Zelle, Balance due Oct 23 reminder Oct 21, "Mark balance paid", "Other payment"), their phase (`TILE & FIXTURES · install`), status `ON SITE TODAY`/`DONE`, gate code/days/hours/next up, insurance and license on file with dates, "found them", "also did" | `project_contractors`: role, contract_amount, amount_paid, rating, review_notes, linked_document_id. No phase_id, no payments, no schedule, no paperwork | Minimum viable: add `phase_id`, `payments` as rows in `project_budget_items` (category labor, vendor = contact) or new `project_contractor_payments(project_contractor_id, label, amount, due_on, paid_on, method, receipt_document_id)`; add `site_days`, `site_hours`, `site_notes`, `access_code` (encrypt or keep in Vault? gate codes are sensitive; recommend `notes` jsonb, never log), `insurance_expires_on`, `license_checked_on`, `found_via`. "Also did" = other `project_contractors` rows for the same contact (query). Reminder Oct 21 = notification scheduling (Sprint 8). Recommend payments table + a small number of columns; shelve the rest (D4). |
| G10 | ProjectDone: "Next time" reflection, "You + Alex" DIY helpers with hours, "Left behind" (reminder created from the project + doc) | none | `projects.next_time_notes text` (or a journal note kind). DIY helpers: free text `diy_helpers text` or hide the row. "Left behind": `maintenance_tasks.project_id` (nullable FK) so the project can list reminders it created; verify the column. |
| G11 | Finished project stats: took 5 weeks, planned 4, $260 under, 3 of 3 phases, top 3 spend lines | derivable (actual_start/end, planned dates, actual_spent vs estimated_budget, phases, items) | None except the Done transition (see G15) and "top lines" definition. `get_project_budget_summary` RPC exists; check what it returns (not inspected here) and whether it mirrors the client rule. `projects.actual_spent` is NOT NULL: confirm what maintains it (trigger vs client). |
| G12 | Photo pairs: pair name, which side is before/after, cover, after-needed reminder, `SAME SPOT?` hint | `project_photos.pair_id uuid` exists with NO table / FK, no pair name. `photo_type` before/after/progress/inspiration/issue; `room_tag`; `caption` | Pair name -> store in `caption` of the AFTER photo? hacky. Recommend new `project_photo_pairs(id, project_id, before_photo_id, after_photo_id, name, created_at)` and drop `pair_id` use (or FK it). A pending pair (after needed) = a pair with `after_photo_id null`. "Reminder when vanity arrives": uses a phase date; client-side scheduled local notification or Sprint 8. Cover = `projects.cover_photo_path`. Day numbers = `created_at`/taken date; no `taken_on` column (EXIF date lost): add `taken_at timestamptz`. |
| G13 | Photo `DAY n` and timeline "note" per day ("Shower wall tile done") | no per-day title | Derive: use a journal note with that `note_date` if present, else the phase name; do not invent. |
| G14 | Notes: kind (note / decided / follow up), pinned, photos on a note, links to contractor / document, phase chip | `project_journal_notes`: title, content, note_date, phase_id, deleted_at | Add `note_kind text` (note/decided/follow_up, check constraint), `is_pinned boolean`, `follow_up_done_at`; note photos via `project_photos.note_id` (nullable) and links via `contact_id`, `document_id` columns (nullable) or a jsonb `links`. Confirm each add is additive. |
| G15 | Finishing a project (status -> completed, actual_end_date, history report inclusion) | `status`, `actual_end_date` exist | UI trigger not drawn: D6. |
| G16 | Link a project to a system or appliance (NewProject "LINK IT TO Hall bath") | no FK | `projects.system_id`, `projects.appliance_id` nullable FKs (Sprint 3 tables) or `project_links` table. Also feeds ProjectDetail? (not shown after creation). Deferrable: show the chip row disabled? Recommend add nullable FKs. |
| G17 | Soft delete + Undo for phases, budget items, notes, projects | `deleted_at` exists on projects, phases, budget items, notes. RPCs present only for system/appliance/task/document (verified list: no `soft_delete_project*`, `restore_project*`) | Per CLAUDE.md, plain `UPDATE deleted_at` fails with 42501. Need `soft_delete_project_phase/restore_project_phase`, same for budget item, note, project (and an `update_project_phase_count` already exists). Photos have no `deleted_at` (hard delete, no Undo, or add column). `project_contractors` / `project_documents` have no history: hard delete, Undo = re-insert. |
| G18 | Search across projects, receipts, contractors | none | Client-side over loaded lists, or an RPC. Receipts = docs/ items. Defer detail (D10). |
| G19 | Year header "2026 · $25,220 SPENT" and "6 projects completed this year $9,250" | derivable (`actual_spent` summed by year; define year by `actual_end_date`/expense `purchased_on`) | Needs G6 for a correct "spent in 2026". Otherwise use project actual_spent where the project was active in the year. |
| G20 | Phase template per kind, and "OFTEN IN A BATH REMODEL" suggestions | `project_phase_templates(project_type, name, description, sort_order)` has 20 rows, no budget share | Budget split `%` per template phase is a guess in the kit: store `budget_share numeric` on templates or keep the split in code (`ProjectPlanService`). Kit's kind -> templates (5 sets of names) differ from the live templates (by project_type): reconcile the names. |
| G21 | Free plan: 2 projects | legacy `kFreeProjectLimit` (value 2; counts ALL non-deleted projects incl. completed) | Kit copy "FREE PLAN INCLUDES 2 PROJECTS"; D7: count only non-completed? |
| G22 | `contractor_ids uuid[]` on projects duplicates `project_contractors` | exists; legacy keeps both in sync (project_contractors_provider.dart) | Retire the array use in the rebuild (single source = project_contractors); leave the column. |
| G23 | Money precision: cents on receipts, whole dollars elsewhere | `numeric` (unspecified precision) | OK. Use Decimal-safe math (cents int) in the pure service. |

### Security finding (RLS / IDOR)

All child tables have one `ALL` policy keyed on project ownership (verified: `project_phases`, `project_budget_items`, `project_contractors`, `project_photos`, `project_journal_notes`, `project_documents`, `projects` "Users manage own ..."). None validates that the foreign ids written into the row belong to the same user/project, and Postgres FKs do not check ownership:
- `project_budget_items.phase_id` / `project_photos.phase_id` / `project_journal_notes.phase_id` can point to ANOTHER user's phase (or another of the user's own projects): the child row is owned by my project, but the join exposes the foreign phase name when a nested select `project_phases(name)` runs under a policy that is permissive for a SELECT through my own row? Under RLS the nested row is filtered by its own policy, so reads are blocked, BUT a write of a guessed phase uuid succeeds and `update_project_phase_count`/phase triggers (if SECURITY DEFINER) may touch the other user's data. Verify the triggers.
- `project_budget_items.receipt_document_id`, `project_contractors.linked_document_id`, `project_documents.document_id`: pointing at another user's document uuid. If any code later builds a signed URL or lists the document with a service role (Edge Function, report, export, History Report share link) the foreign document is exposed. `project_documents.document_id` writes are also the IDOR path for "Link documents".
- `project_contractors.contact_id` / `project_documents.contact_id` -> `emergency_contacts(id)` ownership not checked: the foreign contact's name/phone could be exposed through the History Report or any definer function.
- `project_photos.storage_path` / `thumbnail_path` are free text: nothing ties them to the owner's folder in `project-photos` (the storage RLS protects the object read, but a client can store a path of another user's object; if a function signs paths with service role, it leaks). Also `projects.cover_photo_path`.
- `projects.property_id` is client-supplied: the "own" policy checks `user_id = auth.uid()` (policy text truncated in my query; verify it also requires `property_id` to belong to the user, e.g. `EXISTS (SELECT 1 FROM properties ...)`), otherwise a user can attach a project to a foreign property.
Suggested fix (one additive migration with an SQL test, per migration rules): replace the single ALL policy with `WITH CHECK` clauses (or `BEFORE INSERT OR UPDATE` validation triggers, SECURITY INVOKER) that assert: `phase_id IS NULL OR EXISTS(SELECT 1 FROM project_phases p WHERE p.id = phase_id AND p.project_id = <row>.project_id)`; `document_id/receipt_document_id/linked_document_id IS NULL OR EXISTS(SELECT 1 FROM documents d WHERE d.id = ... AND d.property_id = <project property> AND d.deleted_at IS NULL)` (documents are property-scoped, so use the property); `contact_id IS NULL OR EXISTS(SELECT 1 FROM emergency_contacts c WHERE c.id = contact_id AND c.property_id = <project property>)`; `storage_path LIKE auth.uid()::text || '/' || project_id::text || '/%'` (confirm the folder convention used by the legacy photo upload); `projects.property_id IN (SELECT id FROM properties WHERE user_id = auth.uid())`. Add a test in `supabase/tests/` that User A cannot insert a budget item with User B's phase/document/contact ids (expects 42501 or check violation). Make this a prerequisite for the Foundation step, because the new screens add more write paths (AddExpense receipt, LinkDocs, contractors).

---

## 4. Offline and behaviour notes

- The kit's offline rules (Implementation_Notes) are Home-centered: only "Mark done" (tasks) works offline and queues; Scan / Add task are dimmed with a snackbar. **Projects has no offline spec at all.** Recommend Projects as online-first with the app's cached last list (read-only): no SQLite; show `OfflineBanner` and disable writes with a snackbar (same default as Sprint 4 D3). Only exception worth queuing later: the ProjectDetail "Next step" circle (mirror of task "Mark done · will sync"). Decision D8.
- **Undo** (Implementation_Notes: every action ends with a dark snackbar + Undo, 5 s): PhasesEditor delete (drawn: "ITS BUDGET ITEMS STAY ON THE PROJECT"), BudgetTimeline "Moved $620 from contingency" (drawn). Not drawn but should follow the rule: delete expense, delete note, remove contractor, unlink document, delete project, mark balance paid ("Undo" button is drawn inline in ContractorDetail instead of a snackbar), mark project finished.
- **Long-press**: the rule is for task rows only. Kit draws no long-press on projects, phases, expenses or notes. Phases use expand + buttons; do not add ⋯ buttons on rows (CLAUDE.md "no ⋯ on task rows"; applies by spirit). Open question D11: long-press menu on expense/note rows for Edit/Delete.
- **Reordering**: PhasesEditor drag handle (44 pt), keyboard arrows, status machine and clash detection are specified (see 5.6). On drop, `sort_order` is rewritten for all rows (optimistic, roll back on failure); dates stay with the phase.
- **Phase status automation**: marking a phase Done makes the next one the "Now" phase (PhaseEdit help); setting a second phase Active asks "Mark it done?"; Skip leaves the progress bar. `phase_count` is maintained by `update_project_phase_count`/`sync_phase_count`: should count non-skipped? The kit's `01..05` numbering excludes skipped (`SKIP` label); the "Phase 3 of 5" count excludes cancelled phases.
- **Optimistic UI** for all writes (CLAUDE.md): note that legacy `projects_provider.createProject` sets `AsyncLoading` after insert (line ~64: `state = const AsyncLoading()`), which breaks the rule; rebuild must not.
- **Reminders** (kit mentions): `WE WILL REMIND YOU` (after photo on Oct 14), `REMINDER OCT 21` (balance due), "Snooze" on Next step, `NEW REMINDER · EVERY YEAR` (task created from a project). They depend on notifications (Sprint 8) and the maintenance tasks table; Sprint 5 stores the dates and shows copy only.
- **Currency/units**: US dollars only; no locale handling drawn.
- **Performance**: the budget chart and 24-photo grid must stay under 1 s: paginate photos by phase (the "+N MORE" tile), thumbnails only in grids.

---

## 5. Not defined by the kit

- Skeleton, error-with-retry and offline variants for all 19 screens (legacy has `budget_skeleton`, `contractor_skeleton`, `journal_skeleton`, `phase_list_skeleton`, `photos_grid_skeleton`, `project_empty_state`, `error_view` patterns to restyle); pull-to-refresh on ProjectsMany, ProjectDetail, budget, photos, notes, docs, contractors.
- ProjectsMany: sort options, search results, the finished-projects list (the "6 completed" row's destination), the "3 more steps" destination, snooze duration, empty "in progress" with only later/finished projects.
- ProjectDetail: planning / on hold / completed variants; Edit target (NewProject edit mode has no title/Save-label variants); project overflow (delete, hold, finish, archive); no cover photo flow; empty phases; empty budget; how the "Photos · 24" panel looks with 0 photos.
- NewProject edit mode; validation messages; how a cover/before photo is taken; the system/appliance picker; unsaved-draft discard.
- Mark project finished and the confirmation; reopening a finished project; ProjectDone with no photos / over budget.
- PhaseEdit: add-mode variant (the phase add uses the inline field only, but "Add details" for a new phase opens the same sheet?); PhasesEditor empty state (0 phases); date conflicts policy (only warn).
- Budget: Edit target ("Edit" at top right: edit total, category budgets, add category?); creating a custom category; item tap target (edit expense / receipt); delete expense; the "ahead of the plan" copy when behind or equal; BudgetScale for in-between projects (when does the app use 5.9 vs 5.10? Recommend: single screen; By trip/By item when a category has more than N lines or any quantities; D12); the on-hold marker rule; chart with 0 purchases; very long item names; negative category total (returns > spend).
- AddExpense: edit mode (same sheet), unit "each" semantics, currency input validation, scan flow (camera, review of extracted lines), "From Docs" picker, receipt shown after save, duplicate detection, Save disabled rules, what "Use" copies (price, vendor, unit).
- Contractors: add contractor flow (AddContact sheet from Sprint 4 plus role/contract amount + phase pick), edit contract amount, payment schedule editing (add deposit/balance), "Other payment" meaning (an expense linked to the contractor), remove confirm, rating edit later, contractor with no contact info, "On site today" source.
- Photos: add flow (camera/library, choose phase and type), grid long-press (delete, move to phase, tag before/after, set cover), multi-select, photo viewer actions, `+N MORE` expansion, tile tag assignment for BEFORE/AFTER (kit shows tags but not how they are set; schema `photo_type`), delete a pair, rename a pair, pair with the same after twice, timeline day sheet.
- PhotoCompare: pinch zoom, share (what is shared: the Sprint 9 pair image), unequal aspect ratios.
- Notes: edit/delete/pin gestures, empty state, attachments and link picker, search, filter empty state ("No decisions yet"), keyboard behaviour of the composer.
- Documents: unlink, open (document detail), empty, warranty/general groups, `PAID/PASSED/NEW` tags rules (PASSED for permits = inspection passed? no schema), amount source (`$300` on a permit).
- Share (Sprint 9), 6.15 projects in the report (Sprint 9).
- Free-limit behaviour: kit shows the label only; upsell sheet trigger exists in legacy (`UpgradeSheet`, trigger `project_limit`).
- Tab-bar badge or Home entry (Home "Project in progress" is Sprint 6; FOLLOW_UPS line 108 says the Home project card is omitted until then).
- Golden/PNG discrepancies: none found in viewed PNGs except (a) ProjectsMany card statuses vs header counts (header says `1 behind · 1 slipping`; Kitchen backsplash `3 DAYS BEHIND` should read as slipping per ProjectStatus: 1-7 days = slipping, 8+ = behind. In the PNG both labels read "behind" with amber vs coral) and (b) BudgetTimeline overview note says "$2,740 ahead of the plan" while the demo curve gives a different number (script computes it). Follow the PNG for colors and the ProjectStatus rule for labels (the 5.4 board).

---

## 6. Decisions for the user (recommended default first)

| # | Decision | Recommended default |
|---|---|---|
| D1 | Kit "kind" (Renovation/Repair/Upgrade/Outdoor/Other) vs DB `project_type` (13 values) and the empty-state tiles | Keep `project_type` as the primary value (tiles set it); add nullable `project_kind` for the 5 kit chips that choose the phase template; NewProject shows kind chips, and also sets `project_type` = general_renovation / other when the user did not start from a tile. |
| D2 | Budget model (G5-G7): category budgets, contingency, purchase date, quantity/unit/price/returns, trips | One additive migration: `project_budget_categories`, `project_phases.planned_budget`, items get `purchased_on`, `quantity`, `unit`, `unit_price`, `is_return`/negative amounts, `item_key`, `trip_id` + `project_trips` (vendor, date, receipt_document_id). Enum adds `contingency` and `flooring`. Full By trip/By item is built on these; small projects just don't use quantity. Needs Caleb's OK (migration). |
| D3 | Receipt OCR ("Scan a whole receipt") | Defer: build the AddExpense form with manual lines and "Take a photo" attach; hide the scan row (or show it disabled with a "Coming soon"? the kit copy is exact, so hide); stub `scanReceipt()` + FOLLOW_UPS. |
| D4 | Contractor payments, schedule, paperwork, on-site info (G9) | Build: payments (deposit/balance with due date, paid-on, "Mark balance paid", "Other payment" = expense), phase link, site info as free text. Defer: insurance/license tracking with expiry (show only when present), reminders (Sprint 8). Use a `project_contractor_payments` table. |
| D5 | Next steps (G3) | `project_steps` table + derived steps (missed start, overdue phase, unpaid balance due, missing receipt before final payment); ProjectsMany shows the single most urgent with Call/Snooze (snooze 3 days). Alternative: derived only, no user-created decisions (drops "Choose grout color"). Recommend table. |
| D6 | Finishing a project | When the user sets the last non-skipped phase Done, ProjectDetail offers a "Mark project finished" confirmation sheet (copy from the ProjectDone banner); status = completed, `actual_end_date` = today; Undo 5 s; ProjectDone appears. Also allow from the Edit menu. |
| D7 | Free plan limit | 2 projects counted among non-completed, non-deleted (so finishing frees a slot); enforce in the repository (not client only: also a DB check/RPC), show `UpgradeSheet` with trigger `project_limit`. The kit's `PREMIUM`/trial account sees unlimited. Confirm: legacy counts completed ones. |
| D8 | Offline | Online-first with cached last list, read-only offline, no write queue (same as Sprint 4 D3 default). |
| D9 | Pair alignment | Slide/Fade overlay only (no saved offsets, no crop/pan/zoom), per the kit. Photos shot with the before ghost overlay in the camera for "Take the after now". |
| D10 | Projects search | Client-side filter over loaded projects (name, contractor names) in this sprint; receipts/contractors search deferred; search field hidden under 5 projects (kit comment "enough projects to need it"). |
| D11 | Long-press on expense / note / photo rows | No long-press this sprint: tap opens an edit sheet with Delete (Undo snackbar). Revisit with Caleb. |
| D12 | BudgetTimeline (5.9) vs BudgetScale (5.10) | One budget route with two modes: overview chart/list always (5.9); the Materials-style itemized receipt (5.10, By trip/By item) when a category has quantity-bearing lines or more than 12 lines; simple list otherwise. |
| D13 | Reminders drawn in the kit (balance due, after-photo, re-seal grout) | Persist the dates only; local scheduling in Sprint 8. "Left behind" reminder is created through the existing maintenance task creation (needs `maintenance_tasks.project_id`, verify). |
| D14 | Contact -> project cross-links | Sprint 4 EmergencyContacts/ContactDetail `WORK AT YOUR HOME` reads `project_contractors` through a repository method exposed by Sprint 5 (`projectsForContact(contactId)`), and ContractorDetail opens for the contact's most recent project. |
| D15 | Router | Keep existing `/projects/...` paths; add `/projects/:id/phases/:phaseId/edit` (exists), `/projects/:id/budget/category/:cat`, `/projects/:id/budget/expense/new`, `/projects/:id/photos/pairs/new`, `/projects/:id/photos/pairs/:pairId`, `/projects/:id/contractors/:contractorId`, `/projects/:id/documents/link`, `/projects/:id/finished` (or same detail route switching on status), `/projects/finished`. Router changes need Caleb's OK. Existing routes (phases/create, budget/create, notes/create, ...) become sheets. |
| D16 | Security fixes | Include the ownership-check migration (see Security finding) in the Foundation step; also hardens the Sprint 4 `project_documents.contact_id`. |
| D17 | Photos tagging | `photo_type` before/after set by PairMaker (the picked photos become before/after-tagged), plus "Add photo" sheet with a Before/After/Progress choice; tags show as pills in the grid. Store `taken_at`. |
| D18 | History Report coupling | Not in Sprint 5: the ProjectDone sentence "Saved to your home's record and History Report" stays as copy (D-ok), Share routes stubbed until Sprint 9. |

---

## 7. Legacy files under `apps/keystona/lib/features/projects` (19,439 lines incl. generated; ~13,000 hand-written)

Hand-written files and the kit screen that replaces each:

| File | Lines | Replaced by |
|---|---|---|
| screens/project_detail_screen.dart | 1939 (over 1,000) | ProjectDetail + ProjectDone (split into detail, summary card, phases/budget/photos panels, next step card, done view) |
| screens/project_budget_screen.dart | 1219 (over 1,000) | BudgetTimeline (overview + breakdown) + BudgetScale (itemized) |
| screens/projects_screen.dart | 1166 (over 1,000) | ProjectsMany + ProjectsEmpty |
| screens/project_form_screen.dart | 949 | NewProject (sheet; edit mode) |
| screens/project_photos_screen.dart | 922 | ProjectPhotos (grid / pairs / timeline) |
| screens/project_journal_screen.dart | 685 | ProjectNotes |
| screens/note_form_screen.dart | 500 | ProjectNotes composer / edit sheet |
| screens/phase_form_screen.dart | 481 | PhaseEdit |
| screens/phases_screen.dart | 462 | PhasesEditor |
| screens/budget_item_form_screen.dart | 455 | AddExpense |
| screens/project_documents_screen.dart | 251 | ProjectDocs |
| screens/photo_comparison_screen.dart | 164 | PhotoCompare |
| screens/project_contractors_screen.dart | 133 | ProjectContractors |
| widgets/contractor_form_sheet.dart | 669 | contractor add/edit (shared AddContact sheet + project fields) |
| widgets/contractors/story/contractor_story_card.dart (589), contractors_story_view.dart (187) | 776 | ProjectContractors + ContractorDetail (story view retired) |
| widgets/documents/by_type/documents_by_type_view.dart | 406 | ProjectDocs groups |
| widgets/documents/shared/* (file_type_icon_block 130, link_type_palette 51, document_link_type 39) | 220 | ProjectDocs row / LinkDocs |
| widgets/document_link_picker_sheet.dart | 222 | LinkDocs |
| widgets/photos/diptych/photos_diptych_view.dart | 380 | ProjectPhotos Pairs view |
| widgets/photos/grid/* (photos_curated_grid 284, photo_grid_tile 164, photos_grid_filter_chips 98, photos_grid_skeleton 76, photos_summary_strip 21) | 643 | ProjectPhotos Grid view |
| widgets/photos/shared/* (photos_view_toggle 125, photo_thumb 68, photo_type_tag 52) | 245 | ProjectPhotos (segmented control, Before/After pill) |
| widgets/photo_upload_type_sheet.dart | 174 | Add photo sheet |
| widgets/phase_card.dart | 269 | PhasesEditor row (test `test/features/phase_card_test.dart` imports it) |
| widgets/journal_note_card.dart | 125 | ProjectNotes card |
| widgets/project_empty_state.dart | 187 | ProjectsEmpty |
| widgets/{budget,contractor,journal,phase_list}_skeleton.dart | 118, 107, 112, 121 | new skeletons per screen |
| providers/*.dart (budget 185, contractors 186, detail 39, documents 107, journal 82, phases 183, photos 162, projects 201) | 1,145 | keep names where possible; data access must move behind a repository interface (providers call `SupabaseService.client` directly today) |
| models/*.dart (project 174, project_budget_item 107, project_contractor 71, project_document_link 42, project_journal_note 25, project_phase 93, project_photo 74) | 586 | extend; each field used only by a later issue needs a `/// [#N]` comment |

Providers use `SupabaseService.client` inside notifiers: the repository-interface rule is not met anywhere in this feature (same as Sprint 4 started).

**Who calls into `features/projects` from outside** (grep of `lib/` and `test/`; relative imports checked):
- `lib/core/router/app_router.dart` lines 52-67 import 4 models + 12 screens; route constants at lines 174-189 (`projects`, `projectsCreate`, `projectDetail`, `projectsEdit`, `projectPhases`, `projectPhaseCreate`, `projectPhaseEdit`, `projectBudget`, `projectBudgetCreate`, `projectBudgetEdit`, `projectPhotos`, `projectNotes`, `projectNotesCreate`, `projectNotesEdit`, `projectContractors`, `projectDocuments`); route tree at ~802-960 (13 `projectId` params).
- `test/features/phase_card_test.dart` (imports `project_phase.dart`, `phase_card.dart`).
- `lib/features/documents/screens/document_detail_screen.dart:123` navigates to `AppRoutes.projectDetail` (Sprint 1 "Linked to"); `lib/features/documents/providers/document_links_provider.dart:78-89` reads `project_documents` + `projects(name)` directly. Keep the route constant and `project_documents` columns stable.
- `lib/core/widgets/status_badge.dart` doc comment references ProjectStatus (no import).
- Projects imports FROM emergency (not the reverse): `widgets/contractor_form_sheet.dart:79-108` uses `EmergencyContact` + `getContactsForPicker()` (Sprint 4 contract, must stay).
- Home / Home profile: NO import of projects. `home_profile_screen.dart:29` doc mentions "the project card" but it is omitted (FOLLOW_UPS line 108: Project card accepted as omitted until Sprint 6). No Home dashboard code reads projects yet (`lib/features/home` has none). So "project in progress" on Home is Sprint 6 work and will need `projectsProvider`/`ProjectsRepository`: fix the repository interface now.
- Maintenance does not reference projects (no `project_id` on tasks found in code; verify the column).

**Legacy behaviors to keep or fix**: free-limit check in `createProject` (keep, move server-side/RPC, kit copy "2 projects"); `AsyncLoading` after insert (fix); `project_contractors_provider` also writes `projects.contractor_ids` (retire); phase templates read via `project_phases_provider.dart:143` (keep).

---

## 8. Proposed tracks (4 tracks, disjoint file sets) and the Foundation step

### Foundation step (one agent or Claude, before the tracks; needs Caleb's OK on migrations, router, shared widgets)
1. **Migration(s)** (additive, sequential, rollback block, SQL tests in `supabase/tests/`): security ownership checks (G-security); `project_phases.planned_budget`; `project_budget_categories` + enum values `contingency`, `flooring`; item columns (`purchased_on`, `quantity`, `unit`, `unit_price`, `is_return`, `item_key`, `trip_id`) + `project_trips`; `project_contractors.phase_id` + `project_contractor_payments` + site/paperwork columns; `project_photo_pairs` + `project_photos.taken_at`; notes columns (`note_kind`, `is_pinned`, `follow_up_done_at`, `contact_id`, `document_id`); `project_steps`; `projects.project_kind`, `system_id`, `appliance_id`, `next_time_notes`; soft-delete/restore RPCs for phase, budget item, note, project (REVOKE ... FROM PUBLIC, anon; grant authenticated); `move_budget` RPC; verify `get_project_budget_summary` mirrors client rules. Run advisors afterwards.
2. **Contracts (fixed by path and signature)** in `lib/features/projects/`:
   - `repositories/projects_repository.dart` (abstract: `listProjects(propertyId)`, `watchProject`, `createProject`, `updateProject`, `setStatus`, `softDelete/restore`, `projectsForContact(contactId)`, `countActiveProjects`), `repositories/project_phases_repository.dart`, `project_budget_repository.dart` (summary, categories, items, `moveBudget`, `addExpense`), `project_contractors_repository.dart` (payments, rating), `project_photos_repository.dart` (photos, pairs, cover), `project_notes_repository.dart`, `project_documents_repository.dart` (links, missing paperwork), `project_steps_repository.dart`; plus `providers/*_repository_provider.dart` (tests override with fakes).
   - `services/project_status_service.dart`, `services/project_budget_service.dart` (pure: tone, left/over, plan curve, trip/item grouping, totals), `services/project_plan_service.dart` (templates, budget split, date arithmetic). `abstract final class`, static methods, throw.
   - Models: finalize `Project`, `ProjectPhase`, `BudgetItem`, `BudgetCategory`, `ProjectPhoto`, `PhotoPair`, `ProjectNote`, `ProjectContractor`, `ProjectPayment`, `ProjectStep` (+ build_runner).
   - Shared widgets in `lib/features/projects/widgets/shared/` (NOT core unless approved): `PhaseBar`, `BudgetBar`, `ProjectSegmentedControl` (or reuse the Aurora one), `NextStepCard`, `BudgetChart` painter, `ProjectPhotoTile` (with before/after pill).
   - New token files only inside each track: `aurora_projects_*.dart` per track.
   - Router: the paths in D15 added once by Foundation/integration, with stub screens.
   - Keep from Sprint 4: `EmergencyContact`, `getContactsForPicker()`, phone launcher, `showAddContactSheet`.
3. **Pre-flight answers needed**: D1, D2, D4, D5, D7, D15, D16 (and confirm tables above by re-querying `information_schema` before each track).

### Track A: Projects tab, new project, detail, done (5.1, 5.2, 5.3, 5.21, 5.22)
- Owns: `screens/projects_screen.dart`, `project_detail_screen.dart`, `project_form_screen.dart`, `widgets/project_empty_state.dart`, new `project_done_view`, summary card, next step card, new-project sheet; `providers/projects_provider.dart`, `project_detail_provider.dart`; `models/project.dart`, `project_step.dart`.
- Consumes (fixed): phases/budget summaries (read-only) from the repositories; navigates to B/C/D routes.
- Includes the free-limit logic and `UpgradeSheet`.

### Track B: Phases + budget (5.5, 5.6, 5.9, 5.10, 5.16)
- Owns: `phases_screen.dart`, `phase_form_screen.dart`, `phase_card.dart`, `phase_list_skeleton.dart`, `project_budget_screen.dart`, `budget_item_form_screen.dart`, `budget_skeleton.dart`; `providers/project_phases_provider.dart`, `project_budget_provider.dart`; `models/project_phase.dart`, `project_budget_item.dart`, `budget_category.dart`; `BudgetChart` painter; `project_budget_service.dart`.
- Largest track (1,219 + 481 + 462 + 455 legacy + new itemized receipt); if split, B1 = phases (5.5/5.6) and B2 = budget (5.9/5.10/5.16). Recommend splitting into B1/B2 so the 4 tracks stay balanced (then 5 tracks; or merge phases into Track A).
- Contract with A: `ProjectBudgetSummary` (spent, total, left, notPaid, overCategory) and phase list read API.
- Contract with C: AddExpense receipt attach -> doc link repository method `attachReceipt(itemId, documentId)`.

### Track C: Contractors + documents + notes (5.17, 5.18, 5.19, 5.20, 5.23)
- Owns: `project_contractors_screen.dart`, new `contractor_detail_screen.dart`, `contractor_form_sheet.dart`, `contractors/story/*` (delete), `contractor_skeleton.dart`; `project_documents_screen.dart`, `document_link_picker_sheet.dart`, `documents/**`; `project_journal_screen.dart`, `note_form_screen.dart`, `journal_note_card.dart`, `journal_skeleton.dart`; providers contractors/documents/journal; models contractor / document_link / journal_note.
- Consumes: Sprint 4 contacts pool, `DocAddFrom` (Sprint 1), AddExpense route (B) for "Other payment" and receipts.
- Supplies: `projectsForContact(contactId)` for Sprint 4's "WORK AT YOUR HOME".

### Track D: Photos (5.11, 5.12, 5.13, 5.14)
- Owns: `project_photos_screen.dart`, `photo_comparison_screen.dart`, `photo_upload_type_sheet.dart`, `widgets/photos/**`; `providers/project_photos_provider.dart`; `models/project_photo.dart`, `photo_pair.dart`; pair-maker flow (3 steps, one file set) + camera ghost overlay; cover photo setter.
- Consumes: Sprint 0 `PhotoViewer`, `photo_picker.dart`, bucket `project-photos`.
- Contract with A: `setCoverPhoto(projectId, path)`; with B: nothing; with C: `NotePhotos` read.

Disjointness check: each track owns the legacy files listed; shared contracts above are fixed by path and signature; the router and migrations belong to Foundation only; each track adds tokens only in its own new `aurora_*.dart`. Overlap risk: `ProjectDetail` (A) embeds Phases/Budget/Photos panels: A renders them from repository summaries and small panel widgets exported by B and D (`widgets/panels/phases_panel.dart` by B1, `budget_panel.dart` by B2, `photos_panel.dart` by D) with fixed constructor signatures `(Project project)`/narrow value inputs; A writes only the shell.

### Verification after merge (per CLAUDE.md sprint workflow)
`flutter analyze`, `flutter test`, `tool/check_hardcoded.sh lib/features/projects`, `tool/check_state_leaks.sh`, duplicate router paths grep, file sizes (the three 1,000+ line files must be gone), SQL tests incl. the new ownership-check test, advisors after migrations, run against the live DB (13 projects exist), full matrix before release. Record leftovers in `FOLLOW_UPS.md` (receipt OCR, reminders, History Report coupling, share).
