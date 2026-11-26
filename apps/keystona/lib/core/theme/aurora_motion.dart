import 'package:flutter/widgets.dart';

import '../motion/motion_scope.dart';

/// Aurora motion tokens: the only place durations, curves, springs and
/// motion timings live (spec `design/Keystona_Motion_Spec.md` §1.1).
///
/// Widgets never read these directly to decide whether to animate. They ask
/// `AuroraMotion.of(context)`, which folds in Reduce Motion, Low Power Mode
/// and the kill-switch flags.
abstract final class AuroraMotion {
  /// The motion settings in effect for [context]: Reduce Motion, Low Power
  /// Mode and the flag groups. The one object every animation asks.
  static MotionSettings of(BuildContext context) => MotionScope.of(context);

  // ── Durations ────────────────────────────────────────────────────────────

  /// Press feedback on every tappable.
  static const Duration press = Duration(milliseconds: 100);

  /// Tab switch: crossfade plus an 8 px rise, no slide.
  static const Duration tab = Duration(milliseconds: 200);

  /// Page push (CupertinoPageRoute).
  static const Duration push = Duration(milliseconds: 350);

  /// Page pop. About 20% quicker than push (R3).
  static const Duration pop = Duration(milliseconds: 300);

  /// Card grows into a page (OpenContainer).
  static const Duration cardGrow = Duration(milliseconds: 450);

  /// Page shrinks back into its card.
  static const Duration cardShrink = Duration(milliseconds: 350);

  /// Sheet and capture sheet rise.
  static const Duration sheetIn = Duration(milliseconds: 420);

  /// Sheet drop.
  static const Duration sheetOut = Duration(milliseconds: 280);

  /// Multi-step form: horizontal shared axis.
  static const Duration step = Duration(milliseconds: 320);

  /// Search takeover.
  static const Duration search = Duration(milliseconds: 300);

  /// Destructive confirm dialog, scaling up from [dialogStartScale].
  static const Duration dialog = Duration(milliseconds: 200);

  /// Dialog close: about 20% quicker than [dialog] (R3).
  static const Duration dialogOut = Duration(milliseconds: 160);

  /// Row insert and remove.
  static const Duration row = Duration(milliseconds: 300);

  /// Lime flash on a row that was just added or saved. Both boards (TrSheet
  /// `s12`, TrDelete `x4`) fade the lime over 1100 ms; the spec's 1000 ms is
  /// superseded (board wins, Caleb 2026-11-20).
  static const Duration flash = Duration(milliseconds: 1100);

  /// Invalid-field shake.
  static const Duration shake = Duration(milliseconds: 300);

  /// A button shows its loader only after this long.
  static const Duration buttonSpinnerDelay = Duration(milliseconds: 300);

  /// B8: from the server ack (or queued write) to the pop, so "Saved"
  /// finishes before the page leaves (spec: ~700 ms total).
  static const Duration saveHold = Duration(milliseconds: 700);

  /// Reduce Motion fallback: every animation becomes this crossfade (R8).
  static const Duration fade = Duration(milliseconds: 150);

  /// C13 switch, whole move: knob stretch 100 ms + slide 140 ms (board
  /// MmControls `z2`; the spec's 220 ms is superseded). The parts are
  /// `AuroraMotionControls.switchStretch` / `switchSlide`.
  static const Duration switchKnob = Duration(milliseconds: 240);

  // Named tokens for animations that existed before the spec and have no
  // spec row. Each cites its source and is rebuilt in the patch named.

  /// Small state changes that need no spec row: chevron rotation, expand and
  /// collapse, a colour change. Kit default for a "fast" UI transition.
  static const Duration standard = Duration(milliseconds: 200);

  /// Coral overdue-dot pulse (kit `kpulse`, Home setup and Docs expiring).
  static const Duration pulse = Duration(milliseconds: 1800);

  /// Skeleton shimmer sweep (board MmSkeleton). One shared controller runs
  /// it for every skeleton (`AuroraSkeletonScope`, C10).
  static const Duration shimmer = Duration(milliseconds: 1200);

  /// Completion, stage 1: the check pops (Home overdue card). C1 replaces the
  /// three stages in P5.
  static const Duration completeCheck = Duration(milliseconds: 600);

  /// Completion, stage 2: dim and strikethrough. C1 replaces it in P5.
  static const Duration completeDim = Duration(milliseconds: 250);

  /// Completion, stage 3: the item collapses. C1 replaces it in P5.
  static const Duration completeCollapse = Duration(milliseconds: 250);

  // ── Scales and offsets ───────────────────────────────────────────────────

  /// Press scale for buttons and rows.
  static const double pressScale = 0.97;

  /// Press scale for circle buttons.
  static const double pressScaleCircle = 0.96;

  /// Start scale of the dialog.
  static const double dialogStartScale = 0.94;

  /// The page behind an open sheet sinks to this scale (B3, TrSheet).
  static const double sheetBehindScale = 0.94;

  /// Incoming tab content rises this many logical px while it fades in (B6).
  static const double tabRise = 8;

  /// B5: how far a step travels sideways, as a fraction of its width.
  static const double stepShift = 0.12;

  /// B5: the fade finishes this far through the step transition.
  static const double stepFadeEnd = 0.6;

  /// B2: the card grows from this corner radius (logical px, the same as
  /// `AuroraRadius.xl`, the standard card).
  static const double cardGrowRadius = 16;

  /// B2: a hit-tested box counts as the tapped card when it is at least this
  /// fraction of the screen width.
  static const double cardMinWidthFraction = 0.4;

  /// B2: edge-swipe release speed (fraction of the width per second) that
  /// commits a pop whatever the position.
  static const double cardSwipeFlingVelocity = 1.0;

  /// B2: edge-swipe release position (animation value) below which a slow
  /// release still pops.
  static const double cardSwipePopBelow = 0.5;

  /// Shake offsets in logical px, in order, evenly spaced across [shake]
  /// (TrValidate `v2`: 0 → −8 → 8 → −6 → 6 → −2 → 0). Multiply by
  /// `context.aurora` where the layout scales.
  static const List<double> shakeOffsets = <double>[
    0, -8, 8, -6, 6, -2, 0, //
  ];

  // ── Curves and springs ───────────────────────────────────────────────────

  /// Arrivals ease out (R3). `cubic-bezier(.2,.8,.2,1)`.
  static const Curve out = Cubic(0.2, 0.8, 0.2, 1.0);

  /// Exits ease in (R3). `cubic-bezier(.4,0,1,1)`.
  static const Curve inn = Cubic(0.4, 0.0, 1.0, 1.0);

  /// Pops and keystone drops: a small overshoot. `cubic-bezier(.2,1.25,.35,1)`.
  static const Curve overshoot = Cubic(0.2, 1.25, 0.35, 1.0);

