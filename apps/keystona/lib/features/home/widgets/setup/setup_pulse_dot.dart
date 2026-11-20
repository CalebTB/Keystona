import 'package:flutter/material.dart';

import '../../../../core/motion/motion_loop.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';

/// The coral dot before "SET UP YOUR HOME". A ring grows out of it and fades,
/// unless Reduce Motion or Low Power Mode is on; it then rests as a plain dot.
class SetupPulseDot extends StatefulWidget {
  const SetupPulseDot({super.key});

  @override
  State<SetupPulseDot> createState() => _SetupPulseDotState();
}

class _SetupPulseDotState extends State<SetupPulseDot>
    with SingleTickerProviderStateMixin, MotionLoopMixin<SetupPulseDot> {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraMotion.pulse,
  );

  @override
  AnimationController get loopController => _controller;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(AuroraSetupSizes.eyebrowDot);
    // The ring ends as wide as the dot plus the ring on both sides.
    final grow = 1 + 2 * a.of(AuroraSetupSizes.pulseRing) / size;
    final ring = ScaleTransition(
      scale: Tween<double>(
        begin: 1,
        end: grow,
      ).animate(_controller),
      child: FadeTransition(
        opacity: Tween<double>(
          begin: AuroraOpacity.ghost,
          end: 0,
        ).animate(_controller),
        child: _disc(size),
      ),
    );
    // Transform and opacity only, inside a RepaintBoundary: the ring never
    // relayouts or repaints the page around it.
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: RepaintBoundary(
          child: Stack(
            clipBehavior: Clip.none,
            children: [ring, _disc(size)],
          ),
        ),
      ),
    );
  }

  static Widget _disc(double size) => DecoratedBox(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: AuroraColors.coral,
    ),
    child: SizedBox(width: size, height: size),
  );
}
