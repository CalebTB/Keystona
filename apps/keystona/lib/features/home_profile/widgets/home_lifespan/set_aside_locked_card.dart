import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../home_followup_copy.dart';

/// What free accounts see in place of the set-aside table: a lock, one line
/// about what Premium adds (no amounts) and the unlock button.
class SetAsideLockedCard extends StatelessWidget {
  const SetAsideLockedCard({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Padding(
        padding: a.all(AuroraSpacing.space8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.lock_outline,
              size: a.of(AuroraIconSizes.xl),
              color: AuroraColors.inkPlaceholder,
            ),
            SizedBox(height: a.of(AuroraSpacing.space3)),
            Text(
              HomeFollowupCopy.setAsideLocked,
              textAlign: TextAlign.center,
              style: AuroraType.bodySm.copyWith(color: AuroraColors.inkSubtle),
            ),
            SizedBox(height: a.of(AuroraSpacing.space6)),
            PrimaryButton(
              label: HomeFollowupCopy.setAsideUnlock,
              onPressed: onUnlock,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}
