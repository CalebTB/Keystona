import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_scale.dart';

/// Lime round knob with two arrows: the drag handle of a before / after
/// divider.
class PairKnob extends StatelessWidget {
  const PairKnob({super.key, required this.size, required this.iconSize});

  /// Diameter and arrow size in kit px (scaled here).
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: a.of(size),
      height: a.of(size),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AuroraColors.lime,
        boxShadow: [
          BoxShadow(
            color: AuroraPhotosColors.knobShadow,
            blurRadius: AuroraPhotosSizes.knobBlur,
          ),
        ],
      ),
      child: Icon(
        Icons.compare_arrows,
        size: a.of(iconSize),
        color: AuroraColors.ink,
      ),
    );
  }
}
