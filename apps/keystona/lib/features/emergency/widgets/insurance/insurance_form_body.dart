import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/widgets/aurora/aurora_shake.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../insurance_copy.dart';
import '../../services/insurance_form_controller.dart';
import 'insurance_chip_group.dart';
import 'insurance_field_pair.dart';
import 'insurance_pdf_field.dart';
import 'insurance_scan_block.dart';

/// The fields that can be invalid, in screen order.
enum InsuranceField {
  carrier,
  policyNumber,
  renews,
  coverage,
  deductible,
  premium,
}

/// Shake controllers and scroll keys for the invalid-able fields (A6). Owned
/// by the screen's `State`; call [dispose] there.
class InsuranceFieldRefs {
  final Map<InsuranceField, AuroraShakeController> _shakes = {
    for (final f in InsuranceField.values) f: AuroraShakeController(),
  };
  final Map<InsuranceField, GlobalKey> _keys = {
    for (final f in InsuranceField.values) f: GlobalKey(),
  };

  Widget wrap(InsuranceField f, Widget child) =>
      AuroraShake(key: _keys[f], controller: _shakes[f]!, child: child);

  void shake(InsuranceField f) => _shakes[f]!.shake();

  BuildContext? contextOf(InsuranceField f) => _keys[f]!.currentContext;

  void dispose() {
    for (final c in _shakes.values) {
      c.dispose();
    }
  }

  /// The first invalid field of [c] in screen order, or null.
  static InsuranceField? firstInvalid(InsuranceFormController c) {
    for (final f in InsuranceField.values) {
      if (errorFor(c, f) != null) return f;
    }
    return null;
  }

  /// The one-line help for [f] when invalid, else null.
  static String? errorFor(InsuranceFormController c, InsuranceField f) {
    String? amount(TextEditingController t) =>
        t.text.trim().isEmpty ||
            InsuranceFormController.parseAmount(t.text) != null
        ? null
        : InsuranceCopy.amountInvalid;
    return switch (f) {
      InsuranceField.carrier =>
        c.carrier.text.trim().isEmpty ? InsuranceCopy.companyMissing : null,
      InsuranceField.policyNumber =>
        c.policyNumber.text.trim().isEmpty
            ? InsuranceCopy.policyNumberMissing
            : null,
      InsuranceField.renews =>
        c.renewalDate != null
            ? null
            : (c.renewsEmpty
                  ? InsuranceCopy.renewsMissing
                  : InsuranceCopy.helpBadDate),
      InsuranceField.coverage => amount(c.coverage),
      InsuranceField.deductible => amount(c.deductible),
      InsuranceField.premium => amount(c.premium),
    };
  }
}

/// The fields of the AddInsurance sheet, in kit order. State lives in
/// [controller]; this only lays it out.
class InsuranceFormBody extends StatelessWidget {
  const InsuranceFormBody({
    super.key,
    required this.controller,
    required this.showScan,
    required this.onScan,
    required this.onPickPdf,
    this.footer,
    this.formKey,
    this.autovalidate = false,
    this.refs,
  });

  final InsuranceFormController controller;
  final bool showScan;
  final VoidCallback onScan;
  final VoidCallback onPickPdf;

  /// Lets the screen run the validators when Save is tapped.
  final GlobalKey<FormState>? formKey;

  /// True once Save has been tapped: fields re-check as they are edited.
  final bool autovalidate;
  final InsuranceFieldRefs? refs;

