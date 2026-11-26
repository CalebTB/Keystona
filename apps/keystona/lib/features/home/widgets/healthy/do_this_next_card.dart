import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a2.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_tasks_a.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../documents/widgets/docs_tab/pulse_dot.dart';
import '../../home_copy.dart';
import '../offline/queued_done_button.dart';
import 'home_healthy_copy.dart';

/// "Do this next": the one overdue task, large, with Mark done on the left
/// and Not now on the right (kit 2.2 and 2.29). Mark done becomes the lime
/// "Done · will sync" pill once the check-off is saved on the phone.
class DoThisNextCard extends StatelessWidget {
  const DoThisNextCard({
    super.key,
    required this.title,
    required this.overdueLabel,
    required this.meta,
    required this.onMarkDone,
    required this.onNotNow,
    this.description,
    this.moreLabel,
    this.onMore,
    this.note,
    this.queued = false,
    this.onLongPress,
    this.markDoneKey,
  });

  final String title;

  /// "6 DAYS OVERDUE".
  final String overdueLabel;

  /// "45 MIN · DIY · LADDER + GLOVES"; empty hides it.
  final String meta;
  final String? description;

  /// "Insurance renews in 9 days"; null hides the "1 more" row.
  final String? moreLabel;
  final VoidCallback? onMore;

  /// Mono line under the buttons (offline copy); null hides it.
  final String? note;

  /// Mark done was saved on the phone and waits to sync.
  final bool queued;
  final VoidCallback onMarkDone;
  final VoidCallback onNotNow;
  final VoidCallback? onLongPress;

  /// Keys the Mark done button so the C1 pip can leave from it.
  final GlobalKey? markDoneKey;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final stacked = a.textScale >= AuroraTasksA.stackTextScale;
    final gap = SizedBox(height: a.of(AuroraSpacing.space5));
    final markDone = KeyedSubtree(
      key: markDoneKey,
      child: queued
          ? QueuedDoneButton(onTap: onMarkDone)
          : PrimaryButton(
              label: HomeCopy.markDone,
              onPressed: onMarkDone,
              expand: true,
            ),
    );
    final notNow = SecondaryButton(
      label: HomeCopy.notNow,
      onPressed: queued ? null : onNotNow,
      expand: stacked,
    );
    final desc = description;
    final note = this.note;
    final more = moreLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const PulseDot(),
            SizedBox(width: a.of(AuroraSpacing.space2)),
            Flexible(
              child: Text(
                HomeCopy.doThisNext,
                style: AuroraType.sectionTitle.copyWith(
                  color: AuroraColors.coralDeep,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: a.of(AuroraHomeTabA2Sizes.eyebrowGap)),
        GestureDetector(
          onLongPress: onLongPress,
          child: Container(
            padding: a.all(AuroraSpacing.space7),
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.banner,
              border: Border.all(
                color: AuroraColors.coral,
                width: AuroraBorders.emphasis,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _IconTile(),
                    Flexible(child: _OverduePill(label: overdueLabel)),
                  ],
                ),
                gap,
                Text(title, style: AuroraTasksAType.heroTitle),
                if (desc != null && desc.isNotEmpty) ...[
                  SizedBox(height: a.of(AuroraSpacing.space2)),
                  Text(desc, style: AuroraTasksAType.heroBody),
                ],
                if (meta.isNotEmpty) ...[
                  gap,
                  Text(meta, style: AuroraType.meta),
                ],
                gap,
                if (stacked) ...[
                  markDone,
                  SizedBox(height: a.of(AuroraSpacing.space3)),
                  notNow,
                ] else
                  Row(
                    children: [
                      Expanded(child: markDone),
                      SizedBox(width: a.of(AuroraSpacing.space3)),
                      notNow,
                    ],
                  ),
                if (note != null) ...[
                  gap,
                  Text(note, style: AuroraHomeTabA2Type.cardNote),
                ],
                if (more != null) ...[
                  gap,
                  const Divider(
                    height: AuroraBorders.hairline,
                    thickness: AuroraBorders.hairline,
                    color: AuroraColors.inkBorder,
                  ),
                  _MoreRow(label: HomeHealthyCopy.more(more), onTap: onMore),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Container(
        width: a.of(AuroraSharedSizes.iconTile),
        height: a.of(AuroraSharedSizes.iconTile),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.md,
          border: Border.all(
            color: AuroraColors.inkTileBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Icon(
          Icons.home_outlined,
          size: a.of(AuroraIconSizes.md),
          color: AuroraColors.ink,
        ),
      ),
    );
  }
}

class _OverduePill extends StatelessWidget {
  const _OverduePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space4),
        vertical: a.of(AuroraSpacing.space1),
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.coral,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AuroraHomeTabA2Type.overduePill,
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      enforceTouchTarget: false,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraHomeTabA2Sizes.moreRowMin),
        ),
        alignment: Alignment.centerLeft,
        child: ExcludeSemantics(
          child: Row(
            children: [
              Expanded(child: Text(label, style: AuroraHomeTabA2Type.moreRow)),
              Icon(
                Icons.chevron_right_rounded,
                size: a.of(AuroraIconSizes.sm),
                color: AuroraColors.inkCheckBorder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
