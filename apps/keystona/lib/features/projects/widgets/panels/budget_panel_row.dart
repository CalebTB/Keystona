import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_budget_summary.dart';
import '../../services/project_budget_service.dart';
import '../budget/budget_bar.dart';
import '../budget/budget_palette.dart';

/// One category in the ProjectDetail budget panel: name, bar and the money
/// ("$4,200 OF $7,000", "$1,620 OF $1,000 · $620 OVER", "… · $120 LEFT").
class BudgetPanelRow extends StatelessWidget {
  const BudgetPanelRow({super.key, required this.line, required this.onTap});

  final CategoryBudgetLine line;
  final VoidCallback onTap;

  BudgetTone get _tone => line.isContingency
      ? BudgetTone.none
      : ProjectBudgetService.toneFor(spent: line.spent, planned: line.planned);

  String get _figure {
    final planned = BudgetFormat.money(line.planned);
    if (line.isContingency) {
      return BudgetCopy.setAside(planned).toUpperCase();
    }
    final spent = BudgetFormat.money(line.spent);
    if (line.planned <= 0) return spent;
    return switch (_tone) {
      BudgetTone.over => BudgetCopy.panelOverFigure(
          spent, planned, BudgetFormat.money(line.overBy)),
      BudgetTone.watch => BudgetCopy.panelLeftFigure(
          spent, planned, BudgetFormat.money(line.left)),
      _ => BudgetCopy.panelOf(spent, planned),
    };
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final name = BudgetCategories.kitLabel(line.category);
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$name, $_figure',
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AuroraSizes.minTouch),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space3)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.rowTitle,
              ),
              SizedBox(height: a.of(AuroraSpacing.space2)),
              BudgetBar(fraction: line.fraction, tone: _tone),
              SizedBox(height: a.of(AuroraSpacing.space2)),
              Text(
                _figure,
                maxLines: 2,
                style: AuroraType.meta.copyWith(
                  color: BudgetPalette.text(_tone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
