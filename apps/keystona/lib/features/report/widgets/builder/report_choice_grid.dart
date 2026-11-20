import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';

/// Lays choice cards out in rows of [columns] with equal heights per row.
/// At large text sizes it stacks to one column so words never break.
class ReportChoiceGrid extends StatelessWidget {
  const ReportChoiceGrid({
    super.key,
    required this.columns,
    required this.children,
    this.gap = AuroraSpacing.space3,
  });

  final int columns;
  final List<Widget> children;

  /// Spacing token between cards.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        AuroraReportBSizes.stackTextScale;
    final perRow = stacked ? 1 : columns;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += perRow) {
      final slice = children.sublist(
        i,
        i + perRow > children.length ? children.length : i + perRow,
      );
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: a.of(gap),
            children: [
              for (final c in slice) Expanded(child: c),
              for (var k = slice.length; k < perRow; k++)
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(gap),
      children: rows,
    );
  }
}
