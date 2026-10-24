import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../services/project_status_service.dart';
import 'project_pill.dart';

/// A row of a list of projects or steps: title, mono line, an optional pill
/// and a chevron. Tapping opens it.
class ProjectStepListRow extends StatelessWidget {
  const ProjectStepListRow({
    super.key,
    required this.title,
    required this.meta,
    required this.onTap,
    this.pill,
    this.pillTone = StatusTone.neutral,
    this.callLabel,
    this.onCall,
  });

  final String title;
  final String meta;
  final VoidCallback onTap;
  final String? pill;
  final StatusTone pillTone;

  /// Accessibility label of the phone button; null hides it.
  final String? callLabel;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraProjectSizes.moreRowMin),
      ),
      child: Row(
        children: [
          Expanded(
            child: AuroraPressable(
              onTap: onTap,
              semanticLabel: title,
              child: Padding(
                padding: a.symmetric(
                  horizontal: AuroraSpacing.space6,
                  vertical: AuroraSpacing.space4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AuroraProjectType.cardTitle,
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space1)),
                          Text(meta, style: AuroraType.meta),
                        ],
                      ),
                    ),
                    if (pill != null) ...[
                      SizedBox(width: a.of(AuroraSpacing.space4)),
                      ProjectPill(pill!, tone: pillTone),
                    ],
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    Icon(
                      CupertinoIcons.chevron_right,
                      size: a.of(AuroraProjectSizes.chevron),
                      color: AuroraColors.inkPlaceholder,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (onCall != null)
            AuroraPressable(
              onTap: onCall,
              semanticLabel: callLabel,
              enforceTouchTarget: true,
              child: Padding(
                padding: EdgeInsets.only(right: a.of(AuroraSpacing.space5)),
                child: Icon(
                  CupertinoIcons.phone,
                  size: a.of(AuroraIconSizes.md),
                  color: AuroraColors.cobalt,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
