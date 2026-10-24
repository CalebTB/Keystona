import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// The small word under a document's amount.
enum ProjdocTag { none, paid, notPaid, isNew }

/// One linked document: an icon block, its name and a tracked meta line, and
/// at the right the amount with a status word under it.
class ProjdocDocRow extends StatelessWidget {
  const ProjdocDocRow({
    super.key,
    required this.icon,
    required this.name,
    required this.meta,
    required this.onTap,
    this.amount,
    this.tag = ProjdocTag.none,
    this.tagLabel,
  });

  final IconData icon;
  final String name;
  final String meta;
  final String? amount;
  final ProjdocTag tag;

  /// The word for [tag].
  final String? tagLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: [name, ?amount, ?tagLabel].join(', '),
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
                  color: AuroraColors.ink,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraPeopleType.cardTitle,
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.meta,
                    ),
                  ],
                ),
              ),
              if (amount != null || tag != ProjdocTag.none) ...[
                SizedBox(width: a.of(AuroraSpacing.space4)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (amount != null)
                      Text(amount!, style: AuroraPeopleType.moneyLine),
                    if (tag != ProjdocTag.none) ...[
                      SizedBox(height: a.of(AuroraSpacing.space2)),
                      _TagChip(tag: tag, label: tagLabel ?? ''),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.tag, required this.label});

  final ProjdocTag tag;
  final String label;

  @override
  Widget build(BuildContext context) {
    return switch (tag) {
      ProjdocTag.isNew => StatusChip.done(label: label),
      ProjdocTag.notPaid => StatusChip.dueSoon(label: label),
      _ => StatusChip(
          label: label,
          background: AuroraColors.paper,
          foreground: AuroraColors.limeDeep,
          borderColor: AuroraColors.limeDeep,
        ),
    };
  }
}
