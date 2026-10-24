import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';

/// Close button on the left and "2 OF 4" in the middle, over a dark fade.
class PhotoViewerTopBar extends StatelessWidget {
  const PhotoViewerTopBar({
    super.key,
    required this.position,
    required this.onClose,
  });

  final String position;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final button = a.minControl(AuroraPhotosSizes.viewerButton);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AuroraPhotosColors.viewerGradientTop, AuroraPhotosColors.viewerClear],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space5,
            vertical: AuroraSpacing.space5,
          ),
          child: Row(
            children: [
              AuroraPressable(
                onTap: onClose,
                semanticLabel: PhotosCopy.compareBack,
                child: Container(
                  width: button,
                  height: button,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AuroraPhotosColors.viewerChrome,
                  ),
                  child: Icon(
                    Icons.close,
                    size: a.of(AuroraIconSizes.xl),
                    color: AuroraPhotosColors.onViewer,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  position,
                  textAlign: TextAlign.center,
                  style: AuroraPhotosType.viewerCount
                      .copyWith(color: AuroraPhotosColors.onViewer),
                ),
              ),
              SizedBox(width: button),
            ],
          ),
        ),
      ),
    );
  }
}
