import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// A row of ProjectDetail's "More" list: an icon tile, the title, a tracked
/// summary and a chevron. Drawn without its own border so the three rows can
/// share one card.
class ProjdocMoreRow extends StatelessWidget {
  const ProjdocMoreRow({
    super.key,
    required this.icon,
    required this.title,
    required this.summary,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$title, $summary',
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPeopleSizes.docRowMin),
        ),
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space5,
          ),
          child: Row(
            children: [
              Container(
                width: a.of(AuroraPeopleSizes.docIcon),
                height: a.of(AuroraPeopleSizes.docIcon),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: AuroraRadius.md,
                  border: Border.all(
                    color: AuroraColors.inkTileBorder,
                    width: AuroraBorders.regular,
                  ),
                ),
                child: Icon(
                  icon,
                  size: a.of(AuroraIconSizes.xl),
                  color: AuroraColors.cobalt,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AuroraPeopleType.rowName),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.meta,
                    ),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Icon(
                CupertinoIcons.chevron_forward,
                size: a.of(AuroraPeopleSizes.chevron),
                color: AuroraColors.inkPlaceholder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
