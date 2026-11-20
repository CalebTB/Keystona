import 'package:flutter/widgets.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_dev.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// Every motion token with its value. Duration tokens replay on tap: a dot
/// slides along a track in that duration, on `out`.
class MotionTokenList extends StatelessWidget {
  const MotionTokenList({super.key});

  static const List<(String, Duration)> _animations = [
    ('press', AuroraMotion.press),
    ('tab', AuroraMotion.tab),
    ('push', AuroraMotion.push),
    ('pop', AuroraMotion.pop),
    ('cardGrow', AuroraMotion.cardGrow),
    ('cardShrink', AuroraMotion.cardShrink),
    ('sheetIn', AuroraMotion.sheetIn),
    ('sheetOut', AuroraMotion.sheetOut),
    ('step', AuroraMotion.step),
    ('search', AuroraMotion.search),
    ('dialog', AuroraMotion.dialog),
    ('row', AuroraMotion.row),
    ('flash', AuroraMotion.flash),
    ('shake', AuroraMotion.shake),
    ('buttonSpinnerDelay', AuroraMotion.buttonSpinnerDelay),
    ('fade', AuroraMotion.fade),
    ('switchKnob', AuroraMotion.switchKnob),
    ('standard', AuroraMotion.standard),
    ('pulse', AuroraMotion.pulse),
    ('shimmer', AuroraMotion.shimmer),
    ('completeCheck', AuroraMotion.completeCheck),
    ('completeDim', AuroraMotion.completeDim),
    ('completeCollapse', AuroraMotion.completeCollapse),
  ];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, d) in _animations) _TokenRow(name: name, duration: d),
        _TextRow(name: 'pressScale', value: '${AuroraMotion.pressScale}'),
        _TextRow(
          name: 'pressScaleCircle',
          value: '${AuroraMotion.pressScaleCircle}',
        ),
        _TextRow(
          name: 'dialogStartScale',
          value: '${AuroraMotion.dialogStartScale}',
        ),
        _TextRow(name: 'shakeOffsets', value: '${AuroraMotion.shakeOffsets}'),
        const _TextRow(name: 'out', value: 'cubic-bezier(.2, .8, .2, 1)'),
        const _TextRow(name: 'inn', value: 'cubic-bezier(.4, 0, 1, 1)'),
        const _TextRow(name: 'overshoot', value: 'cubic-bezier(.2, 1.25, .35, 1)'),
        const _TextRow(
          name: 'spring',
          value: 'mass 1, stiffness 380, damping 30',
        ),
        const _TextRow(
          name: 'springBouncy',
          value: 'mass 1, stiffness 420, damping 18',
        ),
        _TextRow(
          name: 'captureSheetDelay (O1)',
          value: '${AuroraMotion.captureSheetDelay.inMilliseconds} ms',
        ),
        _TextRow(
          name: 'firstLaunchArchSkippable (O5)',
          value: '${AuroraMotion.firstLaunchArchSkippable}',
        ),
        const _TextRow(
          name: 'perfBaselineDevice (O6)',
          value: AuroraMotion.perfBaselineDevice,
        ),
        _TextRow(
          name: 'hapticThrottle',
          value: '${AuroraMotion.hapticThrottle.inMilliseconds} ms',
        ),
        _TextRow(
          name: 'undo / undoDelete',
          value:
              '${AuroraMotion.undo.inSeconds} s / ${AuroraMotion.undoDelete.inSeconds} s',
        ),
        _TextRow(
          name: 'searchDebounce',
          value: '${AuroraMotion.searchDebounce.inMilliseconds} ms',
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
      ],
    );
  }
}

class _TextRow extends StatelessWidget {
  const _TextRow({required this.name, required this.value});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(name, style: AuroraType.rowTitle)),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: AuroraType.meta),
          ),
        ],
      ),
    );
  }
}

class _TokenRow extends StatefulWidget {
  const _TokenRow({required this.name, required this.duration});

  final String name;
  final Duration duration;

  @override
  State<_TokenRow> createState() => _TokenRowState();
}

class _TokenRowState extends State<_TokenRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final dot = a.of(AuroraDevSizes.dot);
    return AuroraPressable(
      onTap: () => _controller.forward(from: 0),
      semanticLabel: 'Replay ${widget.name}',
      enforceTouchTarget: true,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(widget.name, style: AuroraType.rowTitle)),
                Text(
                  '${widget.duration.inMilliseconds} ms',
                  style: AuroraType.meta,
                ),
              ],
            ),
            SizedBox(height: a.of(AuroraSpacing.space2)),
            SizedBox(
              height: dot,
              child: LayoutBuilder(
                builder: (context, box) {
                  final travel = box.maxWidth - dot;
                  return Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      DecoratedBox(
                        decoration: const BoxDecoration(
                          color: AuroraColors.inkBorder,
                          borderRadius: AuroraRadius.full,
                        ),
                        child: SizedBox(
                          width: box.maxWidth,
                          height: a.of(AuroraDevSizes.trackHeight),
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) => Transform.translate(
                          offset: Offset(
                            travel *
                                AuroraMotion.out.transform(_controller.value),
                            0,
                          ),
                          child: child,
                        ),
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AuroraColors.cobalt,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(dimension: dot),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