  /// Gesture hand-off and sheet snap (critically damped feel).
  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 30,
  );

  /// Keystone drop and chip pop: a small overshoot only.
  static const SpringDescription springBouncy = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 18,
  );

  // ── Defaults accepted on Nov 20 (spec §6), provisional ───────────────────
  // Each is one constant so it can change after a device test. O2 (merged
  // task menu list), O3 (olive circle with a lime check) and O4 (spring for
  // drags, `out` for programmatic opens) are content or per-widget choices
  // and live with the patch that builds them (P5, P5, P1).

  /// O1: how long after the long-press haptic the capture sheet starts.
  static const Duration captureSheetDelay = Duration.zero;

  /// O5: a tap skips the first-launch arch.
  static const bool firstLaunchArchSkippable = true;

  /// O6: the 60 Hz baseline device for the perf gate.
  static const String perfBaselineDevice = 'iPhone 11';

  // ── Timing (not animation) ───────────────────────────────────────────────
  // Lifetimes, windows, debounces and timeouts the UI depends on. They live
  // here so no widget carries a `Duration(...)` literal.

  /// One haptic at most this often (stones laid 70 ms apart still pass).
  static const Duration hapticThrottle = Duration(milliseconds: 50);

  /// Undo snackbar for everyday actions: mark done, skip, push back, stop
  /// reminders (kit notes: 5 s).
  static const Duration undo = Duration(seconds: 5);

  /// Undo snackbar after a DELETE: longer, because a delete reads as final
  /// (ConfirmDelete storyboard, decided 2026-10-20).
  static const Duration undoDelete = Duration(seconds: 10);

  /// Debounce for search input.
  static const Duration searchDebounce = Duration(milliseconds: 300);

  /// Snackbar lifetimes by severity (non-undo).
  static const Duration snackbarSuccess = Duration(milliseconds: 2500);
  static const Duration snackbarInfo = Duration(milliseconds: 3500);
  static const Duration snackbarWarning = Duration(milliseconds: 4500);

  /// Errors stay long enough to read and retry.
  static const Duration snackbarError = Duration(seconds: 10);

  /// How long to wait for suggested reminders before carrying on without
  /// them.
  static const Duration suggestionTimeout = Duration(seconds: 12);

  /// How long a copy icon shows "COPIED" before flipping back.
  static const Duration copiedFeedback = Duration(milliseconds: 1400);

  /// An address suggestion or lookup gives up after this long.
  static const Duration addressLookupTimeout = Duration(seconds: 6);
}

abstract final class AuroraOpacity {
  /// Ghosted example cards in showcase empty states.
  static const double ghost = 0.5;

  /// Disabled control content.
  static const double disabled = 0.35;
}

// ── P2: launch (A1, A2) ─────────────────────────────────────────────────

/// A window on the launch timeline: [start] to [end], in milliseconds.
@immutable
class LaunchSpan {
  const LaunchSpan(this.start, this.end);

  final double start;
  final double end;

  /// 0 before [start], 1 after [end], [curve] in between.
  double at(double ms, [Curve curve = Curves.linear]) {
    if (ms <= start) return 0;
    if (ms >= end) return 1;
    return curve.transform((ms - start) / (end - start));
  }
}

/// Launch animations A1 (first launch) and A2 (every open): timings from
/// `design/motion/MoFirstLaunch.dc.html` and `MoEveryday.dc.html`, scaled to
/// the spec (A1 about 1.6 s, A2 capped at 900 ms). Grouped apart
/// from `AuroraMotion` because the names (`piers`, `ring`) only make sense
/// inside the launch timeline.
///
/// Offsets are in the arch's 100-unit view box; the boards draw the arch at
/// [archSize] px, so 1 px is 100 / 196 of a unit.
abstract final class AuroraMotionLaunch {
  /// Edge of the arch square, in logical px. The iOS launch screen image is
  /// this size and centred, so A2's first frame lines up with it exactly.
  static const double archSize = 196;

  /// How far the keystone stands above its seat in the still frame (12 px on
  /// the board), in view-box units.
  static const double keystoneRaise = 6.12;

  // ── A2: every open (900 ms cap) ──────────────────────────────────────────

  static const Duration everyDay = Duration(milliseconds: 900);

  /// The launch screen is plain coral, so the arch (keystone raised) fades
  /// in first.
  static const LaunchSpan everyDayArchIn = LaunchSpan(0, 120);

  /// The keystone drops and locks (haptic at the end).
  static const LaunchSpan everyDayDrop = LaunchSpan(120, 480);

  /// Zoom through the opening: the arch scales and fades, the coral clears,
  /// Home settles from a slight zoom.
  static const LaunchSpan everyDayZoom = LaunchSpan(500, 900);
  static const LaunchSpan everyDayArchFade = LaunchSpan(500, 660);
  static const LaunchSpan everyDayCoralFade = LaunchSpan(500, 840);

  /// Arch scale at the end of the zoom (board: 6).
  static const double zoomScale = 6;

  /// Home layer scale when the zoom starts (board: 1.05).
  static const double homeScaleFrom = 1.05;

  /// Zoom easing (board: `cubic-bezier(.7,0,.3,1)`).
  static const Curve zoomCurve = Cubic(0.7, 0, 0.3, 1);

  // ── A1: first launch (board MoFirstLaunch, 1:1) ──────────────────────────
  // Caleb, 2026-11-20: match the storyboard, so the build uses the board's
  // own times (4 s loop, p% x 40 ms) instead of the spec's ~1.6 s, and the
  // finished frame (arch, wordmark, tagline) holds before it fades.

  /// The iOS launch screen is plain coral (Caleb, 2026-11-20: no preview
  /// of the logo before it builds), so A1 starts on the board's frame 0.
  static const double introMs = 0;

  /// Real time of a moment on the board's build timeline.
  static double buildToReal(double buildMs) => introMs + buildMs;

  /// Piers rise (`m1-p` 0-8%).
  static const LaunchSpan piers = LaunchSpan(0, 320);

  /// Stones, outer pair first (`m1-s0` 6-13%, `s4` 9-16%, `s1` 12-19%,
  /// `s3` 15-22%).
  static const LaunchSpan outerLeft = LaunchSpan(240, 520);
  static const LaunchSpan outerRight = LaunchSpan(360, 640);
  static const LaunchSpan innerLeft = LaunchSpan(480, 760);
  static const LaunchSpan innerRight = LaunchSpan(600, 880);

  /// Stone easing (`cubic-bezier(.2,.9,.25,1)`).
  static const Curve stoneCurve = Cubic(0.2, 0.9, 0.25, 1);

  /// Where each pair starts to land, for the light tick.
  static const double outerTickMs = 240;
  static const double innerTickMs = 480;

  /// Stones slide in from this offset (units; board 9,2 px and 7,-6 px at
  /// 196 px).
  static const Offset outerFrom = Offset(4.59, 1.02);
  static const Offset innerFrom = Offset(3.57, -3.06);

  /// Keystone (`m1-k`): appears 44 px above at 25-26%, falls to 34%, bounces
  /// 3 px to 37%, settles at 40%.
  static const double keystoneAppearMs = 1000;
  static const double keystoneHeight = 22.4;
  static const LaunchSpan keystoneAppear = LaunchSpan(1000, 1040);
  static const LaunchSpan keystoneFall = LaunchSpan(1040, 1360);
  static const LaunchSpan keystoneUp = LaunchSpan(1360, 1480);
  static const LaunchSpan keystoneDown = LaunchSpan(1480, 1600);
  static const double keystoneBounce = 1.53;
  static const Curve keystoneFallCurve = Cubic(0.55, 0, 0.95, 0.45);
  static const Curve keystoneUpCurve = Cubic(0.2, 0.7, 0.4, 1);
  static const Curve keystoneDownCurve = Cubic(0.6, 0, 0.9, 0.5);

  /// The mark squashes a touch at the lock (`m1-g` 33.8-35.5-39%).
  static const LaunchSpan settleIn = LaunchSpan(1352, 1420);
  static const LaunchSpan settleOut = LaunchSpan(1420, 1560);
  static const double settleScaleY = 0.965;

  /// Ring around the keystone at the lock (`m1-r`: r 12 at the keystone,
  /// scale .5 → .7 at 35% (opacity .9) → 2.6 at 52%, ease-out).
  static const LaunchSpan ringIn = LaunchSpan(1352, 1400);
  static const LaunchSpan ringOut = LaunchSpan(1400, 2080);
  static const double ringRadius = 12;
  static const double ringScaleFrom = 0.5;
  static const double ringScalePeak = 0.7;
  static const double ringScaleTo = 2.6;
  static const double ringOpacity = 0.9;
  static const double ringStroke = 1.6;

  /// CSS `ease-out`.
  static const Curve easeOut = Cubic(0, 0, 0.58, 1);

  /// Wordmark rises 14 px and fades in (`m1-w` 40-51%).
  static const LaunchSpan wordmark = LaunchSpan(1600, 2040);
  static const double wordmarkRise = 14;

