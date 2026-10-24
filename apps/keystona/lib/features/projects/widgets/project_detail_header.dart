import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// Eyebrow ("IN PROGRESS · STARTED AUG 31"), project name and the mono line.
class ProjectDetailHeader extends StatelessWidget {
  const ProjectDetailHeader({
    super.key,
    required this.eyebrow,
    required this.name,
    this.meta,
  });

  final String eyebrow;
  final String name;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(header: true, child: Text(name, style: AuroraType.h1)),
        if (meta != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Text(meta!, style: AuroraType.meta),
        ],
      ],
    );
  }
}
