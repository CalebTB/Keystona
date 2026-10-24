import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// An eyebrow ("IN PROGRESS · 4") with an optional trailing control.
class ProjectSectionLabel extends StatelessWidget {
  const ProjectSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Semantics(
            header: true,
            child: Text(text, style: AuroraType.label),
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: a.of(AuroraSpacing.space3)),
          Flexible(child: trailing!),
        ],
      ],
    );
  }
}
