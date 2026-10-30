import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_b.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';

/// The coral dot before "SET UP YOUR HOME". A ring grows out of it and fades,
/// unless the system asks for reduced motion.
class SetupPulseDot extends StatefulWidget {
  const SetupPulseDot({super.key});

  @override
  State<SetupPulseDot> createState() => _SetupPulseDotState();
}

class _SetupPulseDotState extends State<SetupPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AuroraDurations.pulse,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(AuroraSetupSizes.eyebrowDot);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AuroraColors.coral,
            boxShadow: [
              BoxShadow(
                color: AuroraColors.coral.withValues(
                  alpha: (1 - _controller.value) * AuroraOpacity.ghost,
                ),
                spreadRadius:
                    _controller.value * a.of(AuroraSetupSizes.pulseRing),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
