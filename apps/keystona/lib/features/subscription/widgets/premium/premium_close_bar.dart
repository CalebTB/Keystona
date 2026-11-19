import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_subscription.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../subscription_copy.dart';

/// Top row of the paywall: close (X) at the left edge, Restore at the right.
class PremiumCloseBar extends StatelessWidget {
  const PremiumCloseBar({
    super.key,
    required this.onClose,
    required this.onRestore,
  });

  final VoidCallback onClose;

  /// Null while a purchase or restore is running.
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AuroraPressable(
          onTap: onClose,
          semanticLabel: SubscriptionCopy.closeSemantics,
          child: SizedBox.square(
            dimension: a.minControl(AuroraSizes.minTouch),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Icon(
                Icons.close_rounded,
                size: a.of(AuroraSubSizes.closeGlyph),
                color: AuroraColors.ink,
              ),
            ),
          ),
        ),
        AuroraPressable(
          onTap: onRestore,
          semanticLabel: SubscriptionCopy.restore,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraSizes.minTouch),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              widthFactor: 1,
              child: Text(SubscriptionCopy.restore, style: AuroraSubType.link),
            ),
          ),
        ),
      ],
    );
  }
}
