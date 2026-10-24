import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// BEFORE is a quiet outline pill with a hollow dot; AFTER is a lime pill
/// with a check (kit PairBadges, option B).
enum PhotoTag {
  before,
  after;

  /// The tag of a `photo_type` value; null for progress, issue, ...
  static PhotoTag? ofType(String photoType) => switch (photoType) {
        'before' => PhotoTag.before,
        'after' => PhotoTag.after,
        _ => null,
      };
}

/// Where the pill sits, which sets its type and padding.
enum PhotoPillSize { tile, card, large }

/// The BEFORE / AFTER pill. [label] is the whole text, e.g. `AFTER · DAY 34`.
class PhotoTagPill extends StatelessWidget {
  const PhotoTagPill({
    super.key,
    required this.tag,
    required this.label,
    this.size = PhotoPillSize.tile,
  });

  final PhotoTag tag;
  final String label;
  final PhotoPillSize size;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final after = tag == PhotoTag.after;
    final fg = after ? AuroraColors.olive : AuroraPhotosColors.tagText;
    final style = switch (size) {
      PhotoPillSize.tile => AuroraPhotosType.tagTile,
      PhotoPillSize.card => AuroraPhotosType.tagCard,
      PhotoPillSize.large => AuroraPhotosType.tagLarge,
    }
        .copyWith(color: fg);
    final large = size == PhotoPillSize.large;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(large ? AuroraPhotosSizes.pillPadHLarge : AuroraSpacing.space2),
        vertical: a.of(large ? AuroraPhotosSizes.pillPadVLarge : AuroraPhotosSizes.pillPadV),
      ),
      decoration: BoxDecoration(
        color: after ? AuroraColors.lime : AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: after ? AuroraColors.lime : AuroraPhotosColors.tagBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (after)
            Icon(Icons.check, size: a.of(AuroraPhotosSizes.tagCheck), color: fg)
          else
            Container(
              width: a.of(AuroraPhotosSizes.tagDot),
              height: a.of(AuroraPhotosSizes.tagDot),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: fg, width: AuroraBorders.emphasis),
              ),
            ),
          SizedBox(width: a.of(AuroraSpacing.space1)),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
