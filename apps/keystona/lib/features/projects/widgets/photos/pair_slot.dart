import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import '../../services/photo_format.dart';
import 'photo_dashed_box.dart';
import 'photo_date_pill.dart';
import 'photo_image.dart';
import 'photo_tag_pill.dart';

/// The BEFORE or AFTER slot of the pair maker: the picked photo with its pill
/// and date, or a dashed "pick below" box. [active] is the step being edited.
class PairSlot extends StatelessWidget {
  const PairSlot({
    super.key,
    required this.tag,
    required this.photo,
    required this.dayNumber,
    required this.active,
    required this.emptyText,
    required this.onTap,
  });

  final PhotoTag tag;
  final ProjectPhoto? photo;
  final int? dayNumber;
  final bool active;
  final String emptyText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final p = photo;
    final before = tag == PhotoTag.before;
    final name = before ? PhotosCopy.before : PhotosCopy.after;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: p == null ? '$name, $emptyText' : name,
      child: AspectRatio(
        aspectRatio: AuroraPhotosSizes.slotAspect,
        child: p == null
            ? PhotoDashedBox(
                radius: AuroraRadius.lg,
                color: active ? AuroraColors.cobalt : AuroraPhotosColors.dashed,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        style: AuroraPhotosType.step.copyWith(
                          color: active ? AuroraColors.cobalt : AuroraColors.inkSecondary,
                        ),
                      ),
                      SizedBox(height: a.of(AuroraSpacing.space1)),
                      Text(
                        emptyText,
                        style: AuroraType.buttonSm.copyWith(
                          color: active ? AuroraColors.cobalt : AuroraPhotosColors.stepIdleText,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: AuroraRadius.lg,
                  border: Border.all(
                    color: active ? AuroraColors.cobalt : AuroraColors.cobaltBorder,
                    width: active ? AuroraPhotosSizes.ringWidth : AuroraBorders.regular,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: AuroraRadius.lg,
                  child: Stack(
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
                            tag: tag,
                            label: before
                                ? PhotosCopy.beforeDay(dayNumber ?? 1)
                                : PhotosCopy.afterDay(dayNumber ?? 1),
                            size: PhotoPillSize.card,
                          ),
                        ),
                      ),
                      Positioned(
                        left: a.of(AuroraPhotosSizes.tagInsetLarge),
                        bottom: a.of(AuroraPhotosSizes.tagInsetLarge),
                        child: PhotoDatePill(label: PhotoFormat.date(p.date)),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
