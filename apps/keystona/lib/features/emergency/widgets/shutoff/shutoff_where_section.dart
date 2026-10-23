import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../presenters/shutoff_photo_draft.dart';
import '../../shutoff_copy.dart';
import 'shutoff_photo_tile.dart';

/// WHERE: the location in big type, the biggest thing on the page, over the
/// wide photo.
class ShutoffWhereSection extends StatelessWidget {
  const ShutoffWhereSection({
    super.key,
    required this.location,
    required this.photo,
  });

  final String location;
  final ShutoffPhotoDraft photo;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MonoSectionLabel(ShutoffCopy.where),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        Text(location, style: AuroraEmergencyType.where),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        ShutoffPhotoTile(
          photo: photo,
          tag: ShutoffCopy.wideShot,
          aspectRatio: AuroraEmergencySizes.wideAspect,
        ),
      ],
    );
  }
}
