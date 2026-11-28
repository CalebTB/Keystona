import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// Placeholder block for the Premium card while the plan numbers load; it
/// keeps the card's footprint so nothing jumps when the data arrives.
class HubPremiumSkeleton extends StatelessWidget {
  const HubPremiumSkeleton({super.key});

  /// Card height as a multiple of a row, close to the real card.
  static const double _rows = 4.5;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      label: 'Loading',
      child: Container(
        height: a.of(AuroraSettingsBSizes.rowMinHeight) * _rows,
        decoration: const BoxDecoration(
          color: AuroraColors.inkDisabledFill,
          borderRadius: AuroraRadius.banner,
        ),
      ),
    );
  }
}

/// Placeholder for one Settings row whose label is not known yet (the Home
/// row before the address arrives). Same height as a row, so nothing jumps.
class HubRowSkeleton extends StatelessWidget {
  const HubRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      label: 'Loading',
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space4,
        ),
        child: Container(
          height: a.of(AuroraSettingsBSizes.rowTile),
          decoration: const BoxDecoration(
            color: AuroraColors.inkDisabledFill,
            borderRadius: AuroraRadius.tile,
          ),
        ),
      ),
    );
  }
}
