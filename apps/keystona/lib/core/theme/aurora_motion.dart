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

  /// Shake offsets in logical px, in order: ±8, ±6, ±2, then rest. Multiply
  /// by `context.aurora` where the layout scales. P2 checks them against the
  /// TrValidate board.
  static const List<double> shakeOffsets = <double>[
    -8, 8, -6, 6, -2, 2, 0, //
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
