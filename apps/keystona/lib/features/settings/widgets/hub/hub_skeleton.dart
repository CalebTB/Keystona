import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';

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
