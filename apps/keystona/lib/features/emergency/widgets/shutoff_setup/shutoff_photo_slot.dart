import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../home_profile/widgets/shared/dashed_border.dart';
import '../../presenters/shutoff_photo_draft.dart';
import '../emergency_icons.dart';
import '../shutoff/shutoff_photo_image.dart';

/// One 4:3 photo tile in a sheet: a dashed camera tile while empty, the photo
/// once there is one. Tapping asks the owner to pick, replace or remove.
class ShutoffPhotoSlot extends StatelessWidget {
  const ShutoffPhotoSlot({
    super.key,
    required this.draft,
    required this.label,
    required this.onTap,
  });

  final ShutoffPhotoDraft draft;

  /// Caption inside the empty tile; may hold a line break.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label.replaceAll('\n', ' '),
      child: draft.hasImage
          ? AspectRatio(
              aspectRatio: AuroraEmergencySizes.slotAspect,
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: AuroraRadius.lg,
                  border: Border.all(
                    color: AuroraColors.cobaltBorder,
                    width: AuroraBorders.regular,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: AuroraRadius.lg,
                  child: SizedBox.expand(
                    child: ShutoffPhotoImage(
                      picked: draft.picked,
                      url: draft.existingUrl,
                      cacheKey: draft.existing?.filePath,
                    ),
                  ),
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, box) => ConstrainedBox(
                // 4:3 at least; taller when a large text scale needs the room.
                constraints: BoxConstraints(
                  minHeight: box.maxWidth / AuroraEmergencySizes.slotAspect,
                ),
                child: DashedBorder(
                  borderRadius: AuroraRadius.lg,
                  child: Center(
                    child: Padding(
                      padding: a.symmetric(
                        horizontal: AuroraSpacing.space2,
                        vertical: AuroraSpacing.space3,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            EmergencyIcons.camera,
                            size: a.of(AuroraIconSizes.xl),
                            color: AuroraColors.inkSecondary,
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space3)),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            style: AuroraEmergencyType.slotLabel,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
