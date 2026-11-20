import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';
import 'project_blueprint_tile.dart';

/// The before / after pair: two tiles side by side with day pills and a
/// "DRAG TO COMPARE" hint. Tapping opens the compare screen.
class ProjectDonePair extends StatelessWidget {
  const ProjectDonePair({
    super.key,
    required this.beforeUrl,
    required this.afterUrl,
    this.beforeKey,
    this.afterKey,
    required this.beforeLabel,
    required this.afterLabel,
    required this.onTap,
  });

  final String? beforeUrl;
  final String? afterUrl;

  /// Storage paths: stable cache keys while the signed URLs change.
  final String? beforeKey;
  final String? afterKey;

  /// "BEFORE · DAY 1".
  final String beforeLabel;

  /// "AFTER · DAY 35".
  final String afterLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$beforeLabel, $afterLabel',
      child: ClipRRect(
        borderRadius: AuroraRadius.banner,
        child: Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: _Half(
                    url: beforeUrl,
                    cacheKey: beforeKey,
                    pill: _Pill(label: beforeLabel, after: false),
                  ),
                ),
                SizedBox(width: a.of(AuroraProjectSizes.pairGap)),
                Expanded(
                  child: _Half(
                    url: afterUrl,
                    cacheKey: afterKey,
                    pill: _Pill(label: afterLabel, after: true),
                  ),
                ),
              ],
            ),
            Positioned(
              right: a.of(AuroraSpacing.space4),
              bottom: a.of(AuroraSpacing.space4),
              child: Container(
                padding: a.symmetric(
                  horizontal: AuroraSpacing.space4,
                  vertical: AuroraSpacing.space1,
                ),
                decoration: const BoxDecoration(
                  color: AuroraColors.paper,
                  borderRadius: AuroraRadius.full,
                ),
                child: Text(
                  ProjectsCopy.dragToCompare,
                  style: AuroraProjectType.overlayPill,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Half extends StatelessWidget {
  const _Half({required this.url, required this.pill, this.cacheKey});

  final String? url;
  final String? cacheKey;
  final Widget pill;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AspectRatio(
      aspectRatio: AuroraProjectSizes.pairAspect,
      child: ProjectBlueprintTile(
        cell: a.of(AuroraProjectSizes.coverGridCell),
        radius: BorderRadius.zero,
        imageUrl: url,
        cacheKey: cacheKey,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(padding: a.all(AuroraSpacing.space3), child: pill),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.after});

  final String label;
  final bool after;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final fg = after ? AuroraColors.olive : AuroraColors.inkBody;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space2,
        vertical: AuroraSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: after ? AuroraColors.lime : AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: after ? AuroraColors.lime : AuroraColors.inkBorderStrong,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            after ? CupertinoIcons.checkmark_alt : CupertinoIcons.circle,
            size: a.of(AuroraIconSizes.xs),
            color: fg,
          ),
          SizedBox(width: a.of(AuroraSpacing.space1)),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuroraProjectType.pairPill.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
