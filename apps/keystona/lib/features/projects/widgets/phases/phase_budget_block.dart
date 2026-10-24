import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../phases_copy.dart';
import '../../phases_rules.dart';
import 'phase_money_bar.dart';
import 'phase_tone_colors.dart';

/// BUDGET of PhaseEdit: the "$" field, and (once money is known) the bar with
/// "$4,580 spent" and what is left in the phase.
class PhaseBudgetBlock extends StatelessWidget {
  const PhaseBudgetBlock({
    super.key,
    required this.controller,
    required this.spent,
    required this.plan,
    required this.showUse,
  });

  final TextEditingController controller;

  /// Spent on this phase so far (0 for a new phase).
  final double spent;

  /// The amount typed in the field.
  final double plan;

  /// False hides the bar (a new phase has nothing spent).
  final bool showUse;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final use = PhasesRules.budgetUse(plan, spent);
    final showLine = showUse && (plan > 0 || spent > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuroraFieldLabel(label: PhasesCopy.setAsideLabel, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        AuroraFieldBox(
          child: Row(
            children: [
              Text(
                r'$',
                style: AuroraType.input.copyWith(color: AuroraColors.inkSecondary),
              ),
              SizedBox(width: a.of(AuroraSpacing.space1)),
              Expanded(
                child: Semantics(
                  label: PhasesCopy.setAsideLabel,
                  textField: true,
                  child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: AuroraType.input.copyWith(fontFeatures: AuroraType.number.fontFeatures),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: a.of(AuroraSpacing.space5),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showUse) ...[
          SizedBox(height: a.of(AuroraSpacing.space5)),
          Row(
            children: [
              Expanded(child: PhaseBar(fraction: use.fraction, tone: use.tone)),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Flexible(
                child: Text(
                  PhasesCopy.spent(PhasesRules.money(spent)),
                  style: AuroraType.number.copyWith(
                    color: use.tone == PhaseTone.cobalt
                        ? AuroraColors.ink
                        : use.tone.text,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (showLine) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(
            use.left >= 0
                ? PhasesCopy.leftInPhase(PhasesRules.money(use.left), use.percent)
                : PhasesCopy.overInPhase(PhasesRules.money(-use.left)),
            style: AuroraType.helper,
          ),
        ],
      ],
    );
  }
}
