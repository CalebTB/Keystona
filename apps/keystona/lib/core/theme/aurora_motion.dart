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

  /// Lime flash on a row that was just added or saved.
  static const Duration flash = Duration(milliseconds: 1000);

  /// Invalid-field shake.
  static const Duration shake = Duration(milliseconds: 300);

  /// A button shows its loader only after this long.
  static const Duration buttonSpinnerDelay = Duration(milliseconds: 300);

  /// B8: from the server ack (or queued write) to the pop, so "Saved"
  /// finishes before the page leaves (spec: ~700 ms total).
  static const Duration saveHold = Duration(milliseconds: 700);

  /// Reduce Motion fallback: every animation becomes this crossfade (R8).
  static const Duration fade = Duration(milliseconds: 150);

  /// C13 switch knob slide (board MmControls).
  static const Duration switchKnob = Duration(milliseconds: 220);

  // Named tokens for animations that existed before the spec and have no
  // spec row. Each cites its source and is rebuilt in the patch named.

  /// Small state changes that need no spec row: chevron rotation, expand and
  /// collapse, a colour change. Kit default for a "fast" UI transition.
  static const Duration standard = Duration(milliseconds: 200);

  /// Coral overdue-dot pulse (kit `kpulse`, Home setup and Docs expiring).
  static const Duration pulse = Duration(milliseconds: 1800);

  /// Skeleton shimmer sweep (kit skeleton). Replaced by one shared
  /// controller in P3 (C10).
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
  static const LaunchSpan firstLaunchExit =
      LaunchSpan(introMs + 3520, introMs + 3840);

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
