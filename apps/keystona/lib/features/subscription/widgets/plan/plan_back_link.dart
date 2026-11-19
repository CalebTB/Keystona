import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// "‹ Settings" at the top left of a pushed Settings screen.
class PlanBackLink extends StatelessWidget {
  const PlanBackLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: AuroraPressable(
        onTap: onTap,
        semanticLabel: label,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.minTouch),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.chevron_left_rounded,
                size: a.of(AuroraIconSizes.lg),
                color: AuroraColors.ink,
              ),
              Text(label, style: AuroraType.button),
            ],
          ),
        ),
      ),
    );
  }
}
