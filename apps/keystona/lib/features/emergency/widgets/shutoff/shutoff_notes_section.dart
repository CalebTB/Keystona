import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../shutoff_copy.dart';

/// ANYTHING ELSE: what the owner wrote in the form's last field, in an
/// outlined card (warnings, turning it back on, who to call).
class ShutoffNotesSection extends StatelessWidget {
  const ShutoffNotesSection({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MonoSectionLabel(ShutoffCopy.anythingElse),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: Padding(
            padding: a.all(AuroraSpacing.space6),
            child: Text(text, style: AuroraEmergencyType.noticeBody),
          ),
        ),
      ],
    );
  }
}
