import 'package:flutter/material.dart';

import '../../models/report_config.dart';
import '../../report_builder_copy.dart';
import 'report_choice_card.dart';
import 'report_choice_grid.dart';

/// "Who it's for": four radio cards in a 2x2 grid.
class ReportPurposePicker extends StatelessWidget {
  const ReportPurposePicker({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ReportPurpose selected;
  final ValueChanged<ReportPurpose> onSelect;

  @override
  Widget build(BuildContext context) {
    return ReportChoiceGrid(
      columns: 2,
      children: [
        for (final entry in ReportBuilderCopy.purposes.entries)
          ReportChoiceCard(
            key: ValueKey(entry.key),
            title: entry.value.$1,
            sub: entry.value.$2,
            selected: entry.key == selected,
            onTap: () => onSelect(entry.key),
          ),
      ],
    );
  }
}
