# Motion test checklist

The motion code ships to every account. These rows say **which seeded account puts a screen into the state that plays each animation**, where to tap, what you should see, and what Reduce Motion (RM) shows instead. Accounts come from `supabase/seed/personas.mjs` (passwords in the git-ignored `DEV_CREDENTIALS.txt`). Dev switches are under Settings → Developer (debug builds only, P0).

Each feature patch fills in its rows during its pre-flight. P11 runs the whole list on an iPhone 11 and a ProMotion phone.

## Seeded state → motion

| State needed | Account(s) | Motion IDs | Status |
|---|---|---|---|
| No home yet | `new@test.keystona.app` | C11 onboarding address | ✅ covered |
| Home but nothing else | `empty@test.keystona.app` | A10 empty arch, A8 setup progress (0 stones) | ✅ covered |
| Setup nearly done | `free@test.keystona.app`, `trial@test.keystona.app` | A8 setup progress (last stone, keystone) | ✅ covered |
| Overdue + due today | `dates@`, `away@`, `lapsed@`, `dev@keystona.app` (1 overdue) | A11 cracked stone, C1, C7, D2 | ✅ covered |
| Tasks spread over 12 months and several systems | `dev@keystona.app`: 16 tasks, Nov 2026 → Nov 2027, linked to AC, panel, dishwasher, roof, washer, range, water heater; **Jan and Aug empty** (dates shift with each reseed) | C8 Your year, D1 pick a system, C9 filters | ✅ covered (seeded Nov 20) |
| Warranties at ~45, 30, 14, 3 days | `dates@test.keystona.app`: appliances at 1, 3, 7, 14, 30, 45, 90, 365 days; documents at −30, −1, 0, 1, 3, 7, 14, 30, 45, 90, 365, 3650 | C3 countdown colors | ✅ covered (seeded Nov 20) |
| Project over budget with before/after photos and phases | `dev@` "Kitchen refresh" (19 250 / 18 000, pair, 4 phases); `edge@` "Over budget by a lot" | C2, C6, A12, D7, D6 | ✅ covered |
| Server-verified report | none seeded | A13 seal | ⚠ **gap**: check at P9 pre-flight whether a verification response exists at all |
| Free + Premium | `free@` / `dev@`, `big@`, `dates@` | D12 premium unlock | ⚠ partly: the unlock only plays after a purchase is confirmed (RevenueCat setup deferred). Replay it from the gallery until then |
| Multi-page documents | `dev@` (policy, manual, inspection: 3 pages each); `edge@` "Big manual" | D3 peek, D4 viewer | ✅ covered |
| Reminder notification → task | none | C12 | ⏸ needs Sprint 8 (notifications parked) |
| Camera / scan | any account, real device | C4, C5 | device only, no seed needed |

Seed changes go in `personas.mjs`. Reseeding (`node seed.mjs --reset --seed`) **wipes every account on the project**, so it only runs with Caleb's OK.

## Dev switches (P0, debug builds only)

| Switch | Lets you test |
|---|---|
| Replay first launch | A1 (otherwise runs once per install) |
| Force offline | A9 sync chip, D9 offline tasks, D5 waiting upload |
| Force next save / upload to fail | A3 keystone tips out, D10 upload failed, S1 rollback paths |
| Motion gallery | replay any animation on demand, Reduce Motion and flag groups toggled in place |

How each switch works (Settings → Developer, debug builds only; the row and the `/dev` routes are not registered in release):

| Switch | How to check it |
|---|---|
| Replay first launch | Tap it, then check that `first_launch_arch_seen` is gone. P2 reads the key, so the arch plays on the next cold start (nothing plays it yet in P0) |
| Force offline | Turn on: the offline banner shows and screens that read `isOnlineProvider` act offline. Turn off: back to the real connection. It does not touch the Emergency cache's own connectivity check |
| Fail next save / upload | Arms a one-shot flag and the toggle stays on until a read consumes it. Nothing reads it in P0: it is the hook P2 and P4 use. Check that it can be armed and disarmed |
| Motion gallery | Token list (tap a duration to replay it), the press, switch, pulse, chevron/expand and completion demos, and toggles for Reduce Motion, Low Power Mode and each flag group (`arch`, `blur`, `recap`, `chart`, `stagger`). With Reduce Motion on, every demo should fall back to a 150 ms fade or a jump |

## Rows (filled by each patch)

