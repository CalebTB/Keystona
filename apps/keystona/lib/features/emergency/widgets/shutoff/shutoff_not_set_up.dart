import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../shutoff_copy.dart';
import 'shutoff_title_block.dart';

/// A shutoff page for a shutoff that has no record yet: the heading, a line
/// on why to set it up, and the button that opens the Setup sheet.
class ShutoffNotSetUp extends StatelessWidget {
  const ShutoffNotSetUp({
    super.key,
    required this.utilityType,
    required this.onSetUp,
  });

  final String utilityType;
  final VoidCallback onSetUp;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShutoffTitleBlock(utilityType: utilityType, ready: false),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        Text(ShutoffCopy.notSetUpTitle, style: AuroraType.h2),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Text(ShutoffCopy.notSetUpBody, style: AuroraType.bodyLg),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        PrimaryButton(
          label: ShutoffCopy.setUpAction,
          expand: true,
          onPressed: onSetUp,
        ),
      ],
    );
  }
}
