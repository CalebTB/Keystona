import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../insurance_copy.dart';
import '../../services/insurance_form_controller.dart';
import 'insurance_chip_group.dart';
import 'insurance_field_pair.dart';
import 'insurance_pdf_field.dart';
import 'insurance_scan_block.dart';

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
  });

  final InsuranceFormController controller;
  final bool showScan;
  final VoidCallback onScan;
  final VoidCallback onPickPdf;

  /// Below the last field (the Delete button when editing).
  final Widget? footer;

  static String? _amountError(String? v) =>
      v == null || v.trim().isEmpty || InsuranceFormController.parseAmount(v) != null
          ? null
          : InsuranceCopy.amountInvalid;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final c = controller;
    final gap = SizedBox(height: a.of(AuroraInsurance.formGap));
    return Form(
      autovalidateMode: AutovalidateMode.onUserInteraction,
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
            AuroraTextField(
              label: InsuranceCopy.company,
              required: true,
              controller: c.carrier,
              hintText: InsuranceCopy.companyHint,
              keyboardType: TextInputType.text,
            ),
            gap,
            AuroraTextField(
              label: InsuranceCopy.policyNumber,
              required: true,
              controller: c.policyNumber,
              hintText: InsuranceCopy.policyNumberHint,
              keyboardType: TextInputType.text,
            ),
            gap,
            InsuranceFieldPair(
              first: AuroraTextField(
                label: InsuranceCopy.coverage,
                controller: c.coverage,
                hintText: InsuranceCopy.dollarHint,
                keyboardType: TextInputType.number,
                validator: _amountError,
              ),
              second: AuroraTextField(
                label: InsuranceCopy.deductible,
                controller: c.deductible,
                hintText: InsuranceCopy.dollarHint,
                keyboardType: TextInputType.number,
                validator: _amountError,
              ),
            ),
            gap,
            InsuranceFieldPair(
              first: AuroraTextField(
                label: InsuranceCopy.premium,
                controller: c.premium,
                hintText: InsuranceCopy.dollarHint,
                keyboardType: TextInputType.number,
                validator: _amountError,
              ),
              second: InsuranceChipGroup<String>(
                label: InsuranceCopy.paidLabel,
                options: const [
                  (value: InsuranceFormController.yearly, label: InsuranceCopy.yearly),
                  (value: InsuranceFormController.monthly, label: InsuranceCopy.monthly),
                ],
                selected: c.frequency,
                onSelected: c.setFrequency,
              ),
            ),
            gap,
            AuroraTextField(
              label: InsuranceCopy.renewsOn,
              required: true,
              controller: c.renews,
              hintText: InsuranceCopy.renewsHint,
              keyboardType: TextInputType.datetime,
              helperText: c.renewsInvalid
                  ? InsuranceCopy.helpBadDate
                  : InsuranceCopy.helpReminder(
                      c.renewsEmpty ? null : c.reminderDays,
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
