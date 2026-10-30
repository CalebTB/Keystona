import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_c.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// Fill of a [ChevronPill].
enum ChevronPillTone { cobalt, coral, outline }

/// A full-width pill that ends in a chevron ("Review all 8 overdue >",
/// "Catch up on 3 tasks >"). [large] is the 46 pt, 15 px button; otherwise
/// 44 pt and 14 px.
class ChevronPill extends StatelessWidget {
  const ChevronPill({
    super.key,
    required this.label,
    required this.tone,
    required this.onTap,
    this.large = false,
  });

  final String label;
  final ChevronPillTone tone;
  final VoidCallback onTap;
  final bool large;

  Color get _fill => switch (tone) {
    ChevronPillTone.cobalt => AuroraColors.cobalt,
    ChevronPillTone.coral => AuroraColors.coral,
    ChevronPillTone.outline => AuroraColors.paper,
  };

  Color get _foreground =>
      tone == ChevronPillTone.outline ? AuroraColors.ink : AuroraColors.paper;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final style = (large ? AuroraType.button : AuroraType.buttonSm).copyWith(
      color: _foreground,
    );
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          minHeight: a.minControl(
            large ? AuroraSizes.buttonHeight : AuroraSizes.minTouch,
          ),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.pillH),
        decoration: BoxDecoration(
          color: _fill,
          borderRadius: AuroraRadius.full,
          border: tone == ChevronPillTone.outline
              ? Border.all(
                  color: AuroraColors.inkBorderStrong,
                  width: AuroraBorders.emphasis,
                )
              : null,
        ),
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(label, textAlign: TextAlign.center, style: style),
              ),
              SizedBox(width: a.of(AuroraSpacing.space1)),
              Icon(
                Icons.chevron_right_rounded,
                size: a.of(AuroraHomeTabCSizes.chevronPillIcon),
                color: _foreground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
