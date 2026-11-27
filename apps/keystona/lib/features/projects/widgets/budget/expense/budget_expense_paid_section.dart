import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../../core/widgets/aurora/aurora_form_section.dart';
import '../../../../../core/widgets/aurora/aurora_select_field.dart';
import '../../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import 'budget_expense_controllers.dart';
import 'budget_expense_fields.dart';
import 'budget_receipt_pick.dart';

/// PAID & RECEIPT section: where, recent stores, when, paid, receipt.
class BudgetExpensePaidSection extends StatelessWidget {
  const BudgetExpensePaidSection({
    super.key,
    required this.fields,
    required this.controllers,
    required this.recentVendors,
    required this.hasPhoto,
    required this.alreadySaved,
    required this.tripsHelp,
    required this.onTakePhoto,
    required this.onRemovePhoto,
    required this.onChanged,
    this.thumbKey,
  });

  final BudgetExpenseFields fields;
  final BudgetExpenseControllers controllers;
  final List<String> recentVendors;
  final bool hasPhoto;
  final bool alreadySaved;

  /// "4 OF 5 STORE TRIPS ON THIS PROJECT HAVE ONE", or null.
  final String? tripsHelp;
  final VoidCallback onTakePhoto;
  final VoidCallback onRemovePhoto;
  final VoidCallback onChanged;

  /// Key on the receipt thumbnail (C2 flies from it).
  final Key? thumbKey;

  static const int _vendorMaxLength = 60;

  /// How far back and forward the date picker reaches, in years.
  static const int _pickerYears = 10;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: fields.date,
      firstDate: DateTime(now.year - _pickerYears),
      lastDate: DateTime(now.year + _pickerYears),
    );
    if (picked == null) return;
    fields.date = picked;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraFormSection(
      title: BudgetCopy.paidAndReceipt,
      isOptional: true,
      children: [
        AuroraTextField(
          label: BudgetCopy.where,
          controller: controllers.vendor,
          hintText: BudgetCopy.whereHint,
          maxLength: _vendorMaxLength,
          onChanged: (v) {
            fields.vendor = v;
            onChanged();
          },
        ),
        if (recentVendors.isNotEmpty)
          Wrap(
            spacing: a.of(AuroraSpacing.space3),
            runSpacing: a.of(AuroraSpacing.space3),
            children: [
              for (final v in recentVendors)
                FilterPill(
                  label: v,
                  selected: fields.vendor.trim() == v,
                  onTap: () {
                    fields.vendor = v;
                    controllers.vendor.text = v;
                    onChanged();
                  },
                ),
            ],
          ),
        AuroraSelectField(
          label: BudgetCopy.when,
          value: BudgetFormat.numeric(fields.date),
          suffix: Icon(CupertinoIcons.calendar, size: a.of(AuroraIconSizes.md)),
          onTap: () => _pickDate(context),
        ),
        AuroraToggleRow(
          label: BudgetCopy.paidInFull,
          helperText: fields.isPaid
              ? BudgetCopy.countsAsPaid
              : BudgetCopy.showsNotPaid,
          value: fields.isPaid,
          onChanged: (v) {
            fields.isPaid = v;
            onChanged();
          },
        ),
        BudgetReceiptPick(
          hasPhoto: hasPhoto,
          alreadySaved: alreadySaved,
          onTake: onTakePhoto,
          onRemove: onRemovePhoto,
          help: tripsHelp,
          thumbKey: thumbKey,
        ),
      ],
    );
  }
}
