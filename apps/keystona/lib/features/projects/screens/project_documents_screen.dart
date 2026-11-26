import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_resort_list.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../emergency/providers/online_status_provider.dart';
import '../actions/projdoc_add_flow.dart';
import '../actions/projdoc_missing_actions.dart';
import '../models/project_budget_item.dart';
import '../models/project_document_link.dart';
import '../presenters/projdoc_format.dart';
import '../presenters/projdoc_icons.dart';
import '../presenters/projdoc_presenter.dart';
import '../project_documents_copy.dart';
import '../project_people_routes.dart';
import '../providers/project_documents_provider.dart';
import '../providers/projdoc_lookup_provider.dart';
import '../widgets/projdoc_doc_row.dart';
import '../widgets/projdoc_header.dart';
import '../widgets/projdoc_list_parts.dart';
import '../widgets/projdoc_missing_card.dart';
import '../widgets/projdoc_online.dart';
import '../widgets/projdoc_outline_pill.dart';
import '../widgets/projdoc_page.dart';
import '../widgets/projdoc_skeleton.dart';
import '../widgets/projdoc_top_bar.dart';

/// Documents tied to one project (kit 5.20): what is missing, filter chips
/// with counts, permits and contracts, and receipts with the purchase behind
/// each. "Link" opens the Link documents screen.
class ProjectDocumentsScreen extends ConsumerStatefulWidget {
  const ProjectDocumentsScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectDocumentsScreen> createState() =>
      _ProjectDocumentsScreenState();
}