| ID | Account | Where to tap | You should see | RM shows | Patch | ✅ |
|---|---|---|---|---|---|---|
| R6 | any | Home → Emergency, then every screen under it: a shutoff, Contacts, Add contact, a contact, Insurance, Add policy | each screen is on screen at once, in and out (no slide, no fade, no parallax on the page under it); no haptic on any tap; nothing keeps moving (no pulse, no shimmer once loaded). Automated: `test/core/motion/emergency_hard_cut_test.dart` | same | P0 | |
| P0-press | any | press and hold any button, row or chip | the surface scales down to 97% in 100 ms and back on release; no dimming | scale over 150 ms | P0 | |
| P0-switch | any | Settings → a switch (or Developer) | knob slides in 220 ms, track colour changes with it | knob jumps, track fades in 150 ms | P0 | |
| P0-pulse | `dates@` (Docs, expiring soon), `free@` (Home setup) | open Docs / Home | the coral dot pulses a ring; it stops in Low Power Mode and in Reduce Motion (plain dot); it stops on a tab that is not showing | plain dot | P0 | |
| P0-cover | any, real device | swipe up to the app switcher | the app's card is solid coral, no user data. Pull Control Center down and an incoming call banner: note whether the cover flashes | n/a | P0 | |
| P0-haptic | any, real device | Documents → add a document → save | one medium tap on save (the only haptic wired in P0). Nothing in Emergency | same | P0 | |
| P0-lowpower | any, real device | turn on Low Power Mode, come back to the app | the pulse dots stop; one-shots (press, switch) still play. Turn it off and return: the dots resume | n/a | P0 | |
| C10 | `dev@keystona.app` | cold start, then open Docs and Tasks (or pull to refresh after Force offline → off) | skeleton blocks shimmer together (one sweep every 1.2 s, all in step); when data lands the skeleton fades out in 250 ms while the sections fade up 10 px one after another, 70 ms apart (header, search, then each section). A pull-to-refresh that keeps the old list does **not** replay it | static grey blocks; content crossfades in 150 ms | P3 | |
| B9 | `dev@` | Docs → Recent → swipe a row left (start away from the screen edge) | the row follows the finger, a red Delete shows (96 pt); let go past half and it stays open, less and it springs shut. Tap Delete (or swipe all the way) → confirm dialog → the row slides out left (280 ms) then the gap closes (320 ms), medium haptic; snackbar with Undo for 10 s. Undo → the row grows back and flashes lime (1.1 s). Swipe from the very left edge goes back instead | no slide; the row fades out/in in 150 ms, lime shows briefly | P3 | |
| B4 · E4 | Premium account (`dev@`) | Docs → Categories → type a name → Add | the new category grows in at the bottom of the list (330 ms), scrolls into view if needed, then its row flashes lime and fades to white (1.1 s) | fades in 150 ms with a brief lime | P3 | |
| S2 | `dev@` | delete then Undo: a project, a contractor, a journal note, a contractor payment, a budget line | each offers Undo for **10 s** (was 5 s), and Undo brings the record back after a pull-to-refresh (restored on the server, not just re-shown) | same | P3 | |
| C13 switch | any | Settings → any switch | the knob stretches toward where it's going (100 ms), then slides and shrinks back (140 ms); track colour 200 ms | knob jumps, colour fades 150 ms | P3 | |
| C13 segments · chips | `dev@` | Home → This week panel segments; Projects → new project "What kind" chips | the ink pill glides and resizes to the tapped option (250 ms); labels swap colour quickly. Chips that wrap onto a second line crossfade instead of gliding | pill moves at once | P3 | |
| C13 stepper | any | Home profile → Edit home → bedrooms +/−; a project's budget expense amount stepper | the number rolls one digit up when it goes up, down when it goes down (300 ms); the tapped button squeezes (88%). Bathrooms (2.5) stays plain text | number changes at once, no squeeze | P3 | |
| C9 | `dev@` "Kitchen refresh" | Project → Documents → tap Receipts, then All | non-matching rows fade and shrink (150 ms); matching rows slide up into place 30 ms apart (400 ms); All reverses it. Nothing jumps | rows crossfade | P3 | |
| A10 | `empty@test.keystona.app` | Docs tab (and any other empty list) | the kit's icon circle is replaced by a dotted arch whose dashes slowly march, with a coral ghost keystone bobbing (2.4 s loop); stops on a hidden tab and in Low Power Mode. **Emergency empty states keep the icon** (R7) | still arch, keystone raised | P3 | |
| A6 | any | any form (task, appliance, project, note…) → clear a required field → tap Save | Save stays tappable; the field outlines red with one line of help, shakes (300 ms, ±8/6/2 px) with a warning haptic, and scrolls into view. No save happens, no arch. Emergency forms (contact, insurance): outline + help only, no shake or haptic | outline + help, no shake | P3 | |
| D5 | `dev@keystona.app` | Docs → + → pick a large photo or PDF → fill → Save | the file card's thumbnail fills with lime from the bottom as bytes really leave (slow on a big file, not stepped); the bar follows; Save shows the arch, then Saved holds ~0.7 s before the screen closes | fill and bar jump to each value | P4 | |
| D10 | `dev@` | Settings → Developer → Force next upload to fail → Docs → + → Save | one shake; the bar turns amber where it stopped; "Couldn't upload. Check your connection." and Try again slide in; Try again uploads in place and the file card flashes lime | no shake, row appears at once | P4 | |
| C4 | any, real device | Docs → + → Scan → hold over a page, then shoot | corners hunt while no page is found, then snap lime; shutter flash over the frame; the shot straightens (450 ms) and fades; after Save the page flies (small) to the Docs tab icon, the icon bumps and an ink count badge pops; the badge clears when Docs shows. A library/Files pick or a failed save: no fly, no badge | corners still, no flash, cut to the result; badge only, no fly or bump | P4 + P11 | |
| C5 | any, real device | scan a receipt or warranty → wait for the reading card | nothing moves until OCR answers; then each found value lights lime and slides in with a READ tag, 450 ms apart; "Check what we found" enables after the last | values crossfade in together | P4 | |
| C4 landing | `dev@` | upload any document, come back to Docs | the new row in Recent flashes lime and fades to white (1.1 s) | brief lime fade | P4 | |
| C3 | `dates@test.keystona.app` | Docs → Expiring soon (and the Docs tab card) | day chips roll to their count the first time they show; tone follows the kit (coral ≤ 30 d, amber ≤ 90 d) with words; the category icon tile wobbles once (bell) for each document ≤ 30 d, once per session | numbers static, no wobble | P4 | |
| D4 | `dev@` (policy, manual, inspection: 3 pages) | open a multi-page document | pinch zooms around your fingers; double-tap zooms 2× there, double-tap again springs back to fit; swipe pages, the active dot stretches and "2 of 3" updates; swiping is locked while zoomed | zoom snaps without the spring | P4 | |
| D3 | `dev@` | Docs → Recent (or search results) → long-press a row; keep holding | the list blurs and a preview grows from the row (thumbnail first, then the page); keep holding ~1 s → firm tap, it grows to full screen and opens the viewer; let go early → it shrinks back into the row. Background the app with a peek open → the peek is gone | dim scrim, preview fades in/out | P4 | |
| C1 | `dates@` / `dev@` (1 overdue) | Home → overdue card → tap the check | circle pops and the title strikes (success haptic); a lime pip arcs into the Health score; the score rolls and a lime +N chip pops; then the row folds away. On the Tasks tab: check, strike and fold only, then the quick-done sheet. Force next save to fail → the row comes back | no pip, score changes at once, row disappears | P5 | |
| C7 | `dev@` | Tasks → swipe a task right; then another left | right: lime Done grows, the icon pops past the line (tick), the row flies off, the list closes, Undo for 5 s. Left: amber Snooze, the row springs back, "Snooze until…" sheet; pick a day → the row shows the new date in amber | row disappears / no spring | P5 | |
| D2 | `dev@` | Tasks → long-press a task row | row squeezes then lifts to 103% with a shadow (light haptic); the list behind blurs; the menu grows from the row | dim scrim, menu fades in | P5 | |
| D9 | `dev@` | Settings → Developer → Force offline → Tasks → check off two tasks → turn Force offline off | no sheet offline; each row strikes and shows "Done · will sync when you're online" with three waiting dots; back online a pill **above the tab bar** (12 pt sides, just above the bar; not inline at the top of Tasks) says "Back online · syncing N changes", rows turn to lime checks one by one (300 ms apart) and fold; "All synced" shows briefly | dots static, checks crossfade | P5 + P11 | |
| C8 | `dev@keystona.app` | Tasks → See all (All tasks) | 12 bars rise one after another (35 ms apart, small overshoot), then counts fade in; tap a month → bar fills navy, letter bold, list slides from that side (360 ms, tick); swipe the list → it follows your finger and snaps, the chart follows; Jan and Aug say "Nothing due this month." | bars at full height, list jumps | P5 | |
| D1 | `dev@` | All tasks → tap "Search or pick a system" → pick a system → × | systems drop in with counts (50 ms apart); picking makes a chip, bars re-count one after another, the list jumps to the next month with that system; × grows everything back | lists change at once | P5 | |
| D12 | any (debug) | Settings → Developer → Motion gallery → Premium unlocked (RevenueCat not set up) | each lock lifts, tilts and turns into a lime check 280 ms apart, names go navy; "PREMIUM IS ON" chip, then the renewal date. No confetti. An account that is already Premium never plays it | locks crossfade to checks | P9 | |
| C6 | `dev@` "Kitchen refresh" | Project → Photos → open the before/after pair → drag the handle; double-tap | the wipe follows the finger 1:1 and stays where you let go; a light tick at each end; double-tap glides it back to the middle | double-tap jumps | P7 | |
| D7 | `dev@` "Kitchen refresh" | Project → Phases → Reorder → hold a phase and drag | the row lifts to 104%; others step aside with a tick per slot; release settles and renumbers; lime "Order saved · dates shifted" for 3 s | no lift scale | P7 | |
| C2 | `dev@` "Kitchen refresh" / `edge@` "Over budget by a lot" | Project → Budget → add an expense | the bar grows to the new amount and the total counts up (500 ms); crossing the budget fades the bar to coral (kit) and the "$X over" chip pops in. The receipt doesn't fly into the bar yet | values change at once | P7 | |
| D6 | any | Projects → New project → change "What kind" | the "Start with these phases" rows drop in 140 ms apart | rows crossfade | P7 | |
| A7 | `dev@` | Home → pull down slowly, then release | four stones appear one by one as you pull (light tick each), the coral keystone appears at the trigger point; on release it bobs while loading, then drops, bounces and locks **lime with an olive edge** with a firm tap. With Force offline / a failing refresh it drops coral, no lock tap. | "Updating…" text, no arch | P6 | |
| A8 | `empty@` (then `free@`/`trial@` for the last step) | Home → setup guide → finish a step and come back with Home on screen | that step's bar segment lays in (fade + small side slide, 280 ms) and its circle's check pops; on the last step the final segment drops from above and bounces, then "Your home is set up." rises 16 px with a success tap. A step finished while Home is off screen just shows the new state | end state at once | P6 | |
| A9 | `dev@` | Developer → Force offline → Home → Mark done on a task → turn Force offline off | a pill "On your phone" with a gray floating keystone appears left of the bell; when the queue drains the keystone turns coral and drops, the label reads "All synced", holds, and the pill fades. A rejected entry shows "Couldn't sync" in amber words instead | text only | P6 | |
| A11 | `dates@` / `dev@` | Home with overdue tasks → Mark done | the Maintenance ring rests dimmed while anything is overdue; when a pillar's number goes up its ring lifts 4 px and settles and a ripple pulses out from the rings; the score rolls with "+N". First open of Home plays nothing | dim applies at once, no lift/ripple | P6 | |
| C1-P6 | `dates@` / `dev@` | Home → Mark done on "Do this next"; on an account with exactly 2 overdue, Mark done on one | a lime pip flies from Mark done into the Health card, and the card pulses (2.5 %) when it lands. With 2 overdue the done row folds away first, then the card turns into "Do this next" | no pip, no pulse | P6 | |
| A7-P11 | `dev@` | pull down on: Projects, a project, Next steps, Photos, Done, Finished projects, Phases, Budget, a project's Documents page and its document sheet; Settings → Notifications, Export; Premium; Plan; Report preview | the same arch as Home on each (stones per pull, keystone, lime/olive lock); the list keeps its layout. **Emergency contacts, a contact and Insurance keep the plain spinner (R6)**. Android: no pull (clamping scroll), note only | "Updating…" text, no arch | P11 | |
| D5-banner | `dev@` | Settings → Developer → Force offline → Docs tab; then Home, Tasks (empty queue), Projects | Docs: a pill above the tab bar "Offline · uploads will finish when you’re back". Home and Projects show only their kit inline banner, Tasks with nothing queued shows none (never two offline messages). Open Emergency from Home while offline: the pill is gone at once (hard cut) and comes back after | pill appears without sliding | P11 | |
| O4 | any | open any sheet (e.g. Docs → +), drag it down a little and let go; then drag hard and flick down | a short drag springs back open with the finger's speed (no stiff ease); a flick dismisses. Opening a sheet from a button looks the same as before | fade, no spring | P11 | |
