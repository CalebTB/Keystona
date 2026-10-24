import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';

/// Previous / next chevrons with a dot per pair between them.
class PairCompareNav extends StatelessWidget {
  const PairCompareNav({
    super.key,
    required this.count,
    required this.index,
    required this.onStep,
  });

  final int count;
  final int index;

  /// Called with -1 (previous) or 1 (next).
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Chevron(
          icon: Icons.chevron_left,
          label: PhotosCopy.prevPair,
          enabled: index > 0,
          onTap: () => onStep(-1),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space1)),
                child: Container(
                  width: a.of(AuroraPhotosSizes.pagerDot),
                  height: a.of(AuroraPhotosSizes.pagerDot),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == index ? AuroraColors.lime : AuroraPhotosColors.viewerOutline,
                  ),
                ),
              ),
          ],
        ),
        _Chevron(
          icon: Icons.chevron_right,
          label: PhotosCopy.nextPair,
          enabled: index < count - 1,
          onTap: () => onStep(1),
        ),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: enabled ? onTap : null,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: Icon(
        icon,
        size: a.of(AuroraIconSizes.xl),
        color: enabled
            ? AuroraPhotosColors.onViewer
            : AuroraPhotosColors.onViewer.withValues(alpha: AuroraPhotosOpacity.chevronOff),
      ),
    );
  }
}