  /// Tagline rises 10 px and fades in (`m1-t` 46-57%).
  static const LaunchSpan tagline = LaunchSpan(1840, 2280);
  static const double taglineRise = 10;

  /// Gap between arch, wordmark and tagline (board column gap).
  static const double groupGap = 18;

  /// The finished frame holds until 88% of the loop, then fades (88-96%).
  static const LaunchSpan exitBuild = LaunchSpan(3520, 3840);

  /// Where the hold ends and the exit fade starts (real ms).
  static const double firstLaunchPlayMs = introMs + 3520;

  /// The exit fade after A1 (real ms).
  static const LaunchSpan firstLaunchExit = LaunchSpan(
    introMs + 3520,
    introMs + 3840,
  );

  static const Duration firstLaunch = Duration(milliseconds: 3840);

  // ── Start gate ───────────────────────────────────────────────────────────
  // The cover holds its still frame until frames run smoothly, so the
  // animation doesn't start inside the app's slow first frames.

  /// A frame counts as smooth at this interval or less.
  static const Duration settleFrame = Duration(milliseconds: 20);

  /// This many smooth frames in a row start the animation.
  static const int settleFrames = 3;

  /// Start anyway after this long (A1 has no time budget; A2 must not
  /// delay Home much).
  static const Duration settleCapFirstLaunch = Duration(milliseconds: 800);
  static const Duration settleCapEveryDay = Duration(milliseconds: 300);

  // ── Reduce Motion (and the arch group switched off) ─────────────────────

  /// A2: the still arch fades out into Home.
  static const Duration reduceEveryDay = Duration(milliseconds: 150);

  /// A1: the finished group fades in from the coral, holds, fades out.
  static const Duration reduceFirstLaunch = Duration(milliseconds: 1550);
  static const LaunchSpan reduceIn = LaunchSpan(0, 150);
  static const LaunchSpan reduceOut = LaunchSpan(1400, 1550);

  /// A2: the arch fades in from the coral launch screen, then fades out.
  static const LaunchSpan reduceEveryDayIn = LaunchSpan(0, 75);
  static const LaunchSpan reduceEveryDayOut = LaunchSpan(75, 150);
}

// ── P2: Save and loader (A3-A6) ─────────────────────────────────────────

/// Save and loader tokens: keystone loader (A3), in-button arch (A4), Save
/// animation (A5) and the field shake (A6). Grouped apart from `AuroraMotion` because the names (`build`, `saved`)
/// only make sense inside the Save button and the loader.
///
/// Times come from board `TrValidate` (loop 8200 ms, `p%` = p x 82 ms) and
/// `MoLoader`; the spec wins where they differ.
abstract final class AuroraMotionSave {
  // ── A4 / A5: in-button arch, from the moment the arch appears ────────────

  /// Piers rise, then the outer stones, 70 ms apart (`v11`-`v14`).
  static const Duration stoneStep = Duration(milliseconds: 70);

  /// One stone's own fade and settle.
  static const Duration stoneIn = Duration(milliseconds: 160);

  /// The keystone floats in above the gap, last of the build.
  static const Duration keystoneFloatIn = Duration(milliseconds: 160);

  /// The build phase: everything that plays while the write is pending.
  static const Duration build = Duration(milliseconds: 300);

  /// Keystone drops and locks after the ack (`v15` 50.24 to 52.44%).
  static const Duration keystoneDrop = Duration(milliseconds: 180);

  /// Lime circular wash (`v25` 52.20 to 56.34%), starting just before the lock.
  static const Duration washStart = Duration(milliseconds: 160);
  static const Duration washEnd = Duration(milliseconds: 500);

  /// Arch hop (`v17`): up 4 px / 106% and back.
  static const Duration hopLength = Duration(milliseconds: 240);
  static const double hopPx = 4;
  static const double hopScale = 1.06;

  /// "Saved" letters (`v19`-`v23`): one every 60 ms from the lock.
  static const Duration letterStep = Duration(milliseconds: 60);
  static const Duration letterRise = Duration(milliseconds: 240);
  static const double letterRisePx = 18;

  /// Saved phase length: lock + 5 letters, ~700 ms (spec B8).
  static const Duration saved = Duration(milliseconds: 700);

  /// Keystone lift above the gap before it drops, in arch view-box units.
  static const double keystoneFloat = 14;

  /// The arch inside a button (the old spinner's 18 pt).
  static const double buttonArchSize = 18;

  // ── A3: keystone loader ──────────────────────────────────────────────────

  /// Default loader edge (logical px, scaled by `context.aurora`).
  static const double loaderSize = 48;

  /// One float cycle of the loading keystone.
  static const Duration loaderFloat = Duration(milliseconds: 1400);

  /// How far the floating keystone bobs, in view-box units.
  static const double loaderBob = 5;

  /// Done: the keystone drops in.
  static const Duration loaderDrop = Duration(milliseconds: 280);

  /// Failed: wobble then tip out.
  static const Duration loaderFail = Duration(milliseconds: 700);
  static const double loaderWobbleRad = 0.2;
  static const double loaderTipRad = 0.9;
  static const double loaderTipDrop = 40;

  /// Gap between the loader mark and its text.
  static const double loaderTextGap = 8;

  /// Combined build + saved timeline of the Save controller.
  static const Duration total = Duration(milliseconds: 1000);

  static const Curve linear = Curves.linear;

  /// The loader keystone's float easing.
  static const Curve float = Curves.easeInOut;
}

// ── P3: feedback kit (C10, E4/B4/B9, C9, C13, A10) ───────────────────

/// P3 tokens for Track A (C10 skeletons and content reveal), board MmSkeleton.
///
/// Values
/// come from the board's keyframes (p% x 7.2 s loop); each token cites them.
abstract final class AuroraMotionLoad {
  /// Shimmer gradient tile width (`background-size: 420px`); the base,
  /// light, base gradient lives inside this tile (reference-width px).
  static const double shimmerTile = 420;

  /// Where the tile's left edge sits at the start of a sweep (`shim` 0%).
  static const double shimmerStart = -220;

  /// Where the tile's left edge sits at the end of a sweep (`shim` 100%).
  static const double shimmerEnd = 420;

  /// Content blocks rise this far while they fade in (translateY 10 px).
  static const double revealRise = 10;

  /// One block's fade-up (250 ms, [AuroraMotion.out]).
  static const Duration revealBlock = Duration(milliseconds: 250);

  /// Gap between block starts (70 ms).
  static const Duration revealStep = Duration(milliseconds: 70);

  /// The first block starts this long after the skeleton starts fading
  /// (1150 -> 1200 ms).
  static const Duration revealFirstDelay = Duration(milliseconds: 50);

  /// Blocks past this index start with the last one (stagger cap of 8).
  static const int revealMaxIndex = 7;

  /// The skeleton fades out (1150 -> 1400 ms).
  static const Duration skeletonFadeOut = Duration(milliseconds: 250);

  /// Standard curve, cubic-bezier(.4, 0, .2, 1), for the skeleton fade-out.
  static const Curve standardCurve = Cubic(0.4, 0.0, 0.2, 1.0);

  /// The whole reveal on one controller: first delay + capped stagger + one
  /// block.
  static const Duration revealTotal = Duration(milliseconds: 50 + 70 * 7 + 250);
}

/// P3 tokens for Track B (E4 flash, B4, B9, row insert/remove), boards
/// TrDelete and TrSheet.
///
/// Values
/// come from the boards' keyframes (p% x loop length); each token cites them.
abstract final class AuroraMotionRows {
  // ── B9: swipe to delete (TrDelete) ───────────────────────────────────────

  /// Width of the revealed Delete action, logical px at 390 pt.
  static const double swipeActionWidth = 96;

  /// Releasing past this fraction of [swipeActionWidth] snaps the action
  /// open; less snaps closed.
  static const double swipeSnapFraction = 0.5;

