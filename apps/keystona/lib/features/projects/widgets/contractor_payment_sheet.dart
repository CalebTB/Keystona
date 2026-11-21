import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../contractors_copy.dart';
import '../models/project_payment.dart';
import '../presenters/projdoc_format.dart';
import 'projdoc_date_field.dart';
import 'projdoc_sheet.dart';
import 'projdoc_sheet_frame.dart';
import 'invalid_save_target.dart';
import 'projdoc_text_action.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/widgets/aurora/aurora_button.dart';

/// What the payment sheet collected.
class PaymentValues {
  const PaymentValues({
    required this.label,
    required this.amount,
    this.dueOn,
    this.paidOn,
    this.method,
  });

  final String label;
  final double amount;
  final DateTime? dueOn;
  final DateTime? paidOn;
  final String? method;
}

/// Add or edit one scheduled payment to a contractor (a deposit, the
/// balance). Edit mode offers Delete.
abstract final class ContractorPaymentSheet {
  /// [onSave] and [onDelete] return false after showing their own error,
  /// which keeps the sheet open.
  static Future<void> show(
    BuildContext context, {
    ProjectPayment? existing,
    required String suggestedLabel,
    required Future<bool> Function(PaymentValues values) onSave,
    Future<bool> Function()? onDelete,
  }) {
    return ProjdocSheet.show<void>(
      context,
      builder: (sheetContext) => _PaymentBody(
        existing: existing,
        suggestedLabel: suggestedLabel,
        onSave: onSave,
        onDelete: onDelete,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }
}

class _PaymentBody extends StatefulWidget {
  const _PaymentBody({
    required this.existing,
    required this.suggestedLabel,
    required this.onSave,
    required this.onDelete,
    required this.onClose,
  });

  final ProjectPayment? existing;
  final String suggestedLabel;
  final Future<bool> Function(PaymentValues) onSave;
  final Future<bool> Function()? onDelete;
  final VoidCallback onClose;

  @override
  State<_PaymentBody> createState() => _PaymentBodyState();
}

class _PaymentBodyState extends State<_PaymentBody> {
  late final _label = TextEditingController(
    text: widget.existing?.label ?? widget.suggestedLabel,
  );
  late final _amount = TextEditingController(
    text: ProjdocFormat.moneyField(widget.existing?.amount),
  );
  late final _method = TextEditingController(text: widget.existing?.method);
  late DateTime? _due = widget.existing?.dueOn;
  late DateTime? _paid = widget.existing?.paidOn;
  bool _busy = false;
  SaveStatus _status = SaveStatus.idle;
  final _formKey = GlobalKey<FormState>();
  final _firstSlot = InvalidSaveSlot();
  final _amountSlot = InvalidSaveSlot();
  bool _tried = false;

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    _method.dispose();
    _firstSlot.dispose();
    _amountSlot.dispose();
    super.dispose();
  }

  double? get _parsed => ProjdocFormat.parseMoney(_amount.text);

  bool get _valid => _label.text.trim().isNotEmpty && (_parsed ?? 0) > 0;

  bool get _canTap => !_busy && _status != SaveStatus.saving;

  Future<void> _run(Future<bool> Function() action) async {
    setState(() => _busy = true);
    final done = await action();
    if (!mounted) return;
    if (done) {
      widget.onClose();
    } else {
      setState(() => _busy = false);
    }
  }

  /// A6: Save was tapped with an invalid field. Show the error, then shake
  /// and scroll to the first invalid one. Nothing is saved.
  void _rejectSave() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    (_label.text.trim().isEmpty ? _firstSlot : _amountSlot).reveal(context);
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
          final method = _method.text.trim();
          final saved = await widget.onSave(
            PaymentValues(
              label: _label.text.trim(),
              amount: _parsed!,
              dueOn: _due,
              paidOn: _paid,
              method: method.isEmpty ? null : method,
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
    final onDelete = widget.onDelete;
    return ProjdocSheetFrame(
      title: widget.existing == null
          ? ContractorsCopy.paymentTitleNew
          : ContractorsCopy.paymentTitleEdit,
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
                label: ContractorsCopy.paymentLabel,
                controller: _label,
                required: true,
                validator: (t) =>
                    (t ?? '').trim().isEmpty ? ContractorsCopy.addWhat : null,
                hintText: ContractorsCopy.paymentLabelHint,
                onChanged: (_) => setState(() {}),
              ),
            ),
            gap,
            InvalidSaveTarget(
              slot: _amountSlot,
              child: AuroraTextField(
                label: ContractorsCopy.paymentAmount,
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
              label: ContractorsCopy.paymentDue,
              value: _due,
              onChanged: (d) => setState(() => _due = d),
              onClear: () => setState(() => _due = null),
              clearLabel: ContractorsCopy.clearDate,
            ),
            gap,
            ProjdocDateField(
              label: ContractorsCopy.paymentPaid,
              value: _paid,
              onChanged: (d) => setState(() => _paid = d),
              onClear: () => setState(() => _paid = null),
              clearLabel: ContractorsCopy.clearDate,
            ),
            gap,
            AuroraTextField(
              label: ContractorsCopy.paymentMethod,
              controller: _method,
              hintText: ContractorsCopy.paymentMethodHint,
            ),
            if (onDelete != null) ...[
              SizedBox(height: a.of(AuroraSpacing.space10)),
              Center(
                child: ProjdocTextAction(
                  label: ContractorsCopy.paymentDelete,
                  color: AuroraColors.coralDeep,
                  onTap: _busy ? null : () => _run(onDelete),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
