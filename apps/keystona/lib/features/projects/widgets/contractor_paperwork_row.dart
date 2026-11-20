import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// A paperwork line: icon, title and a tracked note, a chevron. With
/// [attention] the note is amber and an amber rule marks the left edge (the
/// kit's "No written contract yet").
class ContractorPaperworkRow extends StatelessWidget {
  const ContractorPaperworkRow({
    super.key,
    required this.icon,
    required this.title,
    required this.meta,
    required this.onTap,
    this.attention = false,
  });

  final IconData icon;
  final String title;
  final String meta;
  final VoidCallback onTap;
  final bool attention;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tone = attention ? AuroraColors.amberDeep : AuroraColors.ink;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$title, $meta',
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPeopleSizes.paperworkRowMin),
        ),
        decoration: BoxDecoration(
          border: attention
              ? const Border(
                  left: BorderSide(
                    color: AuroraColors.amber,
                    width: AuroraBorders.accentRule,
                  ),
                )
              : null,
        ),
        padding: a.symmetric(
          horizontal: AuroraSpacing.space7,
          vertical: AuroraSpacing.space5,
        ),
        child: Row(
          children: [
            Icon(icon, size: a.of(AuroraIconSizes.xl), color: tone),
            SizedBox(width: a.of(AuroraSpacing.space6)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AuroraPeopleType.itemTitle),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(
                    meta,
                    style: AuroraType.meta.copyWith(
                      color: attention ? AuroraColors.amberDeep : null,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_forward,
              size: a.of(AuroraPeopleSizes.chevron),
              color: AuroraColors.inkPlaceholder,
            ),
          ],
        ),
      ),
    );
  }
}
