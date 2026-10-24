import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';

/// "‹ Project name" on the left, Reorder / Done pill on the right.
class PhasesTopBar extends StatelessWidget {
  const PhasesTopBar({
    super.key,
    required this.backLabel,
    required this.onBack,
    required this.reordering,
    required this.onToggleReorder,
    this.canReorder = true,
  });

  final String backLabel;
  final VoidCallback onBack;
  final bool reordering;
  final VoidCallback onToggleReorder;

  /// Reordering needs at least two phases.
  final bool canReorder;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: AuroraPressable(
            onTap: onBack,
            semanticLabel: backLabel,
            enforceTouchTarget: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chevron_left_rounded, size: a.of(AuroraIconSizes.xl)),
                Flexible(
                  child: Text(
                    backLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraType.button.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (canReorder) ...[
          SizedBox(width: a.of(AuroraSpacing.space3)),
          Flexible(
            child: AuroraPressable(
              onTap: onToggleReorder,
              selected: reordering,
              enforceTouchTarget: true,
              child: Container(
                constraints: BoxConstraints(
                  minHeight: a.of(AuroraSizes.buttonHeightSm),
                ),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space6)),
                decoration: BoxDecoration(
                  color: reordering ? AuroraColors.cobalt : null,
                  borderRadius: AuroraRadius.full,
                  border: reordering
                      ? null
                      : Border.all(
                          color: AuroraColors.inkBorderStrong,
                          width: AuroraBorders.emphasis,
                        ),
                ),
                child: Text(
                  reordering ? PhasesCopy.reorderDone : PhasesCopy.reorder,
                  style: AuroraType.buttonSm.copyWith(
                    color: reordering ? AuroraColors.paper : AuroraColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