  /// A swipe past this fraction of the row width goes straight to the
  /// confirm.
  static const double swipeFullFraction = 0.6;

  /// A swipe must start further than this from the left screen edge (px at
  /// 390 pt), so it never fights swipe-back.
  static const double swipeEdgeGuard = 20;

  /// Confirmed delete: the row slides out by its full width while fading
  /// (TrDelete, `inn`).
  static const Duration slideOut = Duration(milliseconds: 280);

  /// Then its height collapses to nothing (TrDelete, [standard]).
  static const Duration collapse = Duration(milliseconds: 320);

  /// A row's whole exit: slide, then collapse.
  static const Duration exit = Duration(milliseconds: 600);

  /// Where the slide ends inside [exit] (0..1).
  static const double exitSlideFraction = 280 / 600;

  // ── B4 / Undo: a row arrives (TrSheet, TrDelete) ─────────────────────────

  /// A new row inserts: height 0 to full while opacity 0 to 1 (TrSheet,
  /// `out`).
  static const Duration insert = Duration(milliseconds: 330);

  // ── E4: lime flash ───────────────────────────────────────────────────────

  /// The lime fade (1100 ms, both boards): the same as [AuroraMotion.flash].
  static const Duration flash = AuroraMotion.flash;

  // ── Curves ───────────────────────────────────────────────────────────────

  /// Material standard curve, `cubic-bezier(.4,0,.2,1)` (TrDelete collapse).
  static const Curve standard = Cubic(0.4, 0.0, 0.2, 1.0);
}

/// P3 tokens for Track C (C13 controls, odometer, C9 re-sort, A10 empty arch), boards MmControls, MmFilter, EvEmpty.
///
/// Values
/// come from the board's keyframes (p% x loop length); each token cites them.
abstract final class AuroraMotionControls {
  // ── C13: switch (MmControls, 7.2 s loop) ────────────────────────────────

  /// Track colour off to cobalt: 200 ms `out`.
  static const Duration switchTrack = Duration(milliseconds: 200);

  /// The knob stretches toward the travel direction: 100 ms `out`.
  static const Duration switchStretch = Duration(milliseconds: 100);

  /// Then it slides to the other end while shrinking back: 140 ms on
  /// [standard]. Total 240 ms; the spec says 220 and the board wins.
  static const Duration switchSlide = Duration(milliseconds: 140);

  /// How much wider the knob gets while it stretches (board: 28 to 35 px).
  static const double switchStretchExtra = 7;

  /// `cubic-bezier(.4,0,.2,1)`, the board's "standard" curve.
  static const Curve standard = Cubic(0.4, 0.0, 0.2, 1.0);

  // ── C13: segmented control and chips ────────────────────────────────────

  /// The selected pill glides (and resizes) to the new option: 250 ms `out`.
  static const Duration glide = Duration(milliseconds: 250);

  /// Label colours swap over this long; the old label starts at the tap.
  static const Duration labelSwap = Duration(milliseconds: 120);

  /// The new label starts this long after the tap.
  static const Duration labelSwapDelay = Duration(milliseconds: 100);

  // ── C13: stepper ────────────────────────────────────────────────────────

  /// The number rolls one digit height per step: 300 ms `out`.
  static const Duration roll = Duration(milliseconds: 300);

  /// The tapped button squeezes to [squeezeScale] in 60 ms, back in 120 ms.
  static const double squeezeScale = 0.88;
  static const Duration squeezeIn = Duration(milliseconds: 60);
  static const Duration squeezeOut = Duration(milliseconds: 120);

  // ── C9: filter re-sort (MmFilter, 6.6 s loop) ───────────────────────────

  /// Matching rows slide to their new slots: 400 ms `out`.
  static const Duration resortSlide = Duration(milliseconds: 400);

  /// Each row starts this much after the one before it, in list order.
  static const Duration resortStagger = Duration(milliseconds: 30);

  /// The stagger counts at most this many rows; later rows start with the
  /// last one.
  static const int resortStaggerCap = 8;

  /// Rows that no longer match fade out in 150 ms and shrink to
  /// [resortHiddenScale].
  static const Duration resortFadeOut = Duration(milliseconds: 150);
  static const double resortHiddenScale = 0.96;

  /// Back to All: hidden rows fade and scale back in over 300 ms, starting
  /// 100 ms after the slides start.
  static const Duration resortFadeIn = Duration(milliseconds: 300);
  static const Duration resortFadeInDelay = Duration(milliseconds: 100);

  /// The whole re-sort: the last staggered slide plus its own length.
  static const Duration resortTotal = Duration(milliseconds: 610);

  // ── A10: empty arch (EvEmpty, 2.4 s loop) ───────────────────────────────

  /// One loop of the dash march and the keystone bob.
  static const Duration emptyLoop = Duration(milliseconds: 2400);

  /// Default edge of the empty arch (board: 150 px).
  static const double emptyArchSize = 150;

  /// Dash pattern and outline stroke, in the arch's 100-unit view box.
  static const double emptyDash = 4;
  static const double emptyStroke = 1.6;

  /// The dashes march this far per loop (view-box units, linear).
  static const double emptyDashStep = 24;

  /// The ghost keystone bobs between these offsets (view-box units, up is
  /// negative): high at the loop's ends, low at its middle, ease in-out.
  static const double emptyBobHigh = -10;
  static const double emptyBobLow = -4;

  /// The bob's easing (CSS `ease-in-out`).
  static const Curve emptyBobCurve = Curves.easeInOut;
}

// ═══ Docs upload and scan (P4a: C4, C5, D5, D10) ═══

/// Motion values for the Docs upload and scan track (P4a). Each value names
/// the board it was read from; durations and curves live in `AuroraMotion`.
abstract final class AuroraMotionUpload {
  /// D5 (MxUpload): the lime fill over the file thumbnail is rgba(.85).
  static const double thumbFillOpacity = 0.85;

  /// D10 (MxFailed): "Try again" row, reason text weight (amber, 600).
  static const FontWeight failedReasonWeight = FontWeight.w600;

  // ── C5 Smart Scan reading (MmSmartScan) ────────────────────────────────

  /// Each found value lights and travels 450 ms after the one before it.
  static const Duration scanFoundStagger = Duration(milliseconds: 450);

  /// A found value's flight to its field: 450 ms, `AuroraMotion.out`
  /// (r2 runs 14.6% to 20.3% of the 7.4 s loop, about 420 ms).
  static const Duration scanFoundTravel = Duration(milliseconds: 450);

  /// The READ tag pops in with `AuroraMotion.overshoot` (r4: 3.4% of 7.4 s).
  static const Duration scanReadPop = Duration(milliseconds: 250);

  /// The READ tag starts at this scale (r4: scale .6).
  static const double scanReadFromScale = 0.6;

  /// Where a found value starts, above its field, in logical pixels at the
  /// 390 pt reference width (the board flies it up from the page).
  static const double scanFoundFromDy = -14;

  // ── C4 Doc scan, in the camera (MmScan, 7.6 s loop) ────────────────────

  /// The corners hunt for the page: how far outside the page they sit at each
  /// stop, in logical pixels (d2 insets -26, -14, -22, -10 against the -3 they
  /// rest at).
  static const List<double> scanHuntOut = <double>[23, 11, 19, 7];

  /// When each hunt stop is reached (d2: 0, 4.6%, 7.9%, 11.2% of 7.6 s).
  static const List<double> scanHuntAt = <double>[0, 350, 600, 850];

  /// One hunt pass before it starts over (d2 snaps at 14.5%, 1.1 s).
  static const Duration scanHunt = Duration(milliseconds: 1100);

  /// The corners snap onto the page and turn lime (d2, overshoot).
  static const Duration scanSnap = Duration(milliseconds: 250);

