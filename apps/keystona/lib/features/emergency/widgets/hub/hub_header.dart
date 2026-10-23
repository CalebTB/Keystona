import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../hub_copy.dart';

/// Eyebrow, "Emergency" title and the address line of the Hub and Empty
/// screens.
class HubHeader extends StatelessWidget {
  const HubHeader({super.key, required this.eyebrow, this.subtitle});

  final String eyebrow;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(
          header: true,
          child: Text(HubCopy.title, style: AuroraType.h1),
        ),
        if (subtitle != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Text(subtitle!, style: AuroraEmergencyType.subtitle),
        ],
      ],
    );
  }
}
