import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// A tappable chip on a note that leads to a contractor or a document
/// ("MIKE'S TILE & BATH", "RECEIPT · $1,500").
class NoteLinkChip extends StatelessWidget {
  const NoteLinkChip({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: Container(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space4,
          vertical: AuroraSpacing.space2,
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(
            color: AuroraColors.inkBorderStrong,
            width: AuroraBorders.regular,
          ),
        ),
        child: Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AuroraType.labelSm.copyWith(
            color: AuroraColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
