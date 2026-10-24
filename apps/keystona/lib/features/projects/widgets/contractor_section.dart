import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import 'projdoc_section_label.dart';

/// A tracked label (with an optional trailing widget) above its content.
class ContractorSection extends StatelessWidget {
  const ContractorSection({
    super.key,
    required this.label,
    required this.child,
    this.trailing,
  });

  final String label;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjdocSectionLabel(label, trailing: trailing),
        SizedBox(height: context.aurora.of(AuroraSpacing.space4)),
        child,
      ],
    );
  }
}
