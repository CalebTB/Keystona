import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../contractors_copy.dart';
import '../presenters/projdoc_format.dart';
import 'projdoc_date_field.dart';
import 'projdoc_sheet.dart';
import 'projdoc_sheet_frame.dart';
import 'invalid_save_target.dart';
import '../../../core/widgets/aurora/aurora_button.dart';

/// What the "Other payment" sheet collected.
class ExpenseValues {
  const ExpenseValues({
    required this.name,
    required this.amount,
    required this.on,
    required this.paid,
  });

  final String name;
  final double amount;
  final DateTime on;
  final bool paid;
}

/// "Other payment": an expense for the contractor (the budget line is added
/// under Labor with the contractor as vendor), not a contract payment.
abstract final class ContractorExpenseSheet {
  /// [onSave] returns false after showing its own error, which keeps the
  /// sheet open.
  static Future<void> show(
    BuildContext context, {
    required String suggestedName,
    required Future<bool> Function(ExpenseValues values) onSave,
  }) {
    return ProjdocSheet.show<void>(
      context,
      builder: (sheetContext) => _ExpenseBody(
        suggestedName: suggestedName,
        onSave: onSave,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }
}

class _ExpenseBody extends StatefulWidget {
  const _ExpenseBody({
    required this.suggestedName,
    required this.onSave,
    required this.onClose,
  });

  final String suggestedName;
  final Future<bool> Function(ExpenseValues) onSave;
  final VoidCallback onClose;

  @override
  State<_ExpenseBody> createState() => _ExpenseBodyState();
}

class _ExpenseBodyState extends State<_ExpenseBody> {
  late final _name = TextEditingController(text: widget.suggestedName);
  final _amount = TextEditingController();
  late DateTime _on = ProjdocFormat.dayOf(DateTime.now());
  bool _paid = true;
  SaveStatus _status = SaveStatus.idle;
  final _formKey = GlobalKey<FormState>();
  final _firstSlot = InvalidSaveSlot();
  final _amountSlot = InvalidSaveSlot();
  bool _tried = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _firstSlot.dispose();
    _amountSlot.dispose();
    super.dispose();
  }

  double? get _parsed => ProjdocFormat.parseMoney(_amount.text);

  bool get _valid => _name.text.trim().isNotEmpty && (_parsed ?? 0) > 0;

  bool get _canTap => _status != SaveStatus.saving;

  /// A6: Save was tapped with an invalid field. Show the error, then shake
  /// and scroll to the first invalid one. Nothing is saved.
  void _rejectSave() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    (_name.text.trim().isEmpty ? _firstSlot : _amountSlot).reveal(context);
  }

  Future<void> _save() async {
    if (!_valid) return _rejectSave();
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          final saved = await widget.onSave(
            ExpenseValues(
              name: _name.text.trim(),
              amount: _parsed!,
              on: _on,
              paid: _paid,
            ),
          );
          if (!saved) throw StateError('save rejected');
          return SaveOutcome.saved;
        },
        onDone: widget.onClose,
      );
    } catch (_) {
      // The owner already showed its error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    return ProjdocSheetFrame(
      title: ContractorsCopy.expenseTitle,
      cancelLabel: ContractorsCopy.cancel,
      onCancel: widget.onClose,
      saveLabel: ContractorsCopy.save,
      onSave: _canTap ? _save : null,
      status: _status,
      child: Form(
        key: _formKey,
        autovalidateMode: _tried
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InvalidSaveTarget(
              slot: _firstSlot,
              child: AuroraTextField(
                label: ContractorsCopy.expenseWhat,
                controller: _name,
                required: true,
                validator: (t) =>
                    (t ?? '').trim().isEmpty ? ContractorsCopy.addWhat : null,
                hintText: ContractorsCopy.expenseWhatHint,
                onChanged: (_) => setState(() {}),
              ),
            ),
            gap,
            InvalidSaveTarget(
              slot: _amountSlot,
              child: AuroraTextField(
                label: ContractorsCopy.expenseAmount,
                controller: _amount,
                required: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (_) =>
                    (_parsed ?? 0) > 0 ? null : ContractorsCopy.addAmount,
                onChanged: (_) => setState(() {}),
              ),
            ),
            gap,
            ProjdocDateField(
              label: ContractorsCopy.expenseWhen,
              value: _on,
              onChanged: (d) => setState(() => _on = d),
            ),
            gap,
            AuroraToggleRow(
              label: ContractorsCopy.expensePaid,
              helperText: _paid
                  ? ContractorsCopy.expensePaidOn
                  : ContractorsCopy.expensePaidOff,
              value: _paid,
              onChanged: (v) => setState(() => _paid = v),
            ),
            gap,
            Text(ContractorsCopy.expenseNote, style: AuroraType.helper),
          ],
        ),
      ),
    );
  }
}