  /// Below the last field (the Delete button when editing).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final c = controller;
    final gap = SizedBox(height: a.of(AuroraInsurance.formGap));
    Widget wrap(InsuranceField f, Widget child) =>
        refs == null ? child : refs!.wrap(f, child);
    String? check(InsuranceField f) => InsuranceFieldRefs.errorFor(c, f);
    return Form(
      key: formKey,
      autovalidateMode: autovalidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showScan) ...[InsuranceScanBlock(onTap: onScan), gap],
            InsuranceChipGroup<String>(
              label: InsuranceCopy.kindLabel,
              options: [
                for (final k in InsuranceCopy.kinds)
                  (value: k.value, label: k.label),
              ],
              selected: c.kind,
              onSelected: c.setKind,
            ),
            gap,
            wrap(
              InsuranceField.carrier,
              AuroraTextField(
                label: InsuranceCopy.company,
                required: true,
                controller: c.carrier,
                hintText: InsuranceCopy.companyHint,
                keyboardType: TextInputType.text,
                validator: (_) => check(InsuranceField.carrier),
              ),
            ),
            gap,
            wrap(
              InsuranceField.policyNumber,
              AuroraTextField(
                label: InsuranceCopy.policyNumber,
                required: true,
                controller: c.policyNumber,
                hintText: InsuranceCopy.policyNumberHint,
                keyboardType: TextInputType.text,
                validator: (_) => check(InsuranceField.policyNumber),
              ),
            ),
            gap,
            InsuranceFieldPair(
              first: wrap(
                InsuranceField.coverage,
                AuroraTextField(
                  label: InsuranceCopy.coverage,
                  controller: c.coverage,
                  hintText: InsuranceCopy.dollarHint,
                  keyboardType: TextInputType.number,
                  validator: (_) => check(InsuranceField.coverage),
                ),
              ),
              second: wrap(
                InsuranceField.deductible,
                AuroraTextField(
                  label: InsuranceCopy.deductible,
                  controller: c.deductible,
                  hintText: InsuranceCopy.dollarHint,
                  keyboardType: TextInputType.number,
                  validator: (_) => check(InsuranceField.deductible),
                ),
              ),
            ),
            gap,
            InsuranceFieldPair(
              first: wrap(
                InsuranceField.premium,
                AuroraTextField(
                  label: InsuranceCopy.premium,
                  controller: c.premium,
                  hintText: InsuranceCopy.dollarHint,
                  keyboardType: TextInputType.number,
                  validator: (_) => check(InsuranceField.premium),
                ),
              ),
              second: InsuranceChipGroup<String>(
                label: InsuranceCopy.paidLabel,
                options: const [
                  (
                    value: InsuranceFormController.yearly,
                    label: InsuranceCopy.yearly,
                  ),
                  (
                    value: InsuranceFormController.monthly,
                    label: InsuranceCopy.monthly,
                  ),
                ],
                selected: c.frequency,
                onSelected: c.setFrequency,
              ),
            ),
            gap,
            wrap(
              InsuranceField.renews,
              AuroraTextField(
                label: InsuranceCopy.renewsOn,
                required: true,
                controller: c.renews,
                hintText: InsuranceCopy.renewsHint,
                keyboardType: TextInputType.datetime,
                validator: (_) => check(InsuranceField.renews),
                helperText: c.renewsInvalid
                    ? InsuranceCopy.helpBadDate
                    : InsuranceCopy.helpReminder(
                        c.renewsEmpty ? null : c.reminderDays,
                      ),
              ),
            ),
            gap,
            AuroraTextField(
              label: InsuranceCopy.claimsPhone,
              controller: c.claims,
              hintText: InsuranceCopy.claimsHint,
              keyboardType: TextInputType.phone,
            ),
            gap,
            InsuranceFieldPair(
              first: AuroraTextField(
                label: InsuranceCopy.agent,
                controller: c.agent,
                hintText: InsuranceCopy.optional,
                keyboardType: TextInputType.name,
              ),
              second: AuroraTextField(
                label: InsuranceCopy.agentPhone,
                controller: c.agentPhone,
                hintText: InsuranceCopy.optional,
                keyboardType: TextInputType.phone,
              ),
            ),
            gap,
            InsuranceChipGroup<int>(
              label: InsuranceCopy.remindLabel,
              options: [
                for (final d in AuroraInsurance.reminderDays)
                  (value: d, label: InsuranceCopy.reminderLabel(d)),
              ],
              selected: c.reminderDays,
              onSelected: c.setReminder,
            ),
            gap,
            InsurancePdfField(
              name: c.linkedDocumentName,
              linked: c.linkedDocumentId != null,
              onPick: onPickPdf,
              onClear: () => c.setDocument(null, null),
            ),
            if (footer != null) ...[gap, footer!],
          ],
        ),
      ),
    );
  }
}
