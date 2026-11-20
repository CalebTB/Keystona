import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../motion/arch/arch_geometry.dart';
import '../../motion/arch/arch_painter.dart';
import '../../motion/haptics.dart';
import '../../motion/motion_flags.dart';
import '../../motion/motion_scope.dart';
import '../../theme/aurora_arch.dart';
import '../../theme/aurora_colors.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import 'save_flow.dart';
import 'save_copy.dart';

double _seg(double ms, Duration start, Duration length, [Curve? curve]) {
  final t = ((ms - start.inMilliseconds) / length.inMilliseconds).clamp(
    0.0,
    1.0,
  );
  return (curve ?? AuroraMotionSave.linear).transform(t);
}

/// The inside of a button pill: the label, the in-button arch (A4) and the
/// Save animation (A5, spec S1), driven by [status].
///
/// One controller covers build (while saving) and saved. The label is always
/// laid out (invisibly when something else shows), together with "Saved", so
/// the button width never changes. The wash and the letters are transforms
/// and paints only.
class PillContent extends StatefulWidget {
  const PillContent({
    super.key,
    required this.label,
    required this.textStyle,
    required this.foreground,
    required this.padding,
    required this.status,
    this.minContentHeight = 0,
  });

  final String label;
  final TextStyle textStyle;
  final Color foreground;
  final EdgeInsets padding;
  final SaveStatus status;
  final double minContentHeight;

  @override
  State<PillContent> createState() => _PillContentState();
}

