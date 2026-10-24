import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// One of the three actions under the viewer (icon above its label).
class PhotoViewerAction extends StatelessWidget {
  const PhotoViewerAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AuroraPhotosColors.onViewer,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.actionRow)),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: a.of(AuroraIconSizes.xl), color: color),
            SizedBox(height: a.of(AuroraSpacing.space1)),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AuroraPhotosType.viewerAction.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
