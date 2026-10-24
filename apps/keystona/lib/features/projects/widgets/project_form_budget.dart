import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../projects_copy.dart';
import 'project_choice_chips.dart';
import 'project_section_label.dart';

/// BUDGET: the total and the cushion chips, with the help line under them.
class ProjectFormBudget extends StatelessWidget {
  const ProjectFormBudget({
    super.key,
    required this.controller,
    required this.cushion,
    required this.cushionHelp,
    required this.onTotalChanged,
    required this.onCushion,
    this.showCushion = true,
    this.error,
  });

  final TextEditingController controller;
  final int cushion;
  final String cushionHelp;
  final ValueChanged<String> onTotalChanged;
  final ValueChanged<int> onCushion;

  /// Hidden when editing (the cushion is set once, at creation).
  final bool showCushion;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final total = AuroraTextField(
      label: ProjectsCopy.totalLabel,
      controller: controller,
      hintText: ProjectsCopy.totalHint,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onTotalChanged,
      helperText: error ?? (showCushion ? cushionHelp : null),
    );
    final chips = ProjectChoiceChips<int>(
      label: ProjectsCopy.cushionLabel,
      options: ProjectsCopy.cushions,
      selected: cushion,
      onChanged: onCushion,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(ProjectsCopy.budgetEyebrow),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (showCushion) ...[
          total,
          SizedBox(height: a.of(AuroraSpacing.space5)),
          chips,
        ] else
          total,
      ],
    );
  }
}
