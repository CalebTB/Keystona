# Keystona — Motion Spec & Patch Plan

**Status:** accepted for build, Nov 20, 2026 (decisions below). Retrofit plan: Sprints 0–7 and 9 are already built, so motion goes in as patches over existing screens.
**Covers:** every animation designed so far, the rules they share, and an order to build them in, patch by patch. Each animation is checked for performance, security and smoothness.
**Sources:**
- *Keystona logo & launch motion* canvas: pages 2 "The arch", 4 "Screen transitions", 5 "Moments & micro-motion", 6 "More moments"
- *Aurora storyboard*: page "Next · Bring it together", boards 11.0b and 11.1–11.6
- `claude/Keystona_Implementation_Notes.md`
- `claude/Keystona_Capture_And_Links_Proposal.md`
- **In the repo:** this spec is `design/Keystona_Motion_Spec.md`; every board's source is in `design/motion/<Board>.dc.html`, with key frames in `design/motion/frames/<Board>_<ms>ms.png`. See §2.0 and `design/motion/README.md`.

### Decisions (Caleb, Nov 20, 2026)

1. **Aurora naming.** The spec's `Ks*` names map to the app's Aurora names. Tokens live in `lib/core/theme/aurora_motion.dart`; the engine (haptics, Reduce Motion scope, arch geometry and painter, routes) lives in `lib/core/motion/`. Every animation that existed before this spec is rebuilt on these tokens (no legacy curves, no per-feature duration classes).

   | Spec name | In the app |
   |---|---|
   | `KsMotion` (tokens, `.of(context)`) | `AuroraMotion` |
   | `KsHaptics` | `AuroraHaptics` |
   | `KsLoader` · `KsShake` · `KsFlash` · `KsOdometer` · `KsEmptyArch` · `KsSyncChip` | `AuroraLoader` · `AuroraShake` · `AuroraFlash` · `AuroraOdometer` · `AuroraEmptyArch` · `AuroraSyncChip` |
   | `KsSaveButton` / `KsButton(loading:)` | the existing `SaveButton` / `PrimaryButton(loading:)` |

2. **§6 defaults accepted, provisionally.** They may change once seen on a device, so each one is a single token or constant.
3. **Undo:** 5 s for everyday actions, **10 s after a delete** (`undoDelete`, from the ConfirmDelete storyboard, decided Oct 20).
4. **Parked:** P8 (capture needs a `record_links` backend) and P10 (native widgets, after Sprint 8).
5. **Flags:** there is no feature-flag system yet. The kill switch (§1.3) reads a `MotionFlags` interface with a local all-on default until a remote source exists.

**Agents:** `flutter` (most of it), `integration` (routes, deep links, Home tab), `supabase` (optimistic writes and Undo), `qa` (perf gates and goldens). Widgets (Patch 10) are native Swift.

---

## 0 · The rules every animation follows

| # | Rule |
|---|---|
| R1 | **Things go back the way they came.** Push slides in from the right and back slides out to the right. A sheet rises and drops. A card grows into a page and shrinks back into the same card. |
| R2 | **One thing leads.** Only one element moves first. Anything else follows it or fades. |
| R3 | **Arrivals ease out; exits ease in and run about 20% quicker.** |
| R4 | **Everything can be grabbed mid-way.** Swipe back, drag a sheet down, scrub before/after. A gesture's release velocity feeds a spring, so nothing jumps. |
| R5 | **Confirm in place.** Use a lime flash on the row or a lime ✓ in the button. No success pop-ups and no confetti. |
| R6 | **Emergency screens never animate.** Hard cut (0 ms), no haptics, no arch. A test enforces this (P0). |
| R7 | **The arch appears only where it was approved:** launch, loader, pull to refresh, sync chip, empty states, setup progress, the Home Health card, the report seal, and the Save button when a save completes. **Never:** checkboxes, tab bar, other buttons, list rows, icons inside other UI, Emergency. |
| R8 | **Reduce Motion:** every animation becomes a 150 ms crossfade. The finished state stays visible (e.g. the full arch). Gesture-driven motion (swipe back, sliders) still tracks the finger. |
| R9 | **Never wait on the network to respond.** Every touch shows feedback within 100 ms. Network results arrive afterwards, see S1. |
| R10 | **Color meaning doesn't change in motion.** Coral = act now, cobalt = action or progress, amber = soon, lime/olive = done or a win. No tinted fills mid-animation. |

---

## 1 · Foundation (`lib/core/motion/`)

### 1.1 Tokens: `KsMotion` (the only place durations and curves live)

