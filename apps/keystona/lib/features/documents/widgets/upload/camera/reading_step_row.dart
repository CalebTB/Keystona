import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_docs_b.dart';
import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/theme/aurora_radius.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_loader.dart';

enum ReadingStepState { pending, active, done }

/// One line on the reading card: a status dot, the step, and what it found.
///
/// C5: a value that arrives lights lime, travels down into its place and gets
/// a READ tag. It animates only when [found] arrives (a real OCR event, S7);
/// [claimDelay] lets the card space several arrivals 450 ms apart.
class ReadingStepRow extends StatefulWidget {
  const ReadingStepRow({
    super.key,
    required this.title,
    required this.state,
    this.found,
    this.claimDelay,
    this.onRevealed,
  });

  final String title;
  final ReadingStepState state;

  /// What this step found, shown under the title once it is done.
  final String? found;

  /// Asked once, when [found] first arrives: how long to wait before this
  /// value lights. Null means no wait.
  final Duration Function()? claimDelay;

  /// Called when the value and its READ tag have landed.
  final VoidCallback? onRevealed;

  @override
  State<ReadingStepRow> createState() => _ReadingStepRowState();
}

class _ReadingStepRowState extends State<ReadingStepRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Animation<double> _travel = const AlwaysStoppedAnimation<double>(1);
  Animation<double> _tag = const AlwaysStoppedAnimation<double>(1);
  bool _started = false;

  bool get _showsFound =>
      widget.state == ReadingStepState.done && widget.found != null;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeStart();
  }

  @override
  void didUpdateWidget(ReadingStepRow old) {
    super.didUpdateWidget(old);
    _maybeStart();
  }

  void _maybeStart() {
    if (_started || !_showsFound) return;
    _started = true;
    final animates = AuroraMotion.of(context).animates();
    final wait = animates
        ? (widget.claimDelay?.call() ?? Duration.zero)
        : Duration.zero;
    final travel = animates
        ? AuroraMotionUpload.scanFoundTravel
        : AuroraMotion.fade;
    final pop = animates ? AuroraMotionUpload.scanReadPop : Duration.zero;
    final total = wait + travel + pop;
    _c.duration = total;
    double at(Duration d) => d.inMicroseconds / total.inMicroseconds;
    _travel = CurvedAnimation(
      parent: _c,
      curve: Interval(at(wait), at(wait + travel), curve: AuroraMotion.out),
    );
    _tag = CurvedAnimation(
      parent: _c,
      curve: Interval(at(wait + travel), 1, curve: AuroraMotion.overshoot),
    );
    _c.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onRevealed?.call();
    });
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final state = widget.state;
    final dim = state == ReadingStepState.pending;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Dot(state: state),
        SizedBox(width: a.of(AuroraSpacing.space5)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                style: AuroraType.button.copyWith(
                  fontWeight: state == ReadingStepState.active
                      ? FontWeight.w700
                      : FontWeight.w600,
                  color: dim ? AuroraColors.inkPlaceholder : AuroraColors.ink,
                ),
              ),
              if (_showsFound) ...[
                SizedBox(height: a.of(AuroraSpacing.space1)),
                _Found(text: widget.found!, travel: _travel, tag: _tag),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The found value (lime while it lands, then cobalt text) and its READ tag.
class _Found extends StatelessWidget {
  const _Found({required this.text, required this.travel, required this.tag});

  final String text;
  final Animation<double> travel;
  final Animation<double> tag;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AnimatedBuilder(
      animation: Listenable.merge([travel, tag]),
      builder: (context, _) {
        final t = travel.value;
        return Row(
          children: [
            Flexible(
              child: Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(
                    0,
                    a.of(AuroraMotionUpload.scanFoundFromDy) * (1 - t),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AuroraRadius.sm,
                      color: AuroraColors.lime.withValues(
                        alpha: (1 - t).clamp(0.0, 1.0),
                      ),
                    ),
                    child: Text(
                      text,
                      style: AuroraType.chip.copyWith(
                        color: AuroraColors.cobalt,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            if (tag.value > 0)
              Transform.scale(
                scale:
                    AuroraMotionUpload.scanReadFromScale +
                    (1 - AuroraMotionUpload.scanReadFromScale) * tag.value,
                child: Opacity(
                  opacity: tag.value.clamp(0.0, 1.0),
                  child: const _ReadTag(),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ReadTag extends StatelessWidget {
  const _ReadTag();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space3,
        vertical: AuroraSpacing.space1,
      ),
      decoration: const BoxDecoration(
        color: AuroraColors.lime,
        borderRadius: AuroraRadius.full,
      ),
      child: Text(
        'READ',
        style: AuroraType.chip.copyWith(
          color: AuroraColors.olive,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.state});

  final ReadingStepState state;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraUploadSizes.stepDot);
    return Semantics(
      label: switch (state) {
        ReadingStepState.done => 'Done',
        ReadingStepState.active => 'In progress',
        ReadingStepState.pending => 'Waiting',
      },
      child: switch (state) {
        ReadingStepState.done => Container(
          width: side,
          height: side,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AuroraColors.lime,
            border: Border.all(
              color: AuroraColors.olive,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: Icon(
            Icons.check,
            size: a.of(AuroraUploadSizes.stepCheck),
            color: AuroraColors.olive,
          ),
        ),
        ReadingStepState.active => SizedBox(
          width: side,
          height: side,
          child: AuroraLoader(size: side / a.factor),
        ),
        ReadingStepState.pending => Container(
          width: side,
          height: side,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AuroraColors.inkBorderStrong,
              width: AuroraBorders.emphasis,
            ),
          ),
        ),
      },
    );
  }
}
