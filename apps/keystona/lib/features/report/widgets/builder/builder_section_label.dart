import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';

/// A mono section label (`WHO IT'S FOR`) with an optional right-aligned value
/// (`3 PAGES`), then [child] and an optional mono [help] line.
class BuilderSection extends StatelessWidget {
  const BuilderSection({
    super.key,
    required this.label,
    required this.child,
    this.trailing,
    this.help,
  });

  final String label;
  final String? trailing;
  final String? help;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space3),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: AuroraType.label,
                semanticsLabel: label,
              ),
            ),
            if (trailing != null)
              Text(trailing!, textAlign: TextAlign.end, style: AuroraType.meta),
          ],
        ),
        child,
        if (help != null) Text(help!, style: AuroraType.helper),
      ],
    );
  }
}