| Token | Value | Used by |
|---|---|---|
| `press` | 100 ms, scale 0.97 (buttons) / 0.96 (circle buttons) | every tappable |
| `tab` | 200 ms crossfade + 8 px rise, no slide | tab switch |
| `push` / `pop` | 350 / 300 ms | CupertinoPageRoute |
| `cardGrow` / `cardShrink` | 450 / 350 ms | OpenContainer |
| `sheetIn` / `sheetOut` | 420 / 280 ms | sheets, capture |
| `step` | 320 ms horizontal | multi-step forms |
| `search` | 300 ms | search takeover |
| `dialog` | 200 ms from 94% | destructive confirms |
| `row` | 300 ms | insert / remove |
| `flash` | 1000 ms lime fade | "just added / saved" rows |
| `undo` / `undoDelete` | 5000 ms / 10000 ms window | snackbar with Undo / Undo after a delete |
| `shake` | 300 ms, ±8 / ±6 / ±2 px | invalid field |
| `buttonSpinnerDelay` | 300 ms | loader appears in a button only after this |
| `fade` | 150 ms | Reduce Motion fallback |
| `out` | `Cubic(0.2, 0.8, 0.2, 1.0)` | arrivals |
| `inn` | `Cubic(0.4, 0.0, 1.0, 1.0)` | exits |
| `spring` | `SpringDescription(mass: 1, stiffness: 380, damping: 30)` (critically damped feel) | gesture hand-off, sheet snap |
| `springBouncy` | `stiffness: 420, damping: 18` | keystone drop, chip pop: small overshoot only |

