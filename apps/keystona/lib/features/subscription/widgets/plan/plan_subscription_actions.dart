import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../services/plan_details.dart';

/// Manage in the store, switch plan, cancel, and the mono reassurance line.
class PlanSubscriptionActions extends StatelessWidget {
  const PlanSubscriptionActions({
    super.key,
    required this.details,
    required this.onManage,
    required this.onSwitch,
    required this.onCancel,
  });

  final PlanDetails details;
  final VoidCallback? onManage;
  final VoidCallback? onSwitch;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final switchLabel = details.switchLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space5),
      children: [
        SecondaryButton(
          label: details.manageLabel,
          onPressed: onManage,
          expand: true,
        ),
        if (switchLabel != null || details.canCancel)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (switchLabel != null)
                Flexible(
                  child: _TextAction(
                    label: switchLabel,
                    color: AuroraColors.cobalt,
                    onTap: onSwitch,
                  ),
                ),
              if (details.canCancel)
                Flexible(
                  child: _TextAction(
                    label: details.cancelLabel,
                    color: AuroraColors.coralDeep,
                    onTap: onCancel,
                  ),
                ),
            ],
          ),
        Text(details.footer, style: AuroraType.helper),
      ],
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: Text(label, style: AuroraType.buttonSm.copyWith(color: color)),
        ),
      ),
    );
  }
}
