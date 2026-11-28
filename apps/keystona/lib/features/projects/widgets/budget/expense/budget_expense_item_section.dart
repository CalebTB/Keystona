import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../../../../core/widgets/aurora/aurora_glide_group.dart';
import '../../../../../core/widgets/aurora/aurora_select_field.dart';
import '../../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../budget_copy.dart';
import '../../../models/project_budget_item.dart';
import '../../../models/project_phase.dart';
import 'budget_bought_before.dart';
import 'budget_expense_controllers.dart';
import 'budget_expense_fields.dart';

/// "What did you buy", the bought-before offer, category chips and phase.
class BudgetExpenseItemSection extends StatelessWidget {
  const BudgetExpenseItemSection({
    super.key,
    required this.fields,
    required this.controllers,
    required this.phases,
    required this.boughtBefore,
    required this.onUseBefore,
    required this.onChanged,
  });

  final BudgetExpenseFields fields;
  final BudgetExpenseControllers controllers;
  final List<ProjectPhase> phases;
  final BoughtBeforeOffer? boughtBefore;
  final VoidCallback onUseBefore;

  /// A field changed; the host rebuilds.
  final VoidCallback onChanged;

  static const int _nameMaxLength = 80;

  Future<void> _pickPhase(BuildContext context) async {
    final index = await AuroraSheet.actionSheet(
      context,
      title: BudgetCopy.phase,
      actions: [
        for (final p in phases) AuroraSheetAction(label: p.name),
        const AuroraSheetAction(label: BudgetCopy.noPhase),
      ],
    );
    if (index == null) return;
    fields.phaseId = index < phases.length ? phases[index].id : null;
    onChanged();
  }

  String? get _phaseName {
    for (final p in phases) {
      if (p.id == fields.phaseId) return p.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space6));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraTextField(
          label: BudgetCopy.whatDidYouBuy,
          required: true,
          controller: controllers.name,
          hintText: BudgetCopy.whatHint,
          maxLength: _nameMaxLength,
          onChanged: (v) {
            fields.name = v;
            onChanged();
          },
        ),
        if (boughtBefore != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space4)),
          BudgetBoughtBefore(offer: boughtBefore!, onUse: onUseBefore),
        ],
        gap,
        const AuroraFieldLabel(label: BudgetCopy.category, isRequired: true),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        AuroraGlideGroup<String>(
          values: BudgetUnits.categories,
          selected: fields.category,
          spacing: a.of(AuroraSpacing.space3),
          runSpacing: a.of(AuroraSpacing.space3),
          semanticLabelOf: BudgetCategories.kitLabel,
          onChanged: (c) {
            fields.category = c;
            onChanged();
          },
          itemBuilder: (context, c, isSelected) => FilterPillFace(
            label: BudgetCategories.kitLabel(c),
            selected: isSelected,
          ),
        ),
        if (phases.isNotEmpty) ...[
          gap,
          AuroraSelectField(
            label: BudgetCopy.phase,
            value: _phaseName ?? BudgetCopy.noPhase,
            onTap: () => _pickPhase(context),
          ),
        ],
      ],
    );
  }
}
