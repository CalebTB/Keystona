import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../budget_copy.dart';

/// Quantity field: a minus button, the number (editable), a plus button.
class BudgetStepperField extends StatelessWidget {
  const BudgetStepperField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.onStep,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Called with -1 or 1.
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuroraFieldLabel(label: label, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        AuroraFieldBox(
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              _StepButton(
                icon: CupertinoIcons.minus,
                label: BudgetCopy.lessOne,
                onTap: () => onStep(-1),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: AuroraBudgetType.stepperValue,
                  cursorColor: AuroraColors.cobalt,
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              _StepButton(
                icon: CupertinoIcons.add,
                label: BudgetCopy.moreOne,
                onTap: () => onStep(1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: SizedBox(
        width: a.of(AuroraBudgetSizes.stepperButton),
        child: Icon(
          icon,
          size: a.of(AuroraIconSizes.md),
          color: AuroraColors.cobalt,
        ),
      ),
    );
  }
}