class _ProjectDocumentsScreenState
    extends ConsumerState<ProjectDocumentsScreen> {
  ProjdocFilter _filter = ProjdocFilter.all;
  bool _missingOpen = true;

  /// Missing rows added during this visit (shown as "Added ✓" until reload).
  final Set<String> _added = {};

  /// Documents linked during this visit (the lime "NEW" word).
  final Set<String> _newDocIds = {};

  String get _pid => widget.projectId;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ProjectPeopleRoutes.project(_pid));
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(projdocBudgetItemsProvider(_pid));
    ref.invalidate(projdocMissingProvider(_pid));
    _added.clear();
    await ref.read(projectDocumentsProvider(_pid).notifier).refresh();
  }

  Future<void> _link() async {
    if (!ProjdocOnline.ensure(
      context,
      ref,
      ProjectDocumentsCopy.needsConnection,
    )) {
      return;
    }
    await context.push(ProjectPeopleRoutes.linkDocuments(_pid));
    ref.invalidate(projdocMissingProvider(_pid));
    ref.invalidate(projdocBudgetItemsProvider(_pid));
  }

  Future<void> _addFor(MissingPaperwork m) async {
    if (!ProjdocOnline.ensure(
      context,
      ref,
      ProjectDocumentsCopy.needsConnection,
    )) {
      return;
    }
    try {
      final created = await ProjdocAddFlow.run(context, ref, _pid);
      if (created.isEmpty || !mounted) return;
      await ProjdocMissingActions.attach(ref, _pid, m, created.first.id);
      if (!mounted) return;
      setState(() {
        _added.add(ProjdocPresenter.missingKey(m));
        _newDocIds.add(created.first.id);
      });
      ref.invalidate(projectDocumentsProvider(_pid));
      ref.invalidate(projdocBudgetItemsProvider(_pid));
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, ProjectDocumentsCopy.saveFailed);
      }
    }
  }

  Future<void> _rowActions(ProjectDocumentLink link) async {
    final choice = await AuroraSheet.actionSheet(
      context,
      title: link.documentName,
      cancelLabel: ProjectDocumentsCopy.cancel,
      actions: const [
        AuroraSheetAction(label: ProjectDocumentsCopy.openDocument),
        AuroraSheetAction(label: ProjectDocumentsCopy.changeType),
        AuroraSheetAction(
          label: ProjectDocumentsCopy.unlink,
          destructive: true,
        ),
      ],
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 0:
        context.push(ProjectPeopleRoutes.document(link.documentId));
      case 1:
        await _changeType(link);
      default:
        await _unlink(link);
    }
  }

  Future<void> _changeType(ProjectDocumentLink link) async {
    if (!ProjdocOnline.ensure(
      context,
      ref,
      ProjectDocumentsCopy.needsConnection,
    )) {
      return;
    }
    final types = [
      for (final t in DocumentLinkTypes.all)
        if (t.value != link.linkType) t,
    ];
    final index = await AuroraSheet.actionSheet(
      context,
      title: ProjectDocumentsCopy.changeType,
      cancelLabel: ProjectDocumentsCopy.cancel,
      actions: [for (final t in types) AuroraSheetAction(label: t.label)],
    );
    if (index == null || !mounted) return;
    try {
      await ref
          .read(projectDocumentsProvider(_pid).notifier)
          .changeType(link.id, types[index].value);
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, ProjectDocumentsCopy.saveFailed);
      }
    }
  }

  Future<void> _unlink(ProjectDocumentLink link) async {
    if (!ProjdocOnline.ensure(
      context,
      ref,
      ProjectDocumentsCopy.needsConnection,
    )) {
      return;
    }
    final notifier = ref.read(projectDocumentsProvider(_pid).notifier);
    try {
      final removed = await notifier.unlink(link.id);
      if (!mounted) return;
      SnackbarService.showUndo(
        context,
        message: ProjectDocumentsCopy.unlinkedSnack(removed.documentName),
        onUndo: () => notifier.restore(removed),
      );
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, ProjectDocumentsCopy.saveFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(onlineStatusProvider);
    final project = ref.watch(projdocProjectProvider(_pid)).value;
    final async = ref.watch(projectDocumentsProvider(_pid));
    final links = async.value;
    final a = context.aurora;
    return ProjdocPage(
      onRefresh: _refresh,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProjdocTopBar(
              backLabel: project?.name ?? '',
              onBack: _back,
              trailing: ProjdocOutlinePill(
                label: ProjectDocumentsCopy.link,
                icon: Icons.link,
                onTap: _link,
              ),
            ),
            SizedBox(height: a.of(AuroraSpacing.space3)),
            ProjdocHeader(
              eyebrow: project?.name ?? '',
              title: ProjectDocumentsCopy.title,
              meta: links == null
                  ? null
                  : ProjectDocumentsCopy.meta(
                      links.length,
                      ProjdocPresenter.count(links, ProjdocFilter.receipt),
                      ProjdocPresenter.count(links, ProjdocFilter.permit),
                      ProjdocPresenter.count(links, ProjdocFilter.contract),
                    ),
            ),
          ],
        ),
        if (links != null) const ProjdocCaption(),
        ..._body(async, links),
      ],
    );
  }

  List<Widget> _body(
    AsyncValue<List<ProjectDocumentLink>> async,
    List<ProjectDocumentLink>? links,
  ) {
    if (async.hasError && links == null) {
      return [
        ErrorView(
          message: ProjectDocumentsCopy.loadError,
          onRetry: () =>
              ref.read(projectDocumentsProvider(_pid).notifier).refresh(),
        ),
      ];
    }
    return [
      AuroraSkeletonSwitcher(
        loading: links == null,
        skeleton: const ProjdocSkeleton(),
        child: links == null ? const SizedBox.shrink() : _loaded(links),
      ),
    ];
  }

  Widget _loaded(List<ProjectDocumentLink> links) {
    final gap = SizedBox(
      height: context.aurora.of(AuroraPeopleSizes.sectionGap),
    );
    final items =
        ref.watch(projdocBudgetItemsProvider(_pid)).value ??
        const <ProjectBudgetItem>[];
    final missing =
        ref.watch(projdocMissingProvider(_pid)).value ??
        const <MissingPaperwork>[];
    final shown = ProjdocPresenter.matching(links, _filter);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing.isNotEmpty) ...[
          AuroraRevealItem(index: 0, child: _missingCard(missing, items)),
          gap,
        ],
        AuroraRevealItem(
          index: 1,
          child: links.isEmpty
              ? EmptyState(
                  icon: Icons.folder_open_outlined,
                  title: ProjectDocumentsCopy.emptyTitle,
                  subtitle: ProjectDocumentsCopy.emptyBody,
                  actionLabel: ProjectDocumentsCopy.emptyAction,
                  onAction: _link,
                )
              : _filtersAndGroups(links, shown, items),
        ),
      ],
    );
  }

  Widget _missingCard(
    List<MissingPaperwork> missing,
    List<ProjectBudgetItem> items,
  ) {
    final byId = {for (final i in items) i.id: i};
    final left = [
      for (final m in missing)
        if (!_added.contains(ProjdocPresenter.missingKey(m))) m,
    ];
    final receipts = left.where((m) => m.kind == 'receipt').length;
    return ProjdocMissingCard(
      eyebrow: left.isEmpty
          ? ProjectDocumentsCopy.allCaughtUp
          : ProjectDocumentsCopy.missingEyebrow(left.length),
      title: left.isEmpty
          ? ProjectDocumentsCopy.allCaughtUpTitle
          : ProjectDocumentsCopy.missingTitle(
              receipts,
              left.any((m) => m.kind == 'contract'),
            ),
      open: _missingOpen,
      onToggle: () => setState(() => _missingOpen = !_missingOpen),
      items: [
        for (final m in missing)
          ProjdocMissingItem(
            id: ProjdocPresenter.missingKey(m),
            title: m.title,
            meta: ProjdocPresenter.missingMeta(m, byId[m.itemId]),
            actionLabel: m.kind == 'contract'
                ? ProjectDocumentsCopy.addContract
                : ProjectDocumentsCopy.addReceipt,
            added: _added.contains(ProjdocPresenter.missingKey(m)),
          ),
      ],
      onAction: (item) => _addFor(
        missing.firstWhere((m) => ProjdocPresenter.missingKey(m) == item.id),
      ),
    );
  }

  /// The filter chips and the groups below them, one block so the groups'
  /// own top gap is the only space between them (C9: a re-sort moves rows
  /// inside this block instead of rebuilding it).
  Widget _filtersAndGroups(
    List<ProjectDocumentLink> links,
    List<ProjectDocumentLink> shown,
    List<ProjectBudgetItem> items,
  ) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjdocFilterBar(
          links: links,
          selected: _filter,
          onChanged: (f) => setState(() => _filter = f),
        ),
        if (shown.isEmpty) ...[
          SizedBox(height: a.of(AuroraPeopleSizes.sectionGap)),
          Text(ProjectDocumentsCopy.filterEmpty, style: AuroraType.body),
        ] else
          _groups(links, shown, items),
      ],
    );
  }

  /// Every group and row stays in the tree; the filter decides which show
  /// and [AuroraResortList] moves the rest into their new slots.
  Widget _groups(
    List<ProjectDocumentLink> links,
    List<ProjectDocumentLink> shown,
    List<ProjectBudgetItem> items,
  ) {
    final a = context.aurora;
    final byReceipt = ProjdocPresenter.itemsByReceipt(items);
    final cover = ProjdocPresenter.coverage(items);
    final shownIds = {for (final l in shown) l.id};
    final specs = [
      ProjdocGroupSpec(
        'paperwork',
        ProjectDocumentsCopy.groupPermitsContracts,
        null,
        ProjdocPresenter.paperwork(links),
        false,
      ),
      ProjdocGroupSpec(
        'receipts',
        ProjectDocumentsCopy.groupReceipts,
        items.isEmpty
            ? null
            : ProjectDocumentsCopy.spentOf(
                ProjdocFormat.money(cover.covered),
                ProjdocFormat.money(cover.spent),
              ),
        ProjdocPresenter.receipts(links),
        true,
      ),
      ProjdocGroupSpec(
        'other',
        ProjectDocumentsCopy.groupOther,
        null,
        ProjdocPresenter.others(links),
        false,
      ),
    ];
    return AuroraResortList<ProjdocGroupSpec>(
      items: specs,
      keyOf: (g) => g.id,
      isVisible: (g) => g.rows.any((l) => shownIds.contains(l.id)),
      builder: (context, g) {
        final showing = [
          for (final l in g.rows)
            if (shownIds.contains(l.id)) l,
        ];
        return Padding(
          padding: EdgeInsets.only(top: a.of(AuroraPeopleSizes.sectionGap)),
          child: ProjdocGroupSection(
            label:
                '${g.label} · ${showing.isEmpty ? g.rows.length : showing.length}',
            trailing: g.trailing,
            rows: g.rows,
            shownIds: shownIds,
            firstShownId: showing.isEmpty ? null : showing.first.id,
            byReceipt: g.receipts ? byReceipt : const {},
            rowBuilder: _row,
          ),
        );
      },
    );
  }

  Widget _row(ProjectDocumentLink l, ProjectBudgetItem? item) {
    final isNew = _newDocIds.contains(l.documentId);
    final isReceipt = l.linkType == 'receipt';
    final tag = isNew
        ? ProjdocTag.isNew
        : (isReceipt && item != null
              ? (item.isPaid ? ProjdocTag.paid : ProjdocTag.notPaid)
              : ProjdocTag.none);
    return ProjdocDocRow(
      icon: ProjdocIcons.forLinkType(l.linkType),
      name: l.documentName,
      meta: isReceipt
          ? ProjdocPresenter.receiptMeta(l, item)
          : ProjdocPresenter.paperworkMeta(l),
      amount: item == null ? null : ProjdocFormat.money(item.amount),
      tag: tag,
      tagLabel: switch (tag) {
        ProjdocTag.isNew => ProjectDocumentsCopy.tagNew,
        ProjdocTag.paid => ProjectDocumentsCopy.tagPaid,
        ProjdocTag.notPaid => ProjectDocumentsCopy.notPaidYet,
        ProjdocTag.none => null,
      },
      onTap: () => _rowActions(l),
    );
  }
}
