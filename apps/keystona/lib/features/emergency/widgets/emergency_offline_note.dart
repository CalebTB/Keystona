import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../shutoff_copy.dart';
import 'emergency_icons.dart';

/// "SAVED ON THIS PHONE · WORKS WITHOUT INTERNET" with the wifi-off glyph:
/// the footer of every shutoff screen and sheet.
class EmergencyOfflineNote extends StatelessWidget {
  const EmergencyOfflineNote({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ExcludeSemantics(
          child: Icon(
            EmergencyIcons.offline,
            size: a.of(AuroraIconSizes.xs),
            color: AuroraColors.inkHelper,
          ),
        ),
        SizedBox(width: a.of(AuroraSpacing.space2)),
        Flexible(
          child: Text(
            ShutoffCopy.offlineNote,
            textAlign: TextAlign.center,
            style: AuroraType.helper,
          ),
        ),
      ],
    );
  }
}
