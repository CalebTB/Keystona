import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';

/// Amber-outlined note with a calendar icon: the dates and the order of the
/// phases no longer line up.
class PhasesClashNote extends StatelessWidget {
  const PhasesClashNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space6),
          vertical: a.of(AuroraSpacing.space5),
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(color: AuroraColors.amber, width: AuroraBorders.emphasis),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: a.of(AuroraPhaseSizes.noteIcon),
              color: AuroraColors.amberDeep,
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(child: Text(text, style: AuroraType.body)),
          ],
        ),
      ),
    );
  }
}
