import 'package:flutter/cupertino.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// "‹ Projects" on the left, text actions ("Edit", "Share") on the right.
class ProjectTopBar extends StatelessWidget {
  const ProjectTopBar({
    super.key,
    required this.backLabel,
    required this.onBack,
    this.actions = const [],
  });

  final String backLabel;
  final VoidCallback onBack;
  final List<ProjectBarAction> actions;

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
        for (final action in actions) ...[
          SizedBox(width: a.of(AuroraSpacing.space3)),
          Flexible(child: action),
        ],
      ],
    );
  }
}

/// One text action in the [ProjectTopBar].
class ProjectBarAction extends StatelessWidget {
  const ProjectBarAction({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: a.of(AuroraIconSizes.md),
              color: AuroraColors.ink,
            ),
            SizedBox(width: a.of(AuroraSpacing.space2)),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuroraType.button,
            ),
          ),
        ],
      ),
    );
  }
}
