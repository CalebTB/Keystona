import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../project_documents_copy.dart';

/// One missing item in the card: what it is, a tracked note, its action.
class ProjdocMissingItem {
  const ProjdocMissingItem({
    required this.id,
    required this.title,
    required this.meta,
    required this.actionLabel,
    this.added = false,
  });

  final String id;
  final String title;
  final String meta;
  final String actionLabel;

  /// Paperwork was just added: the action reads "Added ✓" and the title is
  /// crossed out until the card reloads.
  final bool added;
}

/// The amber "MISSING · n" card: purchases without a receipt and contractors
/// without a contract. Collapsible; "ALL CAUGHT UP" when nothing is left.
class ProjdocMissingCard extends StatelessWidget {
  const ProjdocMissingCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.items,
    required this.open,
    required this.onToggle,
    required this.onAction,
  });

  final String eyebrow;
  final String title;
  final List<ProjdocMissingItem> items;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<ProjdocMissingItem> onAction;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.amber,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: Padding(
        padding: a.all(AuroraSpacing.space7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuroraPressable(
              onTap: onToggle,
              selected: open,
              semanticLabel: '$eyebrow, $title',
              enforceTouchTarget: true,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          eyebrow,
                          style: AuroraType.label.copyWith(
                            color: AuroraColors.amberDeep,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space2)),
                        Text(title, style: AuroraPeopleType.cardTitle),
                      ],
                    ),
                  ),
                  if (items.isNotEmpty)
                    Icon(
                      open ? Icons.expand_less : Icons.expand_more,
                      size: a.of(AuroraIconSizes.xl),
                      color: AuroraColors.amberDeep,
                    ),
                ],
              ),
            ),
            if (open)
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: AuroraBorders.hairline,
                    thickness: AuroraBorders.hairline,
                    color: AuroraColors.inkBorder,
                  ),
                _Row(item: items[i], onAction: () => onAction(items[i])),
              ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.item, required this.onAction});

  final ProjdocMissingItem item;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraPeopleSizes.missingRowMin),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space4)),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AuroraPeopleType.itemTitle.copyWith(
                        decoration: item.added
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.added
                            ? AuroraColors.inkPlaceholder
                            : AuroraColors.ink,
                      ),
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(item.meta, style: AuroraType.meta),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraPeopleSizes.actionGap)),
              AuroraPressable(
                onTap: item.added ? null : onAction,
                semanticLabel: item.actionLabel,
                enforceTouchTarget: true,
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: a.of(AuroraSizes.buttonHeightSm),
                    maxWidth:
                        box.maxWidth * AuroraPeopleSizes.actionMaxFraction,
                  ),
                  padding: a.symmetric(horizontal: AuroraSpacing.space5),
                  decoration: BoxDecoration(
                    borderRadius: AuroraRadius.full,
                    color: item.added ? AuroraColors.lime : null,
                    border: item.added
                        ? null
                        : Border.all(
                            color: AuroraColors.cobalt,
                            width: AuroraBorders.emphasis,
                          ),
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      item.added
                          ? ProjectDocumentsCopy.added
                          : item.actionLabel,
                      textAlign: TextAlign.center,
                      style: AuroraType.buttonSm.copyWith(
                        color: item.added
                            ? AuroraColors.limeDeep
                            : AuroraColors.cobalt,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
