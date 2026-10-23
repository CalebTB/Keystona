import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// Small tag: the "24/7" outline pill, or the filled coral "PINNED" tag.
/// Words always carry the meaning; the fill only adds emphasis.
class ContactPill extends StatelessWidget {
  const ContactPill({
    super.key,
    required this.label,
    this.filled = false,
    this.muted = false,
  });

  final String label;

  /// Coral fill with paper text (pinned).
  final bool filled;

  /// Lighter text for the "not" state.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final Color text = filled
        ? AuroraColors.paper
        : (muted ? AuroraColors.inkSecondary : AuroraColors.inkSubtle);
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space2,
        vertical: AuroraSpacing.space1 / 2,
      ),
      decoration: BoxDecoration(
        color: filled ? AuroraColors.coral : AuroraColors.paper,
        borderRadius: AuroraRadius.full,
        border: filled
            ? null
            : Border.all(
                color: AuroraColors.inkBorderStrong,
                width: AuroraBorders.regular,
              ),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        style: AuroraType.labelSm.copyWith(
          color: text,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
