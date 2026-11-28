import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_odometer.dart';
import '../../models/docs_expiry.dart';
import '../../models/expiry_labels.dart';

/// What the countdown has already shown this session, so "rings once" means
/// once per first appearance of a document, not once per rebuild, and a
/// count that moved while the app was away rolls from the old number.
///
/// Holds only ids, day counts and flags; never document content.
abstract final class ExpiryCountdownMemory {
  static final Set<String> _rung = <String>{};
  static final Map<String, int> _lastDays = <String, int>{};

  /// True the first time it is asked for [id]; false afterwards.
  static bool claimRing(String id) => _rung.add(id);

  /// The day count last shown for [id], if any.
  static int? lastDays(String id) => _lastDays[id];

  static void remember(String id, int days) => _lastDays[id] = days;

  @visibleForTesting
  static void reset() {
    _rung.clear();
    _lastDays.clear();
  }
}

/// Runs [action] once the content around [context] is actually visible: the
/// screen's skeleton-to-content reveal (an ancestor opacity below 1) has
/// finished. Without a reveal in progress it runs on the next frame.
///
/// Polls once per frame; the reveal itself drives those frames, so nothing
/// keeps the app awake. Gives up quietly if [context] unmounts.
void _afterReveal(BuildContext context, VoidCallback action) {
  void check(Duration _) {
    if (!context.mounted) return;
    final fade = context.findAncestorRenderObjectOfType<RenderOpacity>();
    if (fade != null && fade.opacity < 1) {
      SchedulerBinding.instance.addPostFrameCallback(check);
      return;
    }
    action();
  }

  SchedulerBinding.instance.addPostFrameCallback(check);
}

/// C3: the day chip. The number rolls when the count changes (date math
/// only, no timers) and the outline and text colour cross-fade over 200 ms
/// when the tone changes. Words always carry the status ("8 DAYS").
///
/// The first time [docId] shows in a session the count runs up from 0 once
/// the page is revealed; later it rolls from the count last shown, so a day
/// that passed while the app was away is seen. Reduce Motion: static.
class ExpiryCountdownChip extends StatefulWidget {
  const ExpiryCountdownChip({
    super.key,
    required this.docId,
    required this.expiry,
  });

  final String docId;
  final DocsExpiry expiry;

  @override
  State<ExpiryCountdownChip> createState() => _ExpiryCountdownChipState();
}

class _ExpiryCountdownChipState extends State<ExpiryCountdownChip> {
  late int _shown;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final days = widget.expiry.days;
    final before = ExpiryCountdownMemory.lastDays(widget.docId);
    // First time this session: run in from zero. Seen before: roll from the
    // count last shown (a no-op when it has not moved).
    _shown = before ?? 0;
    ExpiryCountdownMemory.remember(widget.docId, days);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final days = widget.expiry.days;
    if (_shown == days) return;
    if (!AuroraMotion.of(context).animates() || !_rolls(days)) {
      _shown = days;
      return;
    }
    // Roll only once the page is revealed, so the whole roll is seen.
    _afterReveal(context, () {
      if (mounted) setState(() => _shown = widget.expiry.days);
    });
  }

  @override
  void didUpdateWidget(ExpiryCountdownChip old) {
    super.didUpdateWidget(old);
    if (old.expiry.days != widget.expiry.days) {
      ExpiryCountdownMemory.remember(widget.docId, widget.expiry.days);
      _shown = widget.expiry.days;
    }
  }

  static bool _rolls(int days) => days >= 1 && days <= _rollMax;

  static const int _rollMax = 59;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final expiry = widget.expiry;
    final (border, foreground) = switch (expiry.tone) {
      DocsExpiryTone.urgent => (AuroraColors.coral, AuroraColors.coralDeep),
      DocsExpiryTone.soon => (AuroraColors.amber, AuroraColors.amberDeep),
      DocsExpiryTone.far => (AuroraColors.cobalt, AuroraColors.cobaltDeep),
    };
    final motion = AuroraMotion.of(context);
    final duration = motion.duration(AuroraMotionDocs.chipColor);
    final label = ExpiryLabels.chip(expiry.days);
    final rolls = _rolls(expiry.days);

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: foreground),
          duration: duration,
          builder: (context, fg, _) {
            final color = fg ?? foreground;
            final style = AuroraType.labelSm.copyWith(color: color);
            return TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: border),
              duration: duration,
              builder: (context, line, _) => Container(
                padding: a.symmetric(
                  horizontal: AuroraSpacing.space3,
                  vertical: AuroraSpacing.space1,
                ),
                decoration: BoxDecoration(
                  color: AuroraColors.paper,
                  borderRadius: AuroraRadius.full,
                  border: Border.all(
                    color: line ?? border,
                    width: AuroraBorders.regular,
                  ),
                ),
                child: rolls
                    ? AuroraOdometer(
                        value: _shown,
                        style: style,
                        suffix: _shown == 1 ? ' DAY' : ' DAYS',
                      )
                    : Text(label, style: style),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// C3 bell: the document tile wobbles once when the document is inside its
/// reminder window ([ring] true) the first time it appears. Later rebuilds
/// and remounts stay still. Reduce Motion: no wobble.
class ExpiryBell extends StatefulWidget {
  const ExpiryBell({
    super.key,
    required this.docId,
    required this.ring,
    required this.child,
  });

  final String docId;
  final bool ring;
  final Widget child;

  @override
  State<ExpiryBell> createState() => _ExpiryBellState();
}

class _ExpiryBellState extends State<ExpiryBell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotionDocs.bellRing,
  );
  bool _checked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checked) {
      _checked = true;
      _maybeRing();
    }
  }

  @override
  void didUpdateWidget(ExpiryBell old) {
    super.didUpdateWidget(old);
    if (!old.ring && widget.ring) _maybeRing();
  }

  void _maybeRing() {
    if (!widget.ring || !ExpiryCountdownMemory.claimRing(widget.docId)) {
      return;
    }
    if (!AuroraMotion.of(context).animates()) return;
    // The page fades in from its skeleton first; wobble once it is visible.
    _afterReveal(context, () {
      if (mounted) _controller.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static final Animatable<double> _angle =
      TweenSequence<double>(<TweenSequenceItem<double>>[
        for (var i = 0; i < AuroraMotionDocs.bellAngles.length - 1; i++)
          TweenSequenceItem<double>(
            tween: Tween<double>(
              begin: AuroraMotionDocs.bellAngles[i],
              end: AuroraMotionDocs.bellAngles[i + 1],
            ).chain(CurveTween(curve: AuroraMotion.out)),
            weight: 1,
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.rotate(
        angle: _angle.evaluate(_controller) * math.pi / 180,
        alignment: AuroraMotionDocs.bellPivot,
        child: child,
      ),
    );
  }
}