| `overshoot` | `Cubic(0.2, 1.25, 0.35, 1.0)` | pops and keystone drops (the boards' small overshoot) |

Rule: **no literal `Duration(…)`, `Curves.…`, `Cubic(…)`, `SpringDescription(…)` or `HapticFeedback.…` outside `lib/core/theme/` (and `lib/core/motion/haptics.dart` for haptics).** `tool/check_hardcoded.sh` enforces it.

### 1.2 `KsHaptics`: one map, aligned to the frame

| Moment | Haptic |
|---|---|
| tab change, chip / segment pick, month pick, reorder step | selection tick |
| sheet snaps open, long-press recognized (task row) | light |
| long-press a **tab** → capture | medium |
| each arch stone laid | light tick |
| keystone locks, save complete | firm tap / success |
| invalid field, keystone tips out | warning |
| delete confirmed | medium |
| Emergency | **none** |

- Success and warning need `UINotificationFeedbackGenerator`, via a small platform channel or a vetted plugin. Plain `HapticFeedback` only covers impact and selection.
- Fire the haptic from the controller's status or interval callback at the frame the visual lands, not from the tap handler.
- Throttle to one haptic every 50 ms; stones at 70 ms apart pass.

### 1.3 Reduce Motion and the kill switch
- `KsMotion.of(context)` reads `MediaQuery.disableAnimationsOf(context)`; iOS Reduce Motion maps to it. Every widget asks this one object, never MediaQuery directly.
- **Remote kill switch:** for each heavy group (`arch`, `blur`, `recap`, `chart`, `stagger`), a feature flag can drop that group to the Reduce Motion path for a device class that janks. Flags come from a `MotionFlags` interface; until a remote flag system exists it is a local all-on default (see Decisions).
- **Default if flags are unreachable: animations on.** The off path is only a fade, so it's safe either way.

### 1.4 Perf harness (built in P0, used by every patch)
- `integration_test` + `binding.watchPerformance()` for each animation scenario. Release-like profile build, run on a real device.
- `SchedulerBinding.addTimingsCallback` collects `FrameTiming` in debug overlays and QA builds.
- **Golden frames:** `FakeAsync` / `tester.pump(Duration)` to fixed timestamps (e.g. arch at 0, 210, 400, 740 ms) so motion regressions show up in review.

---

## 2 · Catalog

Each row: **ID · name · what happens (timing) · how to build it · perf and smoothness notes · Reduce Motion · patch.** Board references are on the canvases listed at the top.

### 2.0 · Board map (ID → file in `design/motion/`)

Open a board in a browser to watch it loop. Read its CSS keyframes for exact timing: a keyframe at *p*% of an animation lasting *D* s happens at *p* × *D* ms into the loop. Frames are named by milliseconds into the loop, and the caption strip under each phone says what that stage is.

**This spec wins over a board.** Boards are timing and feel references. Where a board and this spec differ (e.g. the §6 open decisions), build what the spec says. Never port the HTML or CSS. Rebuild in Flutter with `KsMotion` tokens.

| IDs | Board file(s) |
|---|---|
| Arch geometry (P2) | `Arch.dc.html` (parametric stones, keystone, ring), `ArchMaster.dc.html` (construction and sizes; its arches render only on the canvas) |
| A1 · A2 · A3 + A4 | `MoFirstLaunch` · `MoEveryday` · `MoLoader` (includes the in-button version) |
| A5 + A6 + B8 | `TrValidate` (shake on a bad field, the arch locks in Save, "Saved" letters, back). Key frames: 04000 / 04300 / 04450 / 04700 / 05100 ms |
| A7 · A8 · A9 · A10 | `MoPull` · `MoSetup` · `EvSync` · `EvEmpty` |
| A11 · A12 · A13 | `MoHealth` · `MoReveal` · `MoSeal` |
| R7 checks | `EvCheck` (plain checkbox, no arch) · `EvTab` (plain Home tab icon) |
| B1 · B2 · B3 + B4 · B5 · B6 | `TrPush` · `TrHero` · `TrSheet` · `TrSteps` · `TrTabs` |
| B7 · B9 + B11 · B10 | `TrSearch` · `TrDelete` · `TrEmergency` |
| §1 numbers | `TrSystem` (the rules and numbers sheet; static) |
| C1 – C13 | `MmHealth` · `MmBudget` · `MmWarranty` · `MmScan` · `MmSmartScan` · `MmBeforeAfter` · `MmSwipeTask` · `MmCalendar` · `MmFilter` · `MmSkeleton` · `MmOnboard` · `MmNotify` · `MmControls` (in ID order) |
| D1 – D14 | `MxPickSystem` · `MxContextMenu` · `MxPeek` · `MxViewer` · `MxUpload` · `MxNewProject` · `MxReorder` · `MxPhotoDay` · `MxOffline` · `MxFailed` · `MxRecap` · `MxPremium` · `MxWidget` · `MxHealthChart` (in ID order) |
| E1 · E2 · E3 | `LongPressCapture` · `PlusPlacement` (static) · `CaptureFound` |
| E4 · E5 · E6 | lime flash as in `TrSheet` · `ThingFurnace` (filter chips) · `WeeklyNote` (check-offs) |

### A · Brand: the arch (logo canvas p.2; transitions p.4 for Save)

| ID | Animation | What happens | Build | Perf / smoothness | RM | Patch |
|---|---|---|---|---|---|---|
| A1 | **First launch** (once per install) | Board timing 1:1 (Caleb, Nov 20): the launch screen's still arch lifts away (250 ms), then piers rise → stones laid in pairs, outer pair first → keystone drops with a small bounce and ring → wordmark, then tagline, fade up (~2.5 s) → the arch + wordmark + tagline group holds ~1.2 s → fades into the app. Starts only once frames run smoothly (capped at 800 ms) | `ArchPainter` (CustomPainter) + one `AnimationController` with `Interval`s | Paths precomputed once from `ArchGeometry`. Wrap in `RepaintBoundary`. Session restore runs in parallel and is **never blocked**; a tap skips to the end | finished arch, fade in | P2 |
| A2 | **Every open** | ~0.9 s. The iOS launch screen is the still first frame (coral, arch, keystone lifted) → keystone drops and locks → zoom through the opening into Home | same painter; zoom is a `Transform.scale` on the Home layer | Home must have its first frame ready behind it. If data isn't ready, zoom into Home's skeleton, never a blank. Cap at 900 ms even on slow cold starts | fade to Home | P2 |
| A3 | **Keystone loader** (replaces every spinner) | Loading: keystone floats above the gap. Done: drops in, turns lime. Couldn't load: wobbles, tips out, "Try again" | `KsLoader(state)` | The float loop stops when not visible (`TickerMode`) | static arch + text | P2 |
| A4 | **In-button loader** | Three-piece arch inside the button, only after 300 ms | `KsButton(loading:)` | No layout shift: the button width stays fixed | static | P2 |
| A5 | **Save completes with the arch** | **Valid save only.** Stones build 70 ms apart → keystone drops (~400 ms from tap to lock) → lime circular wash fills the button (~340 ms) while the arch goes olive with a 4 px / 106% hop → "Saved" rises one letter every 60 ms starting at the lock, no pause | `KsSaveButton`: one controller; wash = `ClipPath` circle; letters = 5 `SlideTransition`s on intervals | Triggered by server ack or a durable local write (S1). The text glyphs are pre-laid-out so no relayout happens mid-animation | button turns lime + "Saved" fades | P2 |
| A6 | **Invalid field** (stays plain) | Field shakes 300 ms, red outline, one line of help, **no arch** | `KsShake` | Transform only | outline + text, no shake | P2 |
| A7 | **Pull to refresh** | Pulling lays the stones one by one, and the keystone appears at the threshold. On release it floats while loading, then drops and locks | `CupertinoSliverRefreshControl` with a custom builder | Driven 1:1 by the pull; tick haptic per stone | standard spinner-free text "Updating…" | P6 |
| A8 | **Setup progress** | Each setup step lays one stone; the last drops the keystone; lime "Your home is set up" card | `ArchPainter(progress:)` | — | static arch at progress | P6 |
| A9 | **Sync chip** | Offline: "On your phone" with a gray keystone floating. On server ack: keystone drops coral, "All synced", chip fades | `KsSyncChip` bound to the offline queue | Reflects **real queue state only** (S1) | text only | P6 |
| A10 | **Empty states** | Dotted arch, ghost keystone gently bobbing, "Lay the first stone" | `KsEmptyArch` | Bob paused offscreen; 1 loop / 2.4 s | static | P3 |
| A11 | **Home Health arch** | Five stones = Heat & air, Water, Safety (keystone), Roof & outside, Power & appliances. Overdue → that stone dims with a crack; done → stone lifts, settles, ring pulses, score ticks up | `HealthArch` painter | Repaint only the changed stone region | static state | P6 |
| A12 | **Project before/after doorway** | Photos inside an arched doorway; keystone drops, then the after photo wipes down from it with a lime edge | `ClipPath` arch + wipe | `precacheImage` both photos at display size first | crossfade | P7 |
| A13 | **Report seal** | Pages stack, coral seal stamps the cover ("KEYSTONA · VERIFIED HOME RECORD"), keystone drops last | painter + scale/opacity | Shown **only** when the server says the report is verified (S6) | static seal | P9 |

### B · Screen transitions (logo canvas p.4)

| ID | Transition | Build | Notes | Patch |
|---|---|---|---|---|
| B1 | Push / swipe back | `CupertinoPageRoute` | edge swipe tracks 1:1; release velocity decides | P1 |
| B2 | Card grows into its page | `OpenContainer` (`animations`) | 450 / 350 ms; closes into the **same** card (R1) | P1 |
| B3 | Sheet with the page sinking behind | `modal_bottom_sheet` / custom route | 420 in / 280 out; drag-to-dismiss with velocity | P1 |
| B4 | Form sheet saves into the list | sheet out + B9 row insert + lime flash | the new row is the one that leads | P3 |
| B5 | Multi-step form | `PageView` / `SharedAxisTransition` | 320 ms; back = reverse direction | P1 |
| B6 | Tab switch | `IndexedStack` + `FadeTransition` | 200 ms, 8 px rise, selection tick; tab state kept | P1 |
| B7 | Search takes the screen | custom route | 300 ms; the field moves up, the list fades | P1 |
| B8 | Validate → save → go back | A6 / A5 then B1 pop | pop starts only after "Saved" finishes (~700 ms total) | P2 |
| B9 | Swipe to delete → confirm → Undo | `Dismissible` + `showCupertinoDialog` + snackbar | dialog only for destructive confirms; 5 s Undo (S2) | P3 |
| B10 | **Emergency is a hard cut** | `PageRouteBuilder(transitionDuration: Duration.zero)` | no haptics; enforced by a test | P1 |
| B11 | Dialog | `showCupertinoDialog` | 200 ms from 94% | P1 |

### C · Moments & micro-motion (logo canvas p.5)

| ID | Moment | What happens | Build / perf notes | Patch |
|---|---|---|---|---|
| C1 | **Home Health goes up** | check a task → circle fills, title strikes (200 ms, success haptic) → lime pip arcs 550 ms into the Health card → score rolls like an odometer (600 ms) with a +4 chip → done row folds away (350 ms) | Pip = an `Overlay` entry on a quadratic path. Odometer = `KsOdometer` (clipped column, transform only). The score comes from the server RPC: animate to the returned value; if it fails, roll back (S1) | P5 |
| C2 | **Receipt into the budget** | receipt shrinks into the end of the bar (500 ms); bar grows; total counts up; over → bar and total turn amber + "$X over" chip | budget screens only; money **never** on the report | P7 |
| C3 | **Warranty countdown** | day chip rolls; gray → amber at 30 d (bell rings once) → deeper amber 14 d → coral 3 d with Upload renewal / Let it end | state is driven by date math, not by timers | P4 |
| C4 | **Doc scan** | corners hunt then snap lime → soft shutter flash → page straightens (450 ms) → flies into the Docs tab (bump + badge) → new row flashes lime | camera preview at native rate; the fly uses a downscaled snapshot, never the full-res image | P4 |
| C5 | **Smart Scan reading** | one soft scan line; each found value lights lime and travels to its field 450 ms apart; READ tag per field; button enables when all are read | values animate only once OCR returns; no fake "reading" while waiting on the API (S7) | P4 |
| C6 | **Before / after slider** | handle wipes 1:1; light tick at each end; stays where released; double-tap centers | `ClipRect` with width fraction; images precached | P7 |
| C7 | **Swipe tasks** | right = lime Done (icon pops past the threshold, haptic), row flies off, list closes, Undo 5 s. Left = amber Snooze; row springs back, "Snooze until…" picker; row shows the return date in amber | `Dismissible`-style custom gesture with a spring on release | P5 |
| C8 | **All tasks · Your year** | 12 bars rise 35 ms apart with a slight spring, counts fade in; tap a month → bar fills navy, letter and count go bold, list slides to it (later months from the right, earlier from the left, 300 ms, tick); swiping the list moves 1:1 and snaps, and the year follows; long jumps slide from that direction; empty month → "Nothing due this month." | One controller + `Interval` for the 12 bars (not 12 controllers). List = `PageView` | P5 |
| C9 | **Filters** | matching rows slide to their new slots in date order (400 ms, 30 ms stagger); others fade; reverse on All; **never re-render with a jump** | `ImplicitlyAnimatedList`-style diff with stable keys; stagger capped at the first 8 visible rows | P3 |
| C10 | **Loading** | skeletons match the layout and shimmer; content fades up block by block (70 ms stagger); large title tucks into the nav bar | one shared shimmer controller for the screen (not per block) | P3 |
| C11 | **Onboarding address** | type → suggestions → pick → map zooms (700 ms), pin drops with a bounce → house card rises, facts fill 180 ms apart with a county-records tag → "That's my home" goes lime, next progress segment fills | map tiles prefetched for the picked point before the zoom | P6 |
| C12 | **Reminder → task** | iOS banner; tapping grows it into the task (450 ms) with two soft lime pulses; Mark done → lime with the next due date | deep link validated first (S4) | P5 |
| C13 | **Controls** | switch knob stretches then slides (220 ms); chips and segments glide (250 ms); stepper digits roll toward the change; buttons squeeze | everything answers in under 250 ms with no network wait | P3 |

### D · More moments (logo canvas p.6)

| ID | Moment | What happens | Build / perf notes | Patch |
|---|---|---|---|---|
| D1 | **Pick a system (All tasks)** | search drops systems with counts (50 ms stagger); pick → chip; bars re-count one after another; list jumps to the next month with that system; × grows everything back | reuses C8 controllers | P5 |
| D2 | **Long-press a task** | squeeze → lift to 103% with shadow (light haptic) → rest blurs → menu grows from the row; result written on the row in amber | **One** `BackdropFilter`; sigma ≤ 12. Disabled by the `blur` flag → dim scrim instead. ⚠ menu items conflict, see §6 | P5 |
| D3 | **Peek a document** | long-press grows a preview over a blurred list; press harder pops to the full viewer; Back shrinks into the row | preview uses the thumbnail first, then swaps to a decoded page at display size. Privacy: S5 | P4 |
| D4 | **Viewer** | pinch zooms around the fingers; double-tap springs to fit; swipe pages with stretching dots and "x of n" | `InteractiveViewer`; pages decoded lazily ±1 | P4 |
| D5 | **Uploads** | progress fills the thumbnail with lime; offline banner above the tab bar; a waiting upload keeps its percent in amber and resumes by itself | progress from real bytes sent | P4 |
| D6 | **New project** | phases drop into a timeline 140 ms apart; budget ring draws Labor / Materials / Cushion; the one next action rises last | single controller | P7 |
| D7 | **Reorder** | hold lifts to 104%; others step aside 220 ms (tick per step); release settles and renumbers; lime "Order saved · dates shifted" | `ReorderableListView` with a custom proxy decorator | P7 |
| D8 | **Photo day** | each shot drops onto a stack with a lime count; Done flies the stack into the gallery and fans it into today's row | thumbnails only in flight | P7 |
| D9 | **Offline tasks** | check things off; each change shows three waiting dots; on reconnect they sync one by one to lime checks; banner says All synced | bound to the real queue (S1) | P5 |
| D10 | **Upload failed** | one shake, amber bar + reason, Try again / Save for later slide in; retry in place, lands with a lime flash | reason text is generic, no server internals (S8) | P4 |
| D11 | **Your home's year (recap)** | five story slides with progress segments: coral opener with the arch building, tasks count-up, lime "jobs you did yourself", biggest project before/after wipe, Home Health line, then Share / Save as image. No money anywhere | share image rendered on device (S9). Preload the next slide's images | P9 |
| D12 | **Premium unlocked** | each lock pops into a lime check 280 ms apart; "Premium is on" chip; renewal date. No confetti | runs only after the server confirms entitlement, not on the StoreKit callback alone (S10) | P9 |
| D13 | **Widgets** | Home Screen widget marks today's task done (lime check, strike, "Nothing else today", Health rolls up); lock screen Health ring + Next widget | native WidgetKit + App Intents; see P10 and S3 | P10 |
| D14 | **Home Health chart** | line draws in 1.2 s, points pop behind it (amber dips, lime today); tap a point → dark tooltip for that month; "What moves it" list | path precomputed; draw via `PathMetric.extractPath` | P9 |

### E · Bring it together (storyboard page "Next · Bring it together")

| ID | Moment | What happens | Build / notes | Patch |
|---|---|---|---|---|
| E1 | **Long-press a tab → capture** (11.0b) | hold Home / Docs / Tasks / Projects 500 ms: icon sinks to 92%, cobalt ring fills → medium haptic → capture sheet rises 420 ms; Home steps back to 92% (page-sheet); **tab doesn't switch**; `For:` chip pops; on Tasks, "Type a task" glows lime. Swipe down drops it in 280 ms. Settings does nothing. Moving 10 pt cancels | `KTabBar.onLongPressTab` + `openCapture()` per the proposal. The ring is a `CustomPainter` arc. ⚠ the 100 ms haptic → sheet gap is an open call, see §6 | P8 |
| E2 | **Top-right +** | press 100 ms → same sheet | `KCaptureButton` | P8 |
| E3 | **Filed in N places** | Save → lime card "Filed in N places" with a link per place, plus Undo | only after `set_record_links` returns (S1). Undo calls the server, not just the UI (S2) | P8 |
| E4 | **Just added** | destination screens show the new record with a 1 s lime flash | shared `KsFlash` | P3 / P8 |
| E5 | **Item page filters** | filter chips re-sort the timeline the same way as C9 | reuse C9 | P8 |
| E6 | **Weekly note check-off** | check a row → lime fill → Health ticks (e.g. 82 → 83) and the season count (4 → 5 of 7) | reuses C1 odometer + server score | P9 |

---

## 3 · Performance

**Targets** (verified on a real device in profile mode, every patch):

| Device class | Target | Gate |
|---|---|---|
| ProMotion (iPhone 13 Pro and later) | 120 fps | p95 frame build + raster **< 8 ms** during the scenario |
| 60 Hz baseline (oldest supported iPhone; assumed iPhone 11 — confirm) | 60 fps | **no frame over 16 ms**; at most 1 over 12 ms per scenario |
| Launch (A2) | first frame of Home behind the arch | the arch must not add more than 0 ms to "time to Home data", since it runs in parallel |

**Techniques** (the `flutter` agent applies these everywhere):
1. **Animate only transform and opacity.** Use `FadeTransition`, `ScaleTransition` and `SlideTransition`, never the `Opacity` widget or animated padding, height or width in lists. For collapse, use `SizeTransition` inside `ClipRect` on one row only.
2. **`AnimatedBuilder` with a `child:`** so only the moving part rebuilds. No `setState` on a screen per frame.
3. **One controller per moment, with `Interval`s for staggers.** C8 is one controller, not 12. Cap staggers to the first ~8 visible items; the rest appear without delay.
4. **`RepaintBoundary`** around every painter (arch, odometer, ring, chart) and around any list row that animates.
5. **Painters:** build Paths once from `ArchGeometry`. `shouldRepaint` returns true only when progress changes. No allocations inside `paint()`.
6. **Blur is rationed:** at most one `BackdropFilter` on screen (D2, D3). Sigma ≤ 12. Never inside a scrolling list. The `blur` flag swaps it for a 35% ink scrim.
7. **Images:** `precacheImage` before any animation that shows a photo (A12, C6, D11). Decode at display size (`cacheWidth`). Flying images use thumbnails.
8. **Tickers stop when hidden:** `TickerMode` for tabs in the `IndexedStack`; looping animations (A3 float, A10 bob) pause offscreen and when the app is backgrounded.
9. **Impeller** (the iOS default) avoids most first-run shader jank. Still run each new painter once in the gallery screen during QA to catch slow first frames.
10. **Optimistic and local first:** animations start from local state immediately (R9), and network results reconcile afterwards (S1).
11. **Memory:** every controller is disposed. A widget test checks that no tickers are active after the route pops.
12. **Battery:** no infinite animation runs while its screen isn't visible. In Low Power Mode, read through a small platform channel, loops (A3, A10) pause, and one-shots still play.

---

## 4 · Security & privacy in motion

| # | Risk | Rule |
|---|---|---|
| S1 | **Animation says "done" when the server said no.** | Success motion (A5 Saved, C1 score roll, A9 All synced, E3 Filed, D9 lime checks) plays only after a server success **or** a durable local write that is queued for sync. The two look different: "Saved" vs "Done · will sync". On a later server failure, play the rollback (row returns, amber "Couldn't sync · Try again"). The Health score always comes from `get_home_health_score`; the odometer animates toward the server's number. |
| S2 | **Undo that only hides.** | Undo restores through the API (`restore_*` RPCs; `set_record_links` back to the previous set once P8 lands). It's authorized by RLS like any write. After the 5 s window (10 s after a delete) the client stops offering it; the server keeps the 30-day soft delete. |
| S3 | **Widgets and the lock screen show data without unlocking.** | Lock-screen widgets show only the Health ring and "N due today": no document names, policy numbers, addresses or money. Home Screen widget titles are the user's own task names; that's the iOS norm, so it's allowed. Interactive "mark done" (App Intent, iOS 17+) uses a token in a shared Keychain access group with `kSecAttrAccessibleAfterFirstUnlock`. It writes through the same RLS-protected RPC and is rate-limited (one action per 2 s). |
| S4 | **Deep links into animated transitions** (C12 reminder → task, E1 `keystona://capture?for=…`, item pages). | Validate before animating: route allow-list, ids must parse as UUIDs, the record must load under RLS. Anything unknown falls back to Home with no error detail. Notification payloads carry ids, not content. |
| S5 | **Snapshots leaking documents.** | (a) **App-switcher cover:** when the app resigns active, show a coral arch cover natively, in the iOS scene delegate, so it's in place before iOS snapshots. (b) Peek and blur snapshots stay in memory only, are never written to disk, and are released on dispose. (c) Biometric lock is a **hard cut**: no fade that could flash content. |
| S6 | **Decorative trust marks.** | The report seal (A13) and the "verified" state render only from the server's verification response for that report ID. The client never draws a seal on its own. |
| S7 | **Fake progress.** | Smart Scan (C5) and uploads (D5) animate real events: OCR fields returned, bytes sent. No timer-driven "reading…" bars that could mislead or hide a failed call. Quota is charged only when the API fires (existing rule). |
| S8 | **Error text in motion.** | Upload-failed and keystone-tips-out (A3) messages are generic ("Couldn't upload. Check your connection."). Details go to Sentry with PII scrubbing. Sentry Session Replay stays **off**, or masks every image and text, because documents are on screen. |
| S9 | **Share images** (D11 recap, D14 chart). | Rendered on the device with `RepaintBoundary.toImage`. The address is shown only if the user turns it on, never money, EXIF stripped. Shared through the system share sheet; nothing is uploaded. |
| S10 | **Premium unlock** (D12). | Plays only after RevenueCat → server entitlement is confirmed, not just the StoreKit callback. If the purchase is pending, there's no animation. |
| S11 | **Supply chain.** | Every animation is code (CustomPainter) or a **bundled** asset. No remote Lottie, Rive or JSON fetched at runtime. Any new motion package goes through the normal dependency review. |
| S12 | **Offline queue at rest.** | The queue behind A9 / D9 lives in the encrypted local store (iOS Data Protection `completeUntilFirstUserAuthentication` at minimum; Emergency data already uses SQLite). Queue entries are cleared on sign-out. |
| S13 | **Long-press capture doesn't skip gates.** | E1 opens capture, nothing more. Tier limits and quota are enforced at save, on the server. |

---

## 5 · Smoothness checklist (every animation, in every PR)

- [ ] **Interruptible:** a new gesture or tap mid-animation reverses or redirects it from its current value (`controller.animateTo` from the current value), never from the start.
- [ ] **Velocity hand-off:** drags end in a `SpringSimulation` seeded with the release velocity (B1, B3, C6, C7, E1 swipe-down).
- [ ] **1:1 tracking:** anything under a finger moves exactly with it; easing applies only after release.
- [ ] **Gesture conflicts settled:** long-press vs scroll (10 pt slop, 500 ms); swipe-row vs swipe-back (row swipes start more than 20 pt from the edge); pinch vs page swipe in the viewer.
- [ ] **No layout jump** at the start or end. Final positions are laid out first; motion moves into them.
- [ ] **Haptic on the landing frame** (KsHaptics, §1.2).
- [ ] **Reduce Motion path** checked on a device.
- [ ] **Golden frames** at 3–4 fixed timestamps.
- [ ] **Perf scenario** passes the §3 gates on the 60 Hz baseline device.
- [ ] **Emergency untouched** (R6 test green).

---

## 6 · Open decisions (defaults accepted Nov 20, provisional)

| # | Question | Options | Accepted (provisional) |
|---|---|---|---|
| O1 | **Long-press a tab:** does the sheet start at the haptic, or 100 ms after it (as on board 11.0b)? | 0 ms (snappier) / 100 ms (the haptic reads first) | **0 ms.** The board keeps the gap only so the haptic is visible |
| O2 | **Long-press a task menu:** the Oct 5 note says *Skip this time · Change how often · Open the task · Stop reminding me*; the Oct 23 board says *Mark done · Reschedule · Skip this time · Edit · Delete*. Which list? | Oct 5 / Oct 23 / merge | **Merge:** Mark done · Skip this time · Change how often · Open the task · Stop reminding me (coral, apart). User-created tasks swap the last item for Delete |
| O3 | **Checkbox fill:** "olive circle with a lime check" (arch rules) vs "circle fills lime" (C1). | olive + lime check / solid lime | **Olive circle + lime check** everywhere; the pip and +chip stay lime |
| O4 | **Sheet in:** "420 ms spring" (transitions page) vs "420 ms KsMotion.out" (capture proposal). | spring / curve | **Spring for gesture-driven snaps, `out` curve for programmatic opens**, both 420 ms |
| O5 | **First-launch arch:** skippable by tap? | yes / no | **Yes** |
| O6 | Oldest supported iPhone for the 60 Hz gate | iPhone 11 / XR / SE 2 | **iPhone 11** |

---

## 7 · Patch plan

Each patch is one PR (or a small stack). It's merged only when its "Done when" passes. The screens already exist, so this is a **retrofit**: P0 → P1 → P2 → P3 run one after another (shared files); then P4, P5, P7 and P9 run as parallel tracks with disjoint feature folders, P6 after P5, and P11 last. Each feature track starts with a pre-flight that maps its motion IDs to existing screens and lists gaps. The "Ships with" column is kept for reference only.

No CI exists yet: "runs on CI" in a gate means "runs from the Makefile" (`make motion-goldens`, `make motion-perf`) until CI lands.

| Patch | Ships with | Contains | Depends on | Done when |
|---|---|---|---|---|
| **P0 · Motion foundation** | Sprint 0 (0.4–0.5) | `KsMotion` tokens, `KsHaptics` (with the native success/warning channel), `KsMotion.of` Reduce Motion, flag groups, lint against literal durations, perf harness + golden helper, **R6 Emergency no-motion test**, **S5a app-switcher cover** | — | tokens used by a gallery screen; lint fails on a literal `Duration`; app-switcher cover verified on device; harness runs on CI + a real device |
| **P1 · Navigation** | Sprint 0 (0.6) | B1 push/back, B2 card → page, B3 sheet, B5 steps, B6 tabs, B7 search, B10 emergency hard cut, B11 dialog, `press` feedback on all `K*` buttons | P0 | every route uses the token durations; swipe-back and sheet drag hand off velocity; §3 gates on B1, B3, B6 |
| **P2 · Arch engine + saving** | Sprint 0 (0.5, 0.7) | `ArchGeometry`, `ArchPainter`, A1 first launch, A2 every open (+ iOS launch-screen still frame), A3 loader, A4 in-button, A5 save with the arch, A6 shake, B8 validate → save → back | P0, P1 | goldens at 0/210/400/740 ms; A2 adds nothing to time-to-Home; A5 plays only on a valid save **and** after server or durable-queue success (S1) |
| **P3 · Feedback system** | Sprint 1 (start) | snackbar + Undo (S2), `KsFlash` (E4), B4 sheet saves into list, B9 swipe-delete, row insert/remove, C9 filters, C10 skeleton + stagger, C13 controls, `KsOdometer`, A10 empty states | P0 | Undo restores server-side; filter re-sort shows no jump at 60 Hz; skeleton uses one controller |
| **P4 · Docs motion** | Sprint 1 | C4 doc scan, C5 Smart Scan (real events only, S7), D3 peek (S5b), D4 viewer, D5 uploads, D10 upload failed (S8), C3 warranty countdown | P3 | peek blur ≤ 1 layer; viewer pinch at 120 fps on ProMotion; nothing written to disk from previews |
| **P5 · Tasks motion** | Sprint 2 (+ 8 for C12) | C1 Home Health goes up (server score, rollback), C7 swipe done/snooze, D2 long-press menu (after O2), C8 Your year, D1 pick a system, D9 offline tasks, C12 reminder → task (S4) | P3, offline queue | C8 is one controller; offline marks show "will sync" until acked; rollback path tested |
| **P6 · Home & profile** | Sprints 3, 6, 0.8 | A7 pull to refresh, A8 setup progress, A9 sync chip, A11 Home Health arch, C11 onboarding address | P2, P5 | A9 reflects real queue state; A11 repaints one stone only |
| **P7 · Projects** | Sprint 5 | D6 new project, D7 reorder, C2 receipt → budget, C6 before/after slider, A12 arch doorway, D8 photo day | P3 | images precached before A12 / C6; reorder has a tick per step with no dropped frames |
| **P8 · Capture & item page** · ⏸ parked | Sprint 11 + proposal | E1 long-press tab (after O1), E2 top-right +, E3 filed in N places (S1, S2), E5 item page filters, E4 wired to destinations | P1, P3, `record_links` | long-press cancels at 10 pt; never switches tabs; VoiceOver "Add to [tab]" works; E3 only after the RPC returns |
| **P9 · Premium, report, recap** | Sprints 7, 9 | D12 premium (S10), A13 report seal (S6), D11 year recap (S9), D14 Health chart, E6 weekly note check-off | P2, P3 | seal only from a server-verified ID; share image has no money or EXIF |
| **P10 · Widgets** (native) · ⏸ parked | after Sprint 8 | D13 Home Screen + lock screen widgets, App Intent mark-done | P5 server RPC | S3 checklist passes; lock screen shows no names or numbers; intent rate-limited |
| **P11 · Polish & audit** | before store submission | full §3 run on the 60 Hz baseline and ProMotion; Reduce Motion audit of every row in §2; haptics audit; flag defaults reviewed; trim anything that missed its gate | all | every row in §2 marked ✅ perf / ✅ RM / ✅ goldens |

**Order rationale:**
- P0–P2 are infrastructure every later patch reuses. The arch also appears on day one, at launch and on Save.
- P3 is the shared feedback kit (Undo, flash, filters, odometer), so feature patches stay small.
- Feature patches (P4–P9) follow the build-order sprints.
- Widgets (P10) are native and security-heavy, so they go late.
- P11 is a gate, not new work.

**Per-patch PR template** (copy into each PR):
```
Motion IDs: …
Reduce Motion: verified on device ☐
Perf scenario: <name> · 60 Hz worst frame … ms · ProMotion p95 … ms
Goldens: <timestamps>
Security rows touched: S…
Emergency untouched (R6 test): ☐
```
