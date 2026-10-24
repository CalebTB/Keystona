import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// A short note on the contractor's page: `OCT 1 · FOLLOW UP`, the title and
/// the first line. Decided and follow-up notes carry a colored left rule.
class ContractorNoteTile extends StatelessWidget {
  const ContractorNoteTile({
    super.key,
    required this.label,
    required this.title,
    this.body,
    this.accent,
  });

  final String label;
  final String title;
  final String? body;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: ClipRRect(
        borderRadius: AuroraRadius.xl,
        child: Container(
          decoration: BoxDecoration(
            border: accent == null
                ? null
                : Border(
                    left: BorderSide(
                      color: accent!,
                      width: AuroraPeopleSizes.noteAccent,
                    ),
                  ),
          ),
          padding: a.all(AuroraSpacing.space6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: AuroraType.meta),
              SizedBox(height: a.of(AuroraSpacing.space2)),
              Text(title, style: AuroraPeopleType.cardTitle),
              if (body != null) ...[
                SizedBox(height: a.of(AuroraSpacing.space1)),
                Text(
                  body!,
                  maxLines: AuroraPeopleSizes.noteBodyLines,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraPeopleType.noteBody,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