class _PillContentState extends State<PillContent>
    with SingleTickerProviderStateMixin {
  static final double _totalMs = AuroraMotionSave.total.inMilliseconds
      .toDouble();
  static final double _buildFrac =
      AuroraMotionSave.build.inMilliseconds / _totalMs;
  static final double _lockMs =
      (AuroraMotionSave.build + AuroraMotionSave.keystoneDrop).inMilliseconds
          .toDouble();

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AuroraMotionSave.total,
  )..addListener(_onTick);

  Timer? _delay;
  bool _archShown = false;
  bool _lockFired = false;
  MotionSettings _motion = const MotionSettings();

  bool get _animates => _motion.animates(MotionGroup.arch);

  @override
  void initState() {
    super.initState();
    if (widget.status == SaveStatus.saving) _startSaving();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion = AuroraMotion.of(context);
  }

  @override
  void didUpdateWidget(PillContent old) {
    super.didUpdateWidget(old);
    if (old.status == widget.status) return;
    _delay?.cancel();
    switch (widget.status) {
      case SaveStatus.idle:
        _reset();
      case SaveStatus.saving:
        _reset();
        _startSaving();
      case SaveStatus.saved:
      case SaveStatus.savedQueued:
        _startSaved();
      case SaveStatus.failed:
        AuroraHaptics.warning(context);
        _reset();
    }
  }

  void _reset() {
    _c.stop();
    _c.value = 0;
    _archShown = false;
    _lockFired = false;
  }

  void _startSaving() {
    _delay = Timer(AuroraMotion.buttonSpinnerDelay, () {
      if (!mounted || widget.status != SaveStatus.saving) return;
      setState(() => _archShown = true);
      if (_animates) _c.animateTo(_buildFrac, duration: AuroraMotionSave.build);
    });
  }

  void _startSaved() {
    _lockFired = false;
    if (!_animates) {
      // Reduce Motion: the button turns lime and "Saved" fades (150 ms).
      AuroraHaptics.success(context);
      _c
        ..value = 0
        ..animateTo(1, duration: AuroraMotion.fade);
      return;
    }
    if (_c.value < _buildFrac) _c.value = _buildFrac;
    _c.animateTo(
      1,
      duration: AuroraMotionSave.saved,
      curve: AuroraMotionSave.linear,
    );
  }

  void _onTick() {
    if (_lockFired || !_animates) return;
    final saved =
        widget.status == SaveStatus.saved ||
        widget.status == SaveStatus.savedQueued;
    if (saved && _c.value * _totalMs >= _lockMs) {
      _lockFired = true;
      AuroraHaptics.success(context);
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _c.dispose();
    super.dispose();
  }

  bool get _isSaved => widget.status == SaveStatus.saved;
  bool get _isQueued => widget.status == SaveStatus.savedQueued;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final archEdge = a.of(AuroraMotionSave.buttonArchSize);
    final geometry = ArchGeometry.forSize(archEdge);
    final hopUnits = AuroraMotionSave.hopPx * AuroraArch.viewBox / archEdge;
    final style = widget.textStyle;
    final savedStyle = style.copyWith(color: AuroraColors.oliveDeep);
    final animates = _animates;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final ms = _c.value * _totalMs;
        final saved = _isSaved || _isQueued;
        final showArch =
            (_archShown || saved) && widget.status != SaveStatus.failed;
        final p = _c.value;

        final double washT;
        if (!_isSaved) {
          washT = 0;
        } else if (animates) {
          washT = _seg(
            ms - AuroraMotionSave.build.inMilliseconds,
            AuroraMotionSave.washStart,
            AuroraMotionSave.washEnd - AuroraMotionSave.washStart,
            AuroraMotion.out,
          );
        } else {
          washT = p;
        }

        return Stack(
          alignment: Alignment.center,
          children: [
            if (washT > 0)
              Positioned.fill(
                child: CustomPaint(painter: _WashPainter(progress: washT)),
              ),
            Padding(
              padding: widget.padding,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Sizing: the label and "Saved" are always laid out, so the
                  // width never moves.
                  Opacity(
                    opacity: 0,
                    child: _sizer(context, widget.label, style),
                  ),
                  // "Saved" is sized letter by letter, exactly as [_Letters]
                  // lays it out (separate glyphs are wider than the word).
                  Opacity(
                    opacity: 0,
                    child: _letterSizer(context, SaveCopy.saved, savedStyle),
                  ),
                  Opacity(
                    opacity: (showArch || saved) ? 0 : 1,
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: style.copyWith(color: widget.foreground),
                    ),
                  ),
                  if (showArch && (animates || !saved))
                    _arch(archEdge, geometry, ms, hopUnits, animates),
                  if (_isSaved)
                    animates
                        // A header can squeeze the pill below the width of
                        // "Saved"; shrink the word rather than overflow.
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _Letters(
                              ms: ms - AuroraMotionSave.build.inMilliseconds,
                              style: savedStyle,
                              risePx: a.of(AuroraMotionSave.letterRisePx),
                            ),
                          )
                        : Opacity(
                            opacity: p,
                            child: Text(SaveCopy.saved, style: savedStyle),
                          ),
                  if (_isQueued)
                    Positioned.fill(
                      child: Opacity(
                        opacity: animates
                            ? _seg(
                                ms - AuroraMotionSave.build.inMilliseconds,
                                AuroraMotionSave.keystoneDrop,
                                AuroraMotionSave.letterRise,
                              )
                            : p,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            SaveCopy.savedQueued,
                            maxLines: 1,
                            style: style.copyWith(color: widget.foreground),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// An invisible [RichText] (not a [Text], so finders and semantics see
  /// only the visible label) that keeps the width fixed.
  Widget _sizer(BuildContext context, String text, TextStyle style) =>
      ExcludeSemantics(
        child: RichText(
          maxLines: 1,
          textScaler: MediaQuery.textScalerOf(context),
          text: TextSpan(
            text: text,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
        ),
      );

  /// Like [_sizer], but one [RichText] per letter, matching [_Letters].
  Widget _letterSizer(BuildContext context, String text, TextStyle style) =>
      ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final ch in text.split(''))
              RichText(
                maxLines: 1,
                textScaler: MediaQuery.textScalerOf(context),
                text: TextSpan(
                  text: ch,
                  style: DefaultTextStyle.of(context).style.merge(style),
                ),
              ),
          ],
        ),
      );

  Widget _arch(
    double edge,
    ArchGeometry geometry,
    double ms,
    double hopUnits,
    bool animates,
  ) {
    final queued = _isQueued;
    return SizedBox.square(
      dimension: edge,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: ArchPainter(
              geometry: geometry,
              tone: ArchTone.white,
              pose: animates
                  ? archPoseAt(ms, hopUnits, queued: queued)
                  : ArchPose.rest,
            ),
          ),
        ),
      ),
    );
  }
}

