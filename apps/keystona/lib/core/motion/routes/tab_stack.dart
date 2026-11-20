import 'package:flutter/widgets.dart';

import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';

/// B6: the tab container. Every branch stays alive (state and scroll kept).
/// The incoming branch fades in over [AuroraMotion.tab] with an
/// [AuroraMotion.tabRise] upward rise on `out`; there is no slide. Hidden
/// branches are off stage (no paint, hit testing or semantics) and their
/// tickers are muted. Reduce Motion: a [AuroraMotion.fade] crossfade, no rise.
class AuroraTabStack extends StatefulWidget {
  const AuroraTabStack({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<AuroraTabStack> createState() => _AuroraTabStackState();
}

class _AuroraTabStackState extends State<AuroraTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotion.tab,
    value: 1,
  );

  @override
  void didUpdateWidget(AuroraTabStack old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _controller.duration = AuroraMotion.of(
        context,
      ).duration(AuroraMotion.tab);
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = AuroraMotion.of(context).reduceMotion;
    final rise = reduce ? 0.0 : context.aurora.of(AuroraMotion.tabRise);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          // Same widget types for active and inactive, so a branch never
          // loses its state when it changes role.
          Offstage(
            offstage: i != widget.currentIndex,
            child: TickerMode(
              enabled: i == widget.currentIndex,
              child: AnimatedBuilder(
                animation: i == widget.currentIndex
                    ? _controller
                    : kAlwaysCompleteAnimation,
                child: widget.children[i],
                builder: (_, child) {
                  final t = i == widget.currentIndex
                      ? AuroraMotion.out.transform(_controller.value)
                      : 1.0;
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, rise * (1 - t)),
                      child: child,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
