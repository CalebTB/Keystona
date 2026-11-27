import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_audit_docs.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_docs_a.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';

/// First-frame placeholder that mirrors the default loaded Docs tab: header,
/// search field, the thin "All expiring dates" line, the "RECENTLY ADDED"
/// label row, then the recent card.
///
/// The loaded page shows a larger expiring card (and a header subtitle) only
/// when a document expires within 30 days (`data.urgent()`); the skeleton
/// draws the default layout without it so no block appears that then vanishes.
class DocsTabSkeleton extends StatelessWidget {
  const DocsTabSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bar(
                    height: AuroraDocsA.skelEyebrow,
                    widthFactor: AuroraDocsA.skelEyebrowWidthFactor,
                  ),
                  SizedBox(height: a.of(AuroraSpacing.space2)),
                  _Bar(
                    height: AuroraDocsA.skelTitle,
                    widthFactor: AuroraDocsA.skelTitleWidthFactor,
                  ),
                ],
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            LoadingSkeletonCard(
              height: AuroraSizes.minTouch,
              width: AuroraSizes.minTouch,
              borderRadius: AuroraRadius.full,
            ),
          ],
        ),
        gap,
        LoadingSkeletonCard(
          height: a.of(AuroraSizes.minTouch),
          borderRadius: AuroraRadius.md,
        ),
        gap,
        SizedBox(
          height: a.minControl(AuroraSizes.minTouch),
          child: Center(
            child: _Bar(
              height: AuroraAuditDocs.skelLinkBarHeight,
              widthFactor: AuroraAuditDocs.skelLinkBarWidthFactor,
              alignment: Alignment.center,
            ),
          ),
        ),
        gap,
        SizedBox(
          height: a.minControl(AuroraSizes.minTouch),
          child: Row(
            children: [
              LoadingSkeletonCard(
                height: a.of(AuroraAuditDocs.skelLabelBarHeight),
                width: a.of(AuroraAuditDocs.skelLabelBarWidth),
                borderRadius: AuroraRadius.sm,
              ),
              const Spacer(),
              LoadingSkeletonCard(
                height: a.of(AuroraAuditDocs.skelLabelBarHeight),
                width: a.of(AuroraAuditDocs.skelSeeAllWidth),
                borderRadius: AuroraRadius.sm,
              ),
            ],
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space1)),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: Column(
            children: [
              for (var i = 0; i < AuroraDocsA.skelRowCount; i++)
                Padding(
                  padding: a.all(AuroraSpacing.space3),
                  child: LoadingSkeletonCard(
                    height:
                        a.of(AuroraDocsA.skelRow) - a.of(AuroraSpacing.space7),
                    borderRadius: AuroraRadius.md,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.height,
    required this.widthFactor,
    this.alignment = Alignment.centerLeft,
  });

  final double height;
  final double widthFactor;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: alignment,
      child: LoadingSkeletonCard(
        height: a.of(height),
        borderRadius: AuroraRadius.sm,
      ),
    );
  }
}
