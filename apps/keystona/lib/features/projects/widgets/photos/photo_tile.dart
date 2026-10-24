import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../photos_copy.dart';
import 'photo_date_pill.dart';
import 'photo_image.dart';
import 'photo_tag_pill.dart';

/// A square photo tile: the thumbnail, an optional BEFORE / AFTER pill at the
/// top left and the date at the bottom left. Grid, picker and panel use it.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.url,
    required this.cacheKey,
    required this.semanticLabel,
    this.dateLabel,
    this.caption,
    this.tag,
    this.onTap,
    this.selected = false,
    this.dimmed = false,
    this.markedBefore = false,
    this.sameSpot = false,
    this.picker = false,
    this.radius = AuroraRadius.sm,
  });

  final String? url;
  final String cacheKey;
  final String semanticLabel;
  final String? dateLabel;

  /// Text pill at the bottom left instead of the date (detail panel).
  final String? caption;
  final PhotoTag? tag;
  final VoidCallback? onTap;

  /// Cobalt ring (the photo picked in this step).
  final bool selected;

  /// A photo that cannot be picked (taken too early).
  final bool dimmed;

  /// Ink ring around the photo already chosen as the before.
  final bool markedBefore;
  final bool sameSpot;

  /// Picker tiles use the smaller pills and insets.
  final bool picker;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final inset = a.of(picker ? AuroraSpacing.space1 : AuroraPhotosSizes.tagInset);
    final ring = selected
        ? Border.all(color: AuroraColors.cobalt, width: AuroraPhotosSizes.ringWidth)
        : markedBefore
            ? Border.all(color: AuroraPhotosColors.hollowDot, width: AuroraBorders.emphasis)
            : Border.all(color: AuroraColors.inkBorder, width: AuroraBorders.regular);
    Widget tile = AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(borderRadius: radius, border: ring),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PhotoImage(url: url, cacheKey: cacheKey),
              if (tag != null)
                Positioned(
                  left: inset,
                  top: inset,
                  right: inset,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: PhotoTagPill(
                      tag: tag!,
                      label: tag == PhotoTag.before
                          ? PhotosCopy.before
                          : PhotosCopy.after,
                    ),
                  ),
                ),
              if (sameSpot)
                Positioned(
                  right: inset,
                  top: inset,
                  child: _SameSpotPill(),
                ),
              if (dateLabel != null || caption != null)
                Positioned(
                  left: inset,
                  bottom: inset,
                  right: inset,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: PhotoDatePill(
                      label: caption ?? dateLabel!,
                      small: picker,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (dimmed) {
      tile = Opacity(opacity: AuroraPhotosOpacity.tooEarly, child: tile);
    }
    return Semantics(
      label: semanticLabel,
      image: true,
      child: onTap == null
          ? tile
          : AuroraPressable(onTap: onTap, semanticLabel: semanticLabel, child: tile),
    );
  }
}

class _SameSpotPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space1),
        vertical: a.of(AuroraPhotosSizes.pillPadV),
      ),
      decoration: const BoxDecoration(
        color: AuroraColors.cobalt,
        borderRadius: AuroraRadius.full,
      ),
      child: Text(
        PhotosCopy.sameSpot,
        maxLines: 1,
        style: AuroraPhotosType.sameSpot.copyWith(color: AuroraColors.paper),
      ),
    );
  }
}
