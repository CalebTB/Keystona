import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// Back link at the left (chevron plus the parent's name) and an optional
/// action at the right.
class ContactTopBar extends StatelessWidget {
  const ContactTopBar({
    super.key,
    required this.backLabel,
    required this.onBack,
    this.trailing,
  });

  final String backLabel;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: AuroraPressable(
            onTap: onBack,
            semanticLabel: 'Back to $backLabel',
            enforceTouchTarget: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.chevron_back,
                  size: a.of(AuroraIconSizes.lg),
                  color: AuroraColors.ink,
                ),
                SizedBox(width: a.of(AuroraSpacing.space1)),
                Flexible(
                  child: Text(
                    backLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraType.button.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
