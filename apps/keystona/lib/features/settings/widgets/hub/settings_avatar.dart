import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_typography.dart';

/// Cobalt circle with the user's initial. The glyph scales with [diameter].
class SettingsAvatar extends StatelessWidget {
  const SettingsAvatar({
    super.key,
    required this.initial,
    required this.diameter,
  });

  final String initial;
  final double diameter;

  /// Initial height as a share of the circle.
  static const double _glyphShare = 0.4;

  @override
  Widget build(BuildContext context) {
    final size = context.aurora.of(diameter);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AuroraColors.cobalt,
          shape: BoxShape.circle,
        ),
        child: Text(
          initial,
          style: AuroraType.h1.copyWith(
            color: AuroraColors.paper,
            fontSize: size * _glyphShare,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
