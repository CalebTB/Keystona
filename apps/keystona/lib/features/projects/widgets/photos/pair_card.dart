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
import '../../services/photo_grouping_service.dart';
import 'pair_knob.dart';
import 'photo_dashed_box.dart';
import 'photo_image.dart';
import 'photo_tag_pill.dart';

/// One pair in the pairs view: before and after side by side with a lime
/// divider, the name and the gap, and the phases. A pair with no after shows
/// a dashed half asking for it.
class PairCard extends StatelessWidget {
  const PairCard({super.key, required this.row, required this.onTap});

  final PairRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final pending = row.isPending;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: pending
          ? '${row.name}, ${PhotosCopy.afterNeeded}'
          : '${row.name}, ${PhotosCopy.gapDays(row.gapDays ?? 0)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: AuroraPhotosSizes.pairAspect,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: AuroraRadius.xl,
                border: Border.all(
                  color: AuroraColors.cobaltBorder,
                  width: AuroraBorders.regular,
                ),
              ),
              child: ClipRRect(
                borderRadius: AuroraRadius.xl,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _BeforeHalf(row: row)),
                        Expanded(child: _AfterHalf(row: row)),
                      ],
                    ),
                    if (!pending) ...[
                      Center(
                        child: Container(
                          width: a.of(AuroraPhotosSizes.lineWidth),
                          decoration: const BoxDecoration(
                            color: AuroraColors.lime,
                            border: Border.symmetric(
                              vertical: BorderSide(
                                color: AuroraPhotosColors.handleRing,
                                width: AuroraBorders.hairline,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Center(
                        child: PairKnob(
                          size: AuroraPhotosSizes.handleKnob,
                          iconSize: AuroraPhotosSizes.handleIcon,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraType.h3.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space4)),
              Flexible(
                child: Text(
                  pending
                      ? PhotosCopy.afterNeeded
                      : PhotosCopy.gapDays(row.gapDays ?? 0),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraType.labelSm.copyWith(
                    color: pending ? AuroraColors.amberDeep : AuroraColors.olive,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: a.of(AuroraSpacing.space1)),
          Text(row.meta, style: AuroraType.meta),
        ],
      ),
    );
  }
}

class _BeforeHalf extends StatelessWidget {
  const _BeforeHalf({required this.row});

  final PairRow row;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final p = row.before;
    return Stack(
      fit: StackFit.expand,
      children: [
        PhotoImage(
          url: p.signedThumbUrl ?? p.signedUrl,
          cacheKey: p.thumbnailPath ?? p.storagePath,
        ),
        Positioned(
          left: a.of(AuroraPhotosSizes.tagInsetLarge),
          top: a.of(AuroraPhotosSizes.tagInsetLarge),
          right: a.of(AuroraPhotosSizes.tagInsetLarge),
          child: Align(
            alignment: Alignment.centerLeft,
            child: PhotoTagPill(
              tag: PhotoTag.before,
              label: PhotosCopy.beforeDay(row.beforeDay),
              size: PhotoPillSize.card,
            ),
          ),
        ),
      ],
    );
  }
}

class _AfterHalf extends StatelessWidget {
  const _AfterHalf({required this.row});

  final PairRow row;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final p = row.after;
    if (p == null) {
      return PhotoDashedBox(
        radius: BorderRadius.zero,
        child: Center(
          child: Padding(
            padding: a.symmetric(horizontal: AuroraSpacing.space4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.photo_camera_outlined,
                  size: a.of(AuroraPhotosSizes.cameraGlyph),
                  color: AuroraPhotosColors.dashedText,
                ),
                SizedBox(height: a.of(AuroraSpacing.space2)),
                Text(
                  PhotosCopy.takeTheAfter,
                  textAlign: TextAlign.center,
                  style: AuroraType.buttonSm.copyWith(
                    color: AuroraPhotosColors.dashedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PhotoImage(
          url: p.signedThumbUrl ?? p.signedUrl,
          cacheKey: p.thumbnailPath ?? p.storagePath,
        ),
        Positioned(
          right: a.of(AuroraPhotosSizes.tagInsetLarge),
          top: a.of(AuroraPhotosSizes.tagInsetLarge),
          left: a.of(AuroraPhotosSizes.tagInsetLarge),
          child: Align(
            alignment: Alignment.centerRight,
            child: PhotoTagPill(
              tag: PhotoTag.after,
              label: PhotosCopy.afterDay(row.afterDay ?? 0),
              size: PhotoPillSize.card,
            ),
          ),
        ),
      ],
    );
  }
}
