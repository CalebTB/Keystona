import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_glide_group.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_resort_list.dart';
import '../models/project_budget_item.dart';
import '../models/project_document_link.dart';
import '../presenters/projdoc_presenter.dart';
import '../project_documents_copy.dart';
import 'projdoc_group_card.dart';
import 'projdoc_section_label.dart';

/// The caption under the header, with its link to the Docs tab.
class ProjdocCaption extends StatelessWidget {
  const ProjdocCaption({super.key});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AuroraType.bodyLg.copyWith(color: AuroraColors.inkSecondary),
        children: [
          const TextSpan(text: '${ProjectDocumentsCopy.caption} '),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: AuroraPressable(
              onTap: () => context.go(AppRoutes.documents),
              semanticLabel: ProjectDocumentsCopy.captionLink,
              enforceTouchTarget: true,
              child: Text(
                ProjectDocumentsCopy.captionLink,
                style: AuroraType.bodyLg.copyWith(
                  color: AuroraColors.cobalt,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const TextSpan(text: ' ${ProjectDocumentsCopy.captionEnd}'),
        ],
      ),
    );
  }
}

/// One group card of the list: its rows are all of its documents, the filter
/// decides which show.
class ProjdocGroupSpec {
  const ProjdocGroupSpec(
    this.id,
    this.label,
    this.trailing,
    this.rows,
    this.receipts,
  );

  final String id;
  final String label;
  final String? trailing;
  final List<ProjectDocumentLink> rows;

  /// Rows carry the purchase behind each receipt.
  final bool receipts;
}

/// The All / Receipts / Permits / Contracts filter chips with their counts.
class ProjdocFilterBar extends StatelessWidget {
  const ProjdocFilterBar({
    super.key,
    required this.links,
    required this.selected,
    required this.onChanged,
  });

  final List<ProjectDocumentLink> links;
  final ProjdocFilter selected;
  final ValueChanged<ProjdocFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    const labels = {
      ProjdocFilter.all: ProjectDocumentsCopy.filterAll,
      ProjdocFilter.receipt: ProjectDocumentsCopy.filterReceipts,
      ProjdocFilter.permit: ProjectDocumentsCopy.filterPermits,
      ProjdocFilter.contract: ProjectDocumentsCopy.filterContracts,
    };
    return AuroraGlideGroup<ProjdocFilter>(
      values: ProjdocFilter.values,
      selected: selected,
      onChanged: onChanged,
      spacing: a.of(AuroraSpacing.space3),
      runSpacing: a.of(AuroraSpacing.space3),
      semanticLabelOf: (f) =>
          '${labels[f]!}, ${ProjdocPresenter.count(links, f)}',
      itemBuilder: (context, f, selected) => FilterPillFace(
        label: labels[f]!,
        count: ProjdocPresenter.count(links, f),
        selected: selected,
      ),
    );
  }
}

/// One group card of the list: its label and rows. Every row stays in the
/// tree; [shownIds] decides which show (C9).
class ProjdocGroupSection extends StatelessWidget {
  const ProjdocGroupSection({
    super.key,
    required this.label,
    required this.trailing,
    required this.rows,
    required this.shownIds,
    required this.firstShownId,
    required this.byReceipt,
    required this.rowBuilder,
  });

  final String label;
  final String? trailing;
  final List<ProjectDocumentLink> rows;
  final Set<String> shownIds;
  final String? firstShownId;
  final Map<String, ProjectBudgetItem> byReceipt;
  final Widget Function(ProjectDocumentLink link, ProjectBudgetItem? item)
  rowBuilder;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjdocSectionLabel(
          label,
          trailing: trailing == null
              ? null
              : Text(trailing!.toUpperCase(), style: AuroraType.meta),
        ),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        ProjdocGroupCard(
          children: [
            AuroraResortList<ProjectDocumentLink>(
              items: rows,
              keyOf: (l) => l.id,
              isVisible: (l) => shownIds.contains(l.id),
              builder: (context, l) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (l.id != firstShownId)
                    const Divider(
                      height: AuroraBorders.hairline,
                      thickness: AuroraBorders.hairline,
                      color: AuroraColors.inkBorder,
                    ),
                  rowBuilder(l, byReceipt[l.documentId]),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
