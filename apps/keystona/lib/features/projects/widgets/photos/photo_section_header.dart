import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../services/photo_grouping_service.dart';

/// Phase title with its dot (cobalt now, olive done, hollow upcoming) and a
/// right-hand note (`SEP 28 – NOW · 10`).
class PhotoSectionHeader extends StatelessWidget {
  const PhotoSectionHeader({
    super.key,
    required this.title,
    required this.tone,
    required this.note,
    this.noteMuted = false,
  });

  final String title;
  final PhotoPhaseTone tone;
  final String note;

  /// Greyer note (the picker's "N TOO EARLY").
  final bool noteMuted;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final dot = a.of(AuroraPhotosSizes.sectionDot);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            children: [
              Container(
                width: dot,
                height: dot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: switch (tone) {
                    PhotoPhaseTone.now => AuroraColors.cobalt,
                    PhotoPhaseTone.done => AuroraColors.olive,
                    PhotoPhaseTone.next => null,
                  },
                  border: tone == PhotoPhaseTone.next
                      ? Border.all(
                          color: AuroraPhotosColors.hollowDot,
                          width: AuroraBorders.emphasis,
                        )
                      : null,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space2)),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraType.sectionTitle,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Flexible(
          child: Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: AuroraType.meta.copyWith(
              color: noteMuted
                  ? AuroraPhotosColors.stepIdleText
                  : AuroraColors.inkSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