  /// The soft shutter flash (d4: .9 to 0 in about 290 ms, `out`).
  static const Duration scanShutter = Duration(milliseconds: 290);

  /// Peak of the shutter flash (d4).
  static const double scanShutterPeak = 0.9;

  /// The page straightens (d1: 26.3% to 32.2% of 7.6 s = 450 ms, `out`).
  static const Duration scanStraighten = Duration(milliseconds: 450);

  /// The captured page starts tilted: rotateX 22 deg, rotate -7 deg, scale
  /// .92 (d1), and ends flat at scale 1.18.
  static const double scanTiltX = 22 * 3.1415926535897932 / 180;
  static const double scanTiltZ = -7 * 3.1415926535897932 / 180;
  static const double scanFromScale = 0.92;
  static const double scanToScale = 1.18;

  /// Perspective depth of the tilt (d1: perspective(700px)); the entry is
  /// 1 / 700 for a `Matrix4` perspective term.
  static const double scanPerspective = 0.0014;

  /// The page snapshot is decoded this wide, never the full-resolution photo
  /// (spec C4: the preview and the full image stay off the animation path).
  static const int scanPageCacheWidth = 480;
}

// ═══ Docs browse and view (P4b: C3, D3, D4) ═══

/// P4b tokens: Docs browse and view motion (C3 warranty countdown, D4
/// viewer, D3 peek). Each value cites the board it came from.
abstract final class AuroraMotionDocs {
  // ── C3: warranty countdown (MmWarranty, 7.2 s loop) ──────────────────────

  /// The bell on the document tile wobbles once: 4 steps of 1.111% x 7.2 s
  /// (`w6` 17.778% to 21.111%).
  static const Duration bellRing = Duration(milliseconds: 320);

  /// Bell wobble angles in degrees, evenly spaced across [bellRing]
  /// (`w6`: 0, 18, -14, 9, 0). Pivot is 50% x 10% of the tile.
  static const List<double> bellAngles = <double>[0, 18, -14, 9, 0];

  /// Pivot of the wobble (board `transform-origin: 50% 10%`).
  static const Alignment bellPivot = Alignment(0, -0.8);

  /// The chip changes colour over 200 ms (board caption "color change
  /// 200 ms"), the same as [AuroraMotion.standard].
  static const Duration chipColor = AuroraMotion.standard;

  // ── D4: viewer (MxViewer) ────────────────────────────────────────────────

  /// Pages kept decoded either side of the current one.
  static const int pageWindow = 1;

  /// Largest pinch scale.
  static const double maxZoom = 4;

  /// Page dots: a resting dot is 7 px, the current one stretches to 18 px
  /// (board `D5`-`D7`: width 7 to 18). Multiply by `context.aurora`.
  static const double dotSize = 7;
  static const double dotLong = 18;
  static const double dotGap = 6;

  /// Double-tap at fit zooms to this scale around the tap (the board only
  /// draws the spring back to fit, from 1.9; the spring is the same).
  static const double doubleTapZoom = 2;

  /// Background pdfx paints behind a rendered page (white paper).
  static const String pdfPageBackground = '#FFFFFF';

  /// Below this scale the page counts as fit (swipe pages, not pan).
  static const double fitEpsilon = 1.01;

  // ── D3: peek (MxPeek) ────────────────────────────────────────────────────

  /// The preview grows out of the row with a small overshoot (`C1`
  /// 14.595% to 20.27% of 7.4 s, `cubic-bezier(.2,1.25,.35,1)`).
  static const Duration peekGrow = Duration(milliseconds: 420);

  /// Blur / scrim fade in (`C2` 14.19% to 18.9%).
  static const Duration peekScrimIn = Duration(milliseconds: 350);

  /// The preview grows to full screen on a pop (`C1` 35.135% to 40.541%,
  /// ease out).
  static const Duration peekPop = Duration(milliseconds: 400);

  /// Let go or Back: the preview shrinks into its row (`C1` 62.162% to
  /// 68.243%, `cubic-bezier(.4,0,.2,1)`). The board's Back is 450 ms.
  static const Duration peekShrink = Duration(milliseconds: 450);
  static const Curve peekShrinkCurve = Cubic(0.4, 0, 0.2, 1);

  /// The caption under the preview fades in (`C5`, 200 ms).
  static const Duration peekCaption = Duration(milliseconds: 200);

  /// Pop: the board holds the open preview for 1.1 s (`C1` 20.27% to
  /// 35.135%) before "press a little harder". iOS has no force touch on new
  /// phones, so continuing to hold for this long is the pop; letting go
  /// earlier shrinks back.
  static const Duration peekHold = Duration(milliseconds: 1100);

  /// Board geometry on the 390 x 844 phone: preview 320 x 440 at radius 22
  /// from a 350 x 64 row at radius 18, full screen at radius 36.
  static const double peekWidthFraction = 320 / 390;
  static const double peekHeight = 440;
  static const double peekRadius = 22;
  static const double peekRowRadius = 18;
  static const double peekFullRadius = 36;

  /// Spec §3: blur sigma never above 12.
  static const double peekBlurSigma = 12;

  /// Scrim opacity when blur is off (spec §3: 35% ink).
  static const double peekScrimOpacity = 0.35;
}

// ═══ Tasks check-off, swipe and menu (P5: C1, C7, D2) ═══

/// Track P5a (Tasks motion): C1 Home Health goes up, C7 swipe tasks and D2
/// long-press. Every value is read off its board (`design/motion/`) by
/// keyframe % x loop length; the board wins over the spec summary.
abstract final class AuroraMotionTasks {
  // ── C1 · MmHealth (6.6 s loop; the tap is at 1000 ms) ──────────────────

  /// Check circle pops 0 -> 1 on `overshoot` (15.15% -> 18.5%).
  static const Duration checkPop = Duration(milliseconds: 220);

  /// Title strikes through, left to right on `out` (16.67% -> 20%); starts
  /// 100 ms after the tap.
  static const Duration strike = Duration(milliseconds: 220);
  static const Duration strikeDelay = Duration(milliseconds: 100);

  /// The pip leaves the check 320 ms after the tap (20% = 1320 ms).
  static const Duration pipDelay = Duration(milliseconds: 320);

  /// Pip flight: spec 550 ms (board 520 ms in two segments).
  static const Duration pipFlight = Duration(milliseconds: 550);

  /// Pip scale: starts small, 1.15 at the middle, 0.8 on arrival (a4).
  static const double pipScaleStart = 0.6;
  static const double pipScaleMid = 1.15;
  static const double pipScaleEnd = 0.8;

  /// Pip size and olive ring (a4: 14 px, 2 px).
  static const double pipSize = 14;
  static const double pipRing = 2;

  /// How far above the straight line the quadratic's control point sits (a4:
  /// the path's middle is 59 px above the chord, so the control is 118 px).
  static const double pipArcLift = 118;

  /// Where the pip starts inside the completing block, as fractions of its
  /// width and from its bottom edge (the Mark done button / the check).
  static const double pipOriginX = 0.25;
  static const double pipOriginFromBottom = 28;

  /// With a Health card on screen the fold waits for the score (a8 starts
  /// 1750 ms after the tap); without one it follows the strike.
  static const Duration foldDelayWithPip = Duration(milliseconds: 1750);
  static const Duration foldDelay = Duration(milliseconds: 300);

  /// The done row folds away (41.67% -> 46.97%) on the standard curve.
  static const Duration fold = Duration(milliseconds: 350);

  /// "+N" chip: pops on `overshoot` (250 ms), holds 1500 ms, fades 200 ms.
  static const Duration chipPop = Duration(milliseconds: 250);
  static const Duration chipHold = Duration(milliseconds: 1500);
  static const Duration chipOut = Duration(milliseconds: 200);
  static const double chipRise = 8;

  /// (.4, 0, .2, 1): the board's ease-in-out for folds and settles.
  static const Curve standard = Cubic(0.4, 0.0, 0.2, 1.0);

