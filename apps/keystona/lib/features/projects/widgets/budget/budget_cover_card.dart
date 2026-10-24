import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';

/// Coral-outline card on an over-budget category: "Fixtures is $620 over.
/// Contingency still has $1,500 untouched." and the cobalt "Cover $620 from
/// contingency" button. The one coral surface of the screen.
class BudgetCoverCard extends StatelessWidget {
  const BudgetCoverCard({
    super.key,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.onCover,
  });

  final String title;
  final String body;
  final String buttonLabel;
  final VoidCallback onCover;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: double.infinity,
      padding: a.all(AuroraSpacing.space7),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.coral,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AuroraType.h2),
          SizedBox(height: a.of(AuroraSpacing.space2)),
          Text(
            body,
            style: AuroraType.bodyLg.copyWith(color: AuroraColors.inkBody),
          ),
          SizedBox(height: a.of(AuroraSpacing.space6)),
          PrimaryButton(label: buttonLabel, expand: true, onPressed: onCover),
        ],
      ),
    );
  }
}
