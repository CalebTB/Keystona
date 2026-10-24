import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';

/// "Share" (outline) and "Set as cover" (white, lime once it is the cover).
class PairCompareActions extends StatelessWidget {
  const PairCompareActions({
    super.key,
    required this.isCover,
    required this.onShare,
    required this.onCover,
  });

  final bool isCover;
  final VoidCallback onShare;
  final VoidCallback onCover;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      children: [
        Expanded(
          child: _Pill(
            label: PhotosCopy.share,
            onTap: onShare,
            fill: null,
            foreground: AuroraPhotosColors.onViewer,
            border: AuroraPhotosColors.viewerOutline,
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Expanded(
          child: _Pill(
            label: isCover ? PhotosCopy.projectCover : PhotosCopy.setCover,
            onTap: onCover,
            fill: isCover ? AuroraColors.lime : AuroraPhotosColors.onViewer,
            foreground: AuroraColors.ink,
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.onTap,
    required this.fill,
    required this.foreground,
    this.border,
  });

  final String label;
  final VoidCallback onTap;
  final Color? fill;
  final Color foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.buttonHeight)),
        alignment: Alignment.center,
        padding: a.symmetric(horizontal: AuroraSpacing.space5),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: AuroraRadius.full,
          border: border == null
              ? null
              : Border.all(color: border!, width: AuroraBorders.emphasis),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AuroraType.button.copyWith(color: foreground),
        ),
      ),
    );
  }
}