  // ── C7 · MmSwipeTask (8.6 s loop) ──────────────────────────────────────

  /// Drag distance, as a fraction of the row width, past which the action
  /// icon pops (g3 pops halfway through a 176 px drag on a 358 px row).
  static const double swipeThreshold = 0.25;

  /// The action icon pops 0.7 -> 1.15 on `overshoot` (150 ms).
  static const double swipeIconRest = 0.7;
  static const double swipeIconPopped = 1.15;
  static const Duration swipeIconPop = Duration(milliseconds: 150);

  /// Done: the row flies off the right edge on `inn` (250 ms) and the list
  /// closes (350 ms, `standard`).
  static const Duration swipeFlyOff = Duration(milliseconds: 250);
  static const Duration swipeClose = Duration(milliseconds: 350);

  /// Snooze: left drag stops at 150 px (g5) before the row springs back.
  static const double swipeSnoozeReach = 150;

  /// Snooze return dates the picker offers, in days.
  static const List<int> snoozeDays = <int>[1, 3, 7, 14];

  // ── D2 · MxContextMenu (7.2 s loop) ────────────────────────────────────

  /// Squeeze to 97% on `out` (11.1% -> 14.6%, 250 ms), then lift to 103%
  /// with a shadow on `overshoot` (14.6% -> 18.75%, 300 ms).
  static const double squeezeScale = 0.97;
  static const double liftScale = 1.03;
  static const Duration squeeze = Duration(milliseconds: 250);
  static const Duration lift = Duration(milliseconds: 300);

  /// The rest of the screen blurs in as the lift lands (16.7% -> 20.1%); the
  /// sigma stays the Tasks one (`AuroraTasksA.blurSigma`, under 12).
  static const Duration blurIn = Duration(milliseconds: 250);

  /// Menu grows from the row: scale 0.6 -> 1 on `overshoot` (17.4% -> 21.5%).
  static const double menuStartScale = 0.6;
  static const Duration menuGrow = Duration(milliseconds: 300);

  /// The dim scrim used instead of the blur when the blur group is off.
  static const double scrimOpacity = 0.35;
}

// ═══ All tasks year (P5: C8, D1) ═══

/// Motion retrofit, track P5b: All tasks · Your year (C8, D1) and Premium
/// unlocked (D12). Every value is read off the board named beside it
/// (keyframe % x loop length). Curves and haptics live in `AuroraMotion`.
abstract final class AuroraMotionYear {
  // ─── C8 · MmCalendar (loop 9.2 s) ───────────────────────────────────────────

  /// First bar starts rising this long after the chart appears (2.717 %).
  static const Duration barRiseDelay = Duration(milliseconds: 250);

  /// One bar's rise, with the overshoot curve (2.717 to 7.065 %).
  static const Duration barRise = Duration(milliseconds: 400);

  /// Gap between one bar and the next (0.381 %).
  static const Duration barStagger = Duration(milliseconds: 35);

  /// Counts start fading in this long after the chart appears (5.435 %).
  static const Duration countDelay = Duration(milliseconds: 500);

  /// A count's fade (5.435 to 8.152 %).
  static const Duration countFade = Duration(milliseconds: 250);

  /// Bar fill, letter and count weight change on select (16.304 to 18.261 %).
  static const Duration selectFill = Duration(milliseconds: 180);

  /// The month list slides to the picked month (16.304 to 20.217 %). The spec
  /// summary says 300 ms; the board is 360 ms and wins.
  static const Duration monthSlide = Duration(milliseconds: 360);

  /// A drag past this share of the width commits to the next month.
  static const double swipeCommit = 0.4;

  /// Drag resistance past the first or last month.
  static const double edgeResistance = 0.25;

  // ─── D1 · MxPickSystem (loop 8.6 s) ─────────────────────────────────────────

  /// Each suggestion drops in this long after the one above (0.581 %).
  static const Duration suggestionStagger = Duration(milliseconds: 50);

  /// A suggestion's drop and fade (2.907 %).
  static const Duration suggestionIn = Duration(milliseconds: 250);

  /// Suggestions beyond this many appear without a delay.
  static const int suggestionStaggerCap = 8;

  /// Suggestions drop from this far above (board: 6 px).
  static const double suggestionRise = 6;

  /// Bars re-count one after another, this far apart (0.233 %).
  static const Duration recountStagger = Duration(milliseconds: 20);

  /// A bar's re-count (25 to 29.07 %).
  static const Duration recount = Duration(milliseconds: 350);
}

/// Premium unlocked (P9: D12).
abstract final class AuroraMotionPremium {
  // ─── D12 · MxPremium (loop 7.6 s; times are from the start of the unlock) ───

  /// Each row's lock pops open this long after the row above (280 ms).
  static const Duration unlockStagger = Duration(milliseconds: 280);

  /// The shackle lifts and tilts (11.842 to 13.421 %).
  static const Duration unlockLift = Duration(milliseconds: 120);

  /// The lock then shrinks away (13.421 to 15.132 %, 130 ms), starting here.
  static const Duration unlockLockOutAt = Duration(milliseconds: 120);
  static const Duration unlockLockOut = Duration(milliseconds: 130);

  /// The lime check pops in (14.474 to 17.368 %).
  static const Duration unlockCheckAt = Duration(milliseconds: 200);
  static const Duration unlockCheck = Duration(milliseconds: 220);

  /// The name goes from gray to navy (13.816 to 16.447 %).
  static const Duration unlockNameAt = Duration(milliseconds: 150);
  static const Duration unlockName = Duration(milliseconds: 200);

  /// "Premium is on" pops in this long after the first lock moves
  /// (32.895 to 36.184 %, 250 ms).
  static const Duration unlockChipAt = Duration(milliseconds: 1600);
  static const Duration unlockChip = Duration(milliseconds: 250);

  /// The renewal line fades in (36.842 to 40.789 %, 300 ms).
  static const Duration unlockRenewAt = Duration(milliseconds: 1900);
  static const Duration unlockRenew = Duration(milliseconds: 300);

  /// Shackle lift: up 5 px, tilted 18 degrees. Lock shrinks to 0.6; the check
  /// grows from 0.4; the chip from 0.6.
  static const double unlockLiftUp = 5;
  static const double unlockTiltTurns = -18 / 360;
  static const double unlockLockEndScale = 0.6;
  static const double unlockCheckFromScale = 0.4;
  static const double unlockChipFromScale = 0.6;

  /// Rows in the unlocked list (board: five).
  static const int unlockRows = 5;

  /// Lock and check tile, and the glyph inside it (board: 22 and 14).
  static const double unlockTile = 22;
  static const double unlockGlyph = 14;

  /// Renewal date the debug gallery's replay shows (a year out).
  static const Duration demoRenewIn = Duration(days: 365);
}

// ═══ Offline task check-off (P5: D9) ═══

/// Track P5-D9 (offline tasks). Read off `design/motion/MxOffline.dc.html`
/// (8.4 s loop, keyframe % x 8400 ms); the board wins over the spec summary.
abstract final class AuroraMotionOffline {
  /// Waiting dots (`wdots`): 1 s ease-in-out loop, opacity .25 -> 1 -> .25,
  /// the three dots 150 ms apart.
  static const Duration dotsPeriod = Duration(milliseconds: 1000);
  static const Duration dotsStagger = Duration(milliseconds: 150);
  static const double dotMinOpacity = 0.25;

  /// Dot size, gap and ink opacity.
  static const double dotSize = 5;
  static const double dotGap = 3;
  static const double dotInkOpacity = 0.6;

  /// Each queued change is sent 300 ms after the one before ("300 ms apart").
  static const Duration drainGap = Duration(milliseconds: 300);

