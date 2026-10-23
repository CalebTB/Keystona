import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../presenters/shutoff_photo_draft.dart';
import '../../shutoff_copy.dart';
import 'shutoff_photo_tile.dart';
import 'shutoff_step_list.dart';

/// HOW (or TURN OFF EVERYTHING): the numbered steps, the close-up photo when
/// the page has one, and any warning that belongs under the steps.
class ShutoffHowSection extends StatelessWidget {
  const ShutoffHowSection({
    super.key,
    required this.label,
    required this.steps,
    this.closeup,
    this.warning,
  });

  final String label;
  final List<String> steps;

  /// Shows the VALVE CLOSE-UP tile; null leaves it out (the panel has none).
  final ShutoffPhotoDraft? closeup;
  final Widget? warning;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonoSectionLabel(label),
        SizedBox(height: a.of(AuroraSpacing.space6)),
        ShutoffStepList(steps: steps),
        if (closeup != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space6)),
          ShutoffPhotoTile(
            photo: closeup!,
            tag: ShutoffCopy.closeUp,
            aspectRatio: AuroraEmergencySizes.closeupAspect,
          ),
        ],
        if (warning != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space6)),
          warning!,
        ],
      ],
    );
  }
}
