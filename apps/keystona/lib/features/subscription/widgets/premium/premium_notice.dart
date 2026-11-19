import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';

/// A calm panel where the plans would be: store not set up, or already
/// subscribed.
class PremiumNotice extends StatelessWidget {
  const PremiumNotice({
    super.key,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space7),
      children: [
        Container(
          padding: a.all(AuroraSpacing.space7),
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.inkBorderStrong,
              width: AuroraBorders.regular,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: a.of(AuroraSpacing.space3),
            children: [
              Text(title, style: AuroraType.h3),
              Text(body, style: AuroraSubType.body),
            ],
          ),
        ),
        SecondaryButton(label: actionLabel, onPressed: onAction, expand: true),
      ],
    );
  }
}
