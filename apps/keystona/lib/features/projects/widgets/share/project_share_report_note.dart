import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_d.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../project_share_copy.dart';

/// Olive-ringed note under the "In my Home History Report" option.
class ProjectShareReportNote extends StatelessWidget {
  const ProjectShareReportNote({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.lg,
        border: Border.all(
          color: AuroraColors.olive,
          width: AuroraReportD.noteBorder,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space6),
          vertical: a.of(AuroraSpacing.space5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: a.of(AuroraReportD.noteDisc),
              height: a.of(AuroraReportD.noteDisc),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AuroraColors.olive,
              ),
              child: Icon(
                CupertinoIcons.checkmark_alt,
                size: a.of(AuroraReportD.noteIcon),
                color: AuroraColors.lime,
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            Expanded(
              child: Text(
                ProjectShareCopy.reportNote,
                style: AuroraType.body.copyWith(color: AuroraColors.inkBody),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
