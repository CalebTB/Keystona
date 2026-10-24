import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../presenters/project_tone.dart';
import '../services/project_status_service.dart';

/// An outlined status pill ("ON HOLD", "FIXTURES OVER"). Words carry the
/// meaning; the tone only colors the outline and text.
class ProjectPill extends StatelessWidget {
  const ProjectPill(this.label, {super.key, this.tone = StatusTone.neutral});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final neutral = tone == StatusTone.neutral;
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space3,
        vertical: AuroraSpacing.space1,
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: neutral ? AuroraColors.inkBorderStrong : ProjectTone.fill(tone),
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AuroraType.labelSm.copyWith(color: ProjectTone.text(tone)),
      ),
    );
  }
}
