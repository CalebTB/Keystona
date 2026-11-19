import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../settings_copy.dart';

/// Shown in the Premium card's slot when the usage numbers fail to load.
class HubLoadFailed extends StatelessWidget {
  const HubLoadFailed({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(SettingsHubCopy.loadFailed, style: AuroraType.body),
        ),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Flexible(
          child: GhostButton(
            label: SettingsHubCopy.retry,
            onPressed: onRetry,
          ),
        ),
      ],
    );
  }
}