  /// Dots fade out (50.6% -> 51.8% = 100 ms) as the lime check pops in
  /// (50.6% -> 53.2% = 220 ms) on `overshoot`, from scale .4.
  static const Duration dotsOut = Duration(milliseconds: 100);
  static const Duration limePop = Duration(milliseconds: 220);
  static const double limeStartScale = 0.4;
  static const double limeRestScale = 1;

  /// The `ease-in-out` of the dots' fade.
  static const Curve dotsCurve = Curves.easeInOut;

  /// The lime check at the row's right edge (board: 22 px circle).
  static const double limeSize = 22;
  static const double limeGlyph = 12;

  /// The "waiting" row and its dots slot are as wide as the lime check.
  static const double slotWidth = 22;

  /// After the last ack the row folds (C1 fold) and the list refetches.
  static const Duration settle = Duration(milliseconds: 800);

  /// Banner (J1..J5): slides up 20 px and fades in over 300 ms on `out`; the
  /// copy swaps with a 100 ms crossfade; "All synced" holds 700 ms, then the
  /// banner leaves in 250 ms on `inn`.
  static const Duration bannerIn = Duration(milliseconds: 300);
  static const Duration bannerSwap = Duration(milliseconds: 100);
  static const Duration bannerHold = Duration(milliseconds: 700);
  static const Duration bannerOut = Duration(milliseconds: 250);
  static const double bannerRise = 20;

  /// Banner chrome (board: 40 px tall, 12 px radius, 13.5 px bold).
  static const double bannerHeight = 40;
  static const double bannerRadius = 12;
  static const double bannerFont = 13.5;
}

// ═══ Projects (P7: C2, C6, D6, D7) ═══

/// Motion values for the Projects track (P7). Each value cites its board.
abstract final class AuroraMotionProjects {
  /// C6 (MmBeforeAfter): double-tap sends the divider back to the middle
  /// (board rests at 50%).
  static const double sliderCenter = 0.5;

  /// C6: the glide to the middle; the board's 1.0 s sweeps run on
  /// `cubic-bezier(.4,0,.2,1)` over ~0.9 s, the re-centre is the short last leg.
  static const Duration sliderCenterDuration = Duration(milliseconds: 300);

  /// D7 (MxReorder `G5`): the held row lifts to 104% (`scale(1.04)`) on the
  /// overshoot curve in 10.3% to 14.1% of the loop.
  static const double reorderLiftScale = 1.04;

  /// D7: how long the lift takes (board `G5`, ~3.8% of 26 s is the settle; the
  /// spec's 220 ms step is used for the lift too).
  static const Duration reorderLift = Duration(milliseconds: 220);

  /// D7 (MxReorder `G12`): "Order saved · dates shifted" stays this long
  /// after the save before it fades (the board holds it to the end of the loop).
  static const Duration orderSavedHold = Duration(milliseconds: 3000);

  /// C2 (MmBudget `c4`, spec C2): the bar grows to its new fraction, the
  /// total counts up and the tone colour crosses over in this time.
  static const Duration budgetGrow = Duration(milliseconds: 500);

  /// C2 (MmBudget `c13`): the "$X over" chip pops in from this scale on the
  /// overshoot curve.
  static const double budgetChipStartScale = 0.6;

  /// C2: the chip's settled scale.
  static const double budgetChipEndScale = 1;

  /// D6 (MxNewProject, spec D6): each phase drops in this long after the
  /// one before it.
  static const Duration phaseStagger = Duration(milliseconds: 140);
}

/// Home hero motion (P6 A11 and the C1 leftovers). The board `MoHealth`
/// (6 s loop) says what happens to the stones; the hero keeps its three
/// rings, so the same beats play on the rings. Read keyframes as
/// p% x 6000 ms.
abstract final class AuroraMotionHomeHero {
  /// Resting opacity of the Maintenance ring while a task is overdue
  /// (board `.ws` at 0..31 %).
  static const double dimOpacity = 0.34;

  /// The ring fades to / from the dimmed state when overdue appears or clears.
  static const Duration dimFade = Duration(milliseconds: 300);

  /// A ring lifts when its pillar goes up (`.ws` 31..38 %): up in 3 %.
  static const Duration liftUp = Duration(milliseconds: 180);

  /// ...and settles in 4 %.
  static const Duration liftDown = Duration(milliseconds: 240);

  /// The lift envelope runs rest, peak, rest.
  static const double liftRest = 0;
  static const double liftPeak = 1;

  /// How far the ring rises, in logical pixels (scaled by the caller).
  static const double liftRise = 4;

  /// The ripple (`.rp` 32..50 %).
  static const Duration ripple = Duration(milliseconds: 1080);
  static const double rippleScaleFrom = 0.6;
  static const double rippleScaleTo = 1.8;

  /// Peak opacity of the ripple, reached at 34 % (2 % of the loop in).
  static const double ripplePeak = 0.9;
  static const double ripplePeakAt = 120 / 1080;

  /// Ripple stroke, as a fraction of the ring box.
  static const double rippleStrokeFraction = 0.012;
  static const Curve rippleCurve = Curves.easeOut;

  /// The Health card pulse when the lime pip lands (`MmHealth` a5):
  /// scale 1 to 1.025 in 120 ms, back in 240 ms.
  static const double cardRestScale = 1;
  static const double cardPulseScale = 1.025;
  static const Duration cardPulseUp = Duration(milliseconds: 120);
  static const Duration cardPulseDown = Duration(milliseconds: 240);
  static const Curve cardPulseUpCurve = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Curve cardPulseDownCurve = Cubic(0.4, 0.0, 0.2, 1.0);
}

/// A8 setup progress (board `design/motion/MoSetup.dc.html`, 7 s loop;
/// keyframe percentages x 7000 ms). Stones lay, checks pop, the last segment
/// drops like a keystone and the done panel rises.
abstract final class AuroraMotionSetup {
  // ── Stone (bar segment) laid: board `.a1`-`.a4`, ~4 % of the loop ────────
  static const Duration lay = Duration(milliseconds: 280);
  static const Curve layCurve = Cubic(0.2, 0.9, 0.25, 1.0);

  /// Opacity a segment starts from before it is laid.
  static const double layFromOpacity = 0.14;

  /// Side and vertical offset a stone settles from (px at 390 pt).
  static const double layOffsetX = 6;
  static const double layOffsetY = 2;

  // ── Step circle check: board `.c1`-`.c5` (9 % to 12 %) ───────────────────
  static const Duration check = Duration(milliseconds: 210);
  static const double checkFromScale = 0.4;
  static const double checkToScale = 1.0;
  static const Curve checkCurve = Curves.easeOut;

  // ── Keystone drop: board `.ak`, 65 % to 75 % (700 ms) ────────────────────
  static const Duration drop = Duration(milliseconds: 700);

  /// Fraction of [drop] held (faded in, raised) before the fall (65 % to 66 %).
  static const double dropHold = 0.1;

  /// Start height of the fall and the height of the small bounce (px).
  static const double dropFrom = 30;
  static const double dropBounce = 3;

  /// Relative weights of the fall (66 to 71 %), the bounce up (71 to 73 %) and
  /// the settle (73 to 75 %).
  static const double dropFallWeight = 5;
  static const double dropBounceWeight = 2;
  static const double dropSettleWeight = 2;
  static const Curve dropFallCurve = Cubic(0.55, 0.0, 0.95, 0.45);
  static const Curve dropBounceCurve = Cubic(0.2, 0.7, 0.4, 1.0);
  static const Curve dropSettleCurve = Cubic(0.6, 0.0, 0.9, 0.5);

  // ── "Your home is set up." panel: board `.dn`, 74 % to 80 % ──────────────
  /// Wait after the drop starts (65 % to 74 %).
  static const Duration panelDelay = Duration(milliseconds: 630);
  static const Duration panelRise = Duration(milliseconds: 420);
  static const double panelRiseFrom = 16;
  static const Curve panelCurve = Cubic(0.2, 0.8, 0.2, 1.0);
}

