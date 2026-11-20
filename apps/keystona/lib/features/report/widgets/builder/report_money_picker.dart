import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_spacing.dart';
import '../../models/report_config.dart';
import '../../report_builder_copy.dart';
import 'report_choice_card.dart';
import 'report_choice_grid.dart';

/// "Money": three radio cards side by side.
class ReportMoneyPicker extends StatelessWidget {
  const ReportMoneyPicker({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ReportMoney selected;
  final ValueChanged<ReportMoney> onSelect;

  @override
  Widget build(BuildContext context) {
    return ReportChoiceGrid(
      columns: 3,
      gap: AuroraSpacing.space2,
      children: [
        for (final entry in ReportBuilderCopy.money.entries)
          ReportChoiceCard(
            key: ValueKey(entry.key),
            title: entry.value.$1,
            sub: entry.value.$2,
            monoSub: true,
            selected: entry.key == selected,
            onTap: () => onSelect(entry.key),
          ),
      ],
    );
  }
}
