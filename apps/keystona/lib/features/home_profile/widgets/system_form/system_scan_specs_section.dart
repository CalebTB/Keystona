import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_b.dart';
import '../../../../core/widgets/aurora/aurora_form_section.dart';
import '../../forms/system_form_controller.dart';
import '../../systems_copy.dart';
import 'scan_text_field.dart';

/// SPECIFICATIONS on the Add form, shown only when the label scan read fuel,
/// output or filter size. They save into `systems.specifications`; a field
/// wears the cobalt "from scan" edge until it is edited.
class SystemScanSpecsSection extends StatelessWidget {
  const SystemScanSpecsSection({super.key, required this.form});

  final SystemFormController form;

  @override
  Widget build(BuildContext context) {
    return AuroraFormSection(
      title: SystemsCopy.sectionSpecs,
      isOptional: true,
      children: [
        ScanTextField(
          label: SystemsCopy.fuel,
          controller: form.fuel,
          fromScan: form.fuelFromScan(),
          maxLength: AuroraHomeBSizes.fieldMaxLength,
        ),
        ScanTextField(
          label: SystemsCopy.output,
          controller: form.output,
          fromScan: form.outputFromScan(),
          maxLength: AuroraHomeBSizes.fieldMaxLength,
        ),
        ScanTextField(
          label: SystemsCopy.filter,
          controller: form.filter,
          fromScan: form.filterFromScan(),
          maxLength: AuroraHomeBSizes.fieldMaxLength,
        ),
      ],
    );
  }
}
