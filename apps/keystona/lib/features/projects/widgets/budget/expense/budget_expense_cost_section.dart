import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/widgets/aurora/aurora_form_section.dart';
import '../../../../../core/widgets/aurora/aurora_select_field.dart';
import '../../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import '../../../models/project_budget_summary.dart';
import '../budget_segmented.dart';
import 'budget_expense_controllers.dart';
import 'budget_expense_fields.dart';
import 'budget_expense_total_card.dart';
import 'budget_money_field.dart';
import 'budget_stepper_field.dart';

/// COST section: Quantity x price or One total, the return switch and the
/// live total card.
class BudgetExpenseCostSection extends StatelessWidget {
  const BudgetExpenseCostSection({
    super.key,
    required this.fields,
    required this.controllers,
    required this.categoryLine,
    required this.editing,
    required this.priceHelp,
    required this.onChanged,
  });

  final BudgetExpenseFields fields;
  final BudgetExpenseControllers controllers;
  final CategoryBudgetLine? categoryLine;
  final ProjectBudgetItem? editing;

  /// "SAME AS JUN 21 AT VALLEY LUMBER" and the like, or null.
  final String? priceHelp;
  final VoidCallback onChanged;

  Future<void> _pickUnit(BuildContext context) async {
    final index = await AuroraSheet.actionSheet(
      context,
      title: BudgetCopy.unit,
      actions: [
        for (final u in BudgetUnits.all) AuroraSheetAction(label: u.label),
      ],
    );
    if (index == null) return;
    fields.unit = BudgetUnits.all[index].value;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final quantityMode = fields.mode == CostMode.quantity;
    return AuroraFormSection(
      title: BudgetCopy.cost,
      children: [
        BudgetSegmented<CostMode>(
          options: const [
            (value: CostMode.quantity, label: BudgetCopy.quantityTimesPrice),
            (value: CostMode.total, label: BudgetCopy.oneTotal),
          ],
          selected: fields.mode,
          onChanged: (m) {
            fields.mode = m;
            onChanged();
          },
        ),
        if (quantityMode) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: BudgetStepperField(
                  label: BudgetCopy.quantity,
                  controller: controllers.qty,
                  onChanged: (v) {
                    fields.qty = v;
                    onChanged();
                  },
                  onStep: (by) {
                    fields.stepQuantity(by);
                    controllers.qty.text = fields.qty;
                    onChanged();
                  },
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Expanded(
                child: AuroraSelectField(
                  label: BudgetCopy.unit,
                  value: BudgetUnits.label(fields.unit),
                  onTap: () => _pickUnit(context),
                ),
              ),
            ],
          ),
          BudgetMoneyField(
            label: BudgetCopy.pricePer(fields.unit),
            controller: controllers.price,
            helperText: priceHelp,
            onChanged: (v) {
              fields.price = v;
              onChanged();
            },
          ),
        ] else
          BudgetMoneyField(
            label: BudgetCopy.amount,
            controller: controllers.amount,
            helperText: BudgetCopy.amountHelp,
            onChanged: (v) {
              fields.amount = v;
              onChanged();
            },
          ),
        AuroraToggleRow(
          label: BudgetCopy.itsAReturn,
          helperText: BudgetCopy.returnHelp,
          value: fields.isReturn,
          onChanged: (v) {
            fields.isReturn = v;
            onChanged();
          },
        ),
        BudgetExpenseTotalCard(
          fields: fields,
          effect: fields.effect(categoryLine, editing: editing),
        ),
      ],
    );
  }

  /// The price help line for a typed price against what was paid before.
  static String? helpFor({
    required double typed,
    required BoughtBefore? before,
  }) {
    final prior = before?.unitPrice;
    if (prior == null || typed <= 0) return null;
    final date = before!.purchasedOn == null
        ? ''
        : BudgetFormat.dayUpper(before.purchasedOn!);
    if (typed == prior) {
      return BudgetCopy.sameAs(date, (before.vendor ?? '').toUpperCase());
    }
    final price = BudgetFormat.money2(prior);
    return typed > prior
        ? BudgetCopy.upFrom(price, date)
        : BudgetCopy.downFrom(price, date);
  }
}
