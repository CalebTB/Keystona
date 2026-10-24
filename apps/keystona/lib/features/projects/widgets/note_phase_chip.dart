import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// The phase a note belongs to: a status dot (olive done, cobalt under way,
/// grey planned) and the phase name in tracked capitals.
class NotePhaseChip extends StatelessWidget {
  const NotePhaseChip({super.key, required this.name, required this.status});

  final String name;

  /// A phase status value (planning, in_progress, completed, ...).
  final String status;

  Color get _dot => switch (status) {
        'completed' => AuroraColors.limeDeep,
        'in_progress' || 'on_hold' => AuroraColors.cobalt,
        _ => AuroraColors.inkCheckBorder,
      };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space3,
        vertical: AuroraSpacing.space1,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: a.of(AuroraSizes.sectionDot),
            height: a.of(AuroraSizes.sectionDot),
            decoration: BoxDecoration(color: _dot, shape: BoxShape.circle),
          ),
          SizedBox(width: a.of(AuroraSpacing.space2)),
          Flexible(
            child: Text(
              name.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuroraType.labelSm.copyWith(color: AuroraColors.inkSubtle),
            ),
          ),
        ],
      ),
    );
  }
}
