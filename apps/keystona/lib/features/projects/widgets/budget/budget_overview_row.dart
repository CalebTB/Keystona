import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../models/project_budget_summary.dart';
import '../../services/project_budget_service.dart';
import 'budget_bar.dart';
import 'budget_palette.dart';

/// One category in the list: name (with an item count on big projects), bar,
/// the money, a chevron. [highlighted] draws the cobalt rule at the left.
class BudgetOverviewRow extends StatelessWidget {
  const BudgetOverviewRow({
    super.key,
    required this.line,
    required this.onTap,
    this.showCount = false,
    this.highlighted = false,
  });

  final CategoryBudgetLine line;
  final VoidCallback onTap;
  final bool showCount;
  final bool highlighted;

  BudgetTone get _tone => line.isContingency
      ? BudgetTone.none
      : ProjectBudgetService.toneFor(spent: line.spent, planned: line.planned);

  String get _figure {
    if (line.isContingency) {
      return BudgetCopy.setAside(BudgetFormat.money(line.planned));
    }
    if (line.spent == 0) {
      return line.planned > 0
          ? BudgetFormat.categoryFigure(line)
          : BudgetCopy.notStarted;
    }
    return line.planned > 0
        ? BudgetFormat.categoryFigure(line)
        : BudgetFormat.money(line.spent);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final name = BudgetCategories.kitLabel(line.category);
    final tone = _tone;
    final muted = line.spent == 0 && !line.isContingency;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$name, $_figure',
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: highlighted
              ? Border(
                  left: BorderSide(
                    color: AuroraColors.cobalt,
                    width: a.of(AuroraBudgetSizes.accentRule),
                  ),
                )
              : null,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraBudgetSizes.rowMinHeight),
          ),
          child: Padding(
            padding: a.symmetric(
              horizontal: AuroraSpacing.space6,
              vertical: AuroraSpacing.space4,
            ),
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                          TextSpan(
                            text: name,
                            children: [
                              if (showCount && line.itemCount > 0)
                                TextSpan(
                                  text:
                                      ' · ${BudgetCopy.items(line.itemCount)}',
                                  style: AuroraType.bodyLg.copyWith(
                                    color: AuroraColors.inkSecondary,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AuroraBudgetType.categoryName,
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space3)),
                        BudgetBar(fraction: line.fraction, tone: tone),
                      ],
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space5)),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
                    child: Text(
                      _figure,
                      maxLines: 2,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.number.copyWith(
                        color: muted
                            ? AuroraColors.inkPlaceholder
                            : BudgetPalette.text(tone),
                      ),
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Icon(
                    CupertinoIcons.chevron_forward,
                    size: a.of(AuroraBudgetSizes.rowChevron),
                    color: AuroraColors.inkCheckBorder,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