/// The in-button arch at [ms] on the combined build + saved timeline:
/// stones build 70 ms apart, the keystone floats in; after [AuroraMotionSave.build]
/// it drops and locks, the whole arch hops and (unless [queued]) goes olive.
@visibleForTesting
ArchPose archPoseAt(double ms, double hopUnits, {bool queued = false}) {
  const float = AuroraMotionSave.keystoneFloat;
  final pier = _seg(
    ms,
    Duration.zero,
    AuroraMotionSave.stoneIn,
    AuroraMotion.out,
  );
  final outer = _seg(
    ms,
    AuroraMotionSave.stoneStep,
    AuroraMotionSave.stoneIn,
    AuroraMotion.out,
  );
  final keyIn = _seg(
    ms,
    AuroraMotionSave.stoneStep * 2,
    AuroraMotionSave.keystoneFloatIn,
    AuroraMotion.out,
  );
  final s = ms - AuroraMotionSave.build.inMilliseconds;
  final drop = _seg(
    s,
    Duration.zero,
    AuroraMotionSave.keystoneDrop,
    AuroraMotion.overshoot,
  );
  final hop = math.sin(
    math.pi *
        _seg(s, AuroraMotionSave.keystoneDrop, AuroraMotionSave.hopLength),
  );
  final wash = queued
      ? 0.0
      : _seg(
          s,
          AuroraMotionSave.washStart,
          AuroraMotionSave.washEnd - AuroraMotionSave.washStart,
          AuroraMotion.out,
        );
  final fadeOut = _seg(
    s,
    AuroraMotionSave.keystoneDrop,
    AuroraMotionSave.hopLength,
  );
  final keep = 1 - fadeOut;
  final stone = Color.lerp(AuroraColors.paper, AuroraColors.olive, wash)!;
  StonePose outerPose() =>
      StonePose(opacity: outer, offset: Offset(0, (1 - outer) * 6));
  return ArchPose(
    leftPier: StonePose(
      opacity: pier,
      scaleY: pier,
      origin: Alignment.bottomCenter,
    ),
    rightPier: StonePose(
      opacity: pier,
      scaleY: pier,
      origin: Alignment.bottomCenter,
    ),
    stones: [
      outerPose(),
      StonePose(opacity: keyIn, offset: Offset(0, -float * keyIn * (1 - drop))),
      outerPose(),
    ],
    whole: StonePose(
      opacity: keep,
      offset: Offset(0, -hopUnits * hop),
      scale: 1 + (AuroraMotionSave.hopScale - 1) * hop,
    ),
    tone: ArchTone(stone: stone, key: stone),
  );
}

class _WashPainter extends CustomPainter {
  const _WashPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final r = progress * size.bottomRight(Offset.zero).distance / 2;
    canvas.drawCircle(
      size.center(Offset.zero),
      r,
      Paint()..color = AuroraColors.lime,
    );
  }

  @override
  bool shouldRepaint(_WashPainter old) => old.progress != progress;
}

/// "Saved", one letter every 60 ms from the lock, each rising with overshoot.
/// Glyphs are laid out once; only transforms and opacity change.
class _Letters extends StatelessWidget {
  const _Letters({required this.ms, required this.style, required this.risePx});

  /// Milliseconds since the saved phase began.
  final double ms;
  final TextStyle style;
  final double risePx;

  @override
  Widget build(BuildContext context) {
    final letters = SaveCopy.saved.split('');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < letters.length; i++) _letter(letters[i], i),
      ],
    );
  }

  Widget _letter(String ch, int i) {
    final t = _seg(
      ms,
      AuroraMotionSave.keystoneDrop + AuroraMotionSave.letterStep * i,
      AuroraMotionSave.letterRise,
      AuroraMotion.overshoot,
    );
    return Opacity(
      opacity: t.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1 - t) * risePx),
        child: Text(ch, style: style),
      ),
    );
  }
}
