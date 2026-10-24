import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// The tracked label above a card ("PAPERWORK"), with an optional widget at
/// the right ("All notes").
class ProjdocSectionLabel extends StatelessWidget {
  const ProjdocSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final label = Text(
      text.toUpperCase(),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AuroraType.label,
    );
    if (trailing == null) return label;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: label),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        Flexible(child: trailing!),
      ],
    );
  }
}
