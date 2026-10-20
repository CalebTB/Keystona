import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../item_done_copy.dart';

/// Shown over the Done list when one of its two sources failed to load: what
/// is missing, and a "Try again" link.
class ItemDonePartialNotice extends StatelessWidget {
  const ItemDonePartialNotice({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: a.of(AuroraSpacing.space4),
      children: [
        Text(message, style: AuroraType.meta),
        AuroraPressable(
          onTap: onRetry,
          semanticLabel: ItemDoneCopy.retry,
          enforceTouchTarget: true,
          child: Text(
            ItemDoneCopy.retry,
            style: AuroraType.meta.copyWith(color: AuroraColors.cobalt),
          ),
        ),
      ],
    );
  }
}
