import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../../../../core/widgets/aurora/aurora_odometer.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../budget_copy.dart';

/// Quantity field: a minus button, the number (editable), a plus button.
class BudgetStepperField extends StatefulWidget {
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
  State<BudgetStepperField> createState() => _BudgetStepperFieldState();
}

class _BudgetStepperFieldState extends State<BudgetStepperField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(BudgetStepperField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final label = widget.label;
    final controller = widget.controller;
    // C13: while the field is not being edited, a whole number rolls like an
    // odometer on top of the (then invisible) text field, which still takes
    // the tap and the keyboard.
    final rolled = _focus.hasFocus ? null : int.tryParse(controller.text);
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
                onTap: () => widget.onStep(-1),
              ),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    TextField(
                      controller: controller,
                      focusNode: _focus,
                      onChanged: widget.onChanged,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: rolled == null
                          ? AuroraBudgetType.stepperValue
                          : AuroraBudgetType.stepperValue.copyWith(
                              color: AuroraStructure.transparent,
                            ),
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
                    if (rolled != null)
                      IgnorePointer(
                        child: ExcludeSemantics(
                          child: AuroraOdometer(
                            value: rolled,
                            style: AuroraBudgetType.stepperValue,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _StepButton(
                icon: CupertinoIcons.add,
                label: BudgetCopy.moreOne,
                onTap: () => widget.onStep(1),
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
      squeeze: true,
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