/// A7 pull to refresh (board `design/motion/MoPull.dc.html`, 4 s loop).
///
/// The pull is driven 1:1 by the finger, not by time: the stones appear as
/// the pull grows. Only the bob and the lock after release run on a clock.
/// Board offsets are in the arch's 100-unit view box (the board's CSS px on
/// the svg).
abstract final class AuroraMotionRefresh {
  /// Edge of the arch box (board: 76 px svg).
  static const double archSize = 76;

  /// Space under the arch inside the indicator.
  static const double archBottomGap = 8;

  /// Pull distance that arms the refresh (before scale).
  static const double triggerDistance = 110;

  /// Height the indicator holds while refreshing (before scale).
  static const double indicatorExtent = 88;

  /// Appear spans as a fraction of the trigger distance, in the board's
  /// order: q0, q4, q1, q3 (stone indexes 0, 4, 1, 3).
  static const List<int> stoneOrder = <int>[0, 4, 1, 3];
  static const List<(double, double)> stoneSpans = <(double, double)>[
    (0.10, 0.30),
    (0.30, 0.50),
    (0.50, 0.70),
    (0.70, 0.90),
  ];

  /// Where each stone comes from (board `m4-q*`), same order as [stoneOrder].
  static const List<Offset> stoneFrom = <Offset>[
    Offset(-6, 2),
    Offset(6, 2),
    Offset(-5, -5),
    Offset(5, -5),
  ];

  /// The keystone appears over the last tenth of the pull, arriving at the
  /// trigger distance.
  static const (double, double) keystoneSpan = (0.90, 1.0);
  static const double keystoneFrom = -24;
  static const double keystoneFloat = -16;

  /// Bob while `onRefresh` runs (board qk 36 to 55 %: 19 % of 4 s).
  static const Duration bobPeriod = Duration(milliseconds: 760);
  static const double bobLow = -12;
  static const double bobHigh = -17;

  /// Position of the bob's peak and end inside one period.
  static const double bobPeak = 7 / 19;
  static const double bobMid = 14 / 19;

  /// Drop and lock (board qk 55 to 64 %: 9 % of 4 s).
  static const Duration lock = Duration(milliseconds: 360);

  /// Phase ends inside [lock]: fall (55 to 60 %), bounce up (to 62 %),
  /// settle (to 64 %).
  static const double lockFallEnd = 5 / 9;
  static const double lockUpEnd = 7 / 9;
  static const double lockBounce = -2;

  /// How long the locked arch stays before the indicator folds away.
  static const Duration lockHold = Duration(milliseconds: 240);

  static const Curve stoneCurve = Cubic(0, 0, 0.58, 1);
  static const Curve fallCurve = Cubic(0.55, 0, 0.95, 0.45);
  static const Curve upCurve = Cubic(0.2, 0.7, 0.4, 1);
  static const Curve settleCurve = Cubic(0.2, 0.8, 0.2, 1);
}

/// A9 sync chip (board `design/motion/EvSync.dc.html`, 5.6 s loop).
abstract final class AuroraMotionSync {
  /// Chip geometry (board).
  static const double height = 34;
  static const double padLeft = 8;
  static const double padRight = 12;
  static const double minWidth = 132;
  static const double archSize = 22;
  static const double gap = 6;
  static const double fontSize = 12.5;

  /// The header grows and shrinks by the chip's height over this.
  static const Duration headerResize = Duration(milliseconds: 200);

  /// Keystone while it waits on the phone (board `#B3B8C7`).
  static const Color keystoneWaiting = Color(0xFFB3B8C7);

  /// Keystone bob while changes wait (board `.sk` 0 to 40 %: four steps of
  /// 10 % of 5.6 s, so one up-and-down is 20 %).
  static const Duration bobPeriod = Duration(milliseconds: 1120);
  static const double bobHigh = -16;
  static const double bobLow = -12;

  /// Lock: coral keystone falls (44 to 49 %), bounces (to 51 %) and settles
  /// (to 53 %) of 5.6 s.
  static const Duration lock = Duration(milliseconds: 504);
  static const double lockFallEnd = 5 / 9;
  static const double lockUpEnd = 7 / 9;
  static const double lockBounce = -4;

  /// Label crossfade (44 to 48 % out, 48 to 53 % in).
  static const Duration labelOut = Duration(milliseconds: 224);
  static const Duration labelIn = Duration(milliseconds: 280);

  /// How long "All synced" or "Couldn't sync" stays (44 to 76 %), then the
  /// chip fades out (76 to 82 %).
  static const Duration hold = Duration(milliseconds: 1792);
  static const Duration fadeOut = Duration(milliseconds: 336);

  static const Curve fallCurve = Cubic(0.55, 0, 0.95, 0.45);
  static const Curve upCurve = Cubic(0.2, 0.7, 0.4, 1);
  static const Curve downCurve = Cubic(0.6, 0, 0.9, 0.5);
}

/// Motion and layout values of the app shell (P11 track C): the floating
/// banners above the tab bar (D5, D9) and the C4 fly into the Docs tab.
///
/// Boards: `design/motion/MxOffline.dc.html`, `MxUpload.dc.html` (banner
/// `left: 12px; right: 12px; bottom: 96px`) and `MmScan.dc.html` (bump and
/// badge). Banner chrome (height, radius, font, in/out timing) is
/// `AuroraMotionOffline`.
abstract final class AuroraMotionShell {
  // ── Floating banner (D5, D9) ─────────────────────────────────────────────

  /// Gap to each side of the screen (board `left: 12px; right: 12px`).
  static const double bannerSide = 12;

  /// Distance from the bottom of the screen to the banner's bottom edge
  /// (board `bottom: 96px`: 12 px above the 84 px tab bar).
  static const double bannerBottom = 96;

  // ── C4: the page flies into the Docs tab (MmScan) ────────────────────────

  /// The page leaves from the middle of the screen at this size.
  static const double flyStartWidth = 120;
  static const double flyStartHeight = 156;

  /// The flight. The board leaves ~1.15 s between the page straightening and
  /// the bump; the flight itself is the middle of it.
  static const Duration flyDuration = Duration(milliseconds: 550);

  /// The page shrinks to this fraction of its start size on arrival.
  static const double flyEndScale = 0.2;

  /// The page has faded out by this fraction of the flight.
  static const double flyFadeFrom = 0.7;

  /// The snapshot is decoded this wide, never the full-resolution photo.
  static const int flySnapshotCacheWidth = 240;

  // ── Docs tab bump and badge (MmScan d8, d9) ──────────────────────────────

  /// The icon grows to 1.3 in 120 ms (`out`), then settles in 230 ms
  /// (`overshoot`).
  static const double bumpScale = 1.3;
  static const Duration bumpUp = Duration(milliseconds: 120);
  static const Duration bumpDown = Duration(milliseconds: 230);

  /// The badge pops from 0 to 1 in 230 ms (`overshoot`).
  static const Duration badgePop = Duration(milliseconds: 230);

  /// Badge chrome: 18 px high pill, 11 px / 800 count, 2 px paper ring, sitting
  /// 9 px past the icon's right edge and 6 px above its top.
  static const double badgeSize = 18;
  static const double badgeFont = 11;
  static const double badgeRing = 2;
  static const double badgeOutsetRight = 9;
  static const double badgeOutsetTop = 6;
}

/// C2 (spec row C2, board MmBudget): the receipt that came with an expense
/// shrinks into the end of the budget bar before the bar grows.
abstract final class AuroraMotionBudgetFly {
  /// Spec C2: "receipt shrinks into the end of the bar (500 ms)".
  static const Duration duration = Duration(milliseconds: 500);

  /// The receipt starts to fade this far into the flight (0..1); it is gone
  /// when it lands.
  static const double fadeFrom = 0.6;

  /// Width the snapshot is decoded at: a thumbnail, never the full photo.
  static const int snapshotCacheWidth = 96;
}
