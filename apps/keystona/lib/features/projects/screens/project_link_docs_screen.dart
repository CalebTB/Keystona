import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_resort_list.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../emergency/providers/online_status_provider.dart';
import '../actions/projdoc_add_flow.dart';
import '../models/project_document_link.dart';
import '../presenters/projdoc_format.dart';
import '../presenters/projdoc_icons.dart';
import '../project_documents_copy.dart';
import '../providers/project_documents_provider.dart';
import '../widgets/projdoc_group_card.dart';
import '../widgets/projdoc_link_row.dart';
import '../widgets/projdoc_online.dart';
import '../widgets/projdoc_scan_new_row.dart';
import '../widgets/projdoc_sheet_frame.dart';
import '../widgets/projdoc_skeleton.dart';
import '../../../core/widgets/aurora/aurora_glide_group.dart';

/// The chips of the Link documents list (they map to link types).
enum _LinkChip { all, receipt, permit, contract, warranty }

/// Link documents to a project (kit 5.23): pick existing documents, or scan
/// or upload something new through the Docs add flow (it is linked on save).
class ProjectLinkDocsScreen extends ConsumerStatefulWidget {
  const ProjectLinkDocsScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectLinkDocsScreen> createState() =>
      _ProjectLinkDocsScreenState();
}

class _ProjectLinkDocsScreenState extends ConsumerState<ProjectLinkDocsScreen> {
  final _search = TextEditingController();
  final Set<String> _selected = {};
  _LinkChip _chip = _LinkChip.all;
  bool _busy = false;
  SaveStatus _status = SaveStatus.idle;

  String get _pid => widget.projectId;

  /// What the header Done and the bottom CTA both show: the one save status.
  SaveStatus get _saveStatus => _status != SaveStatus.idle
      ? _status
      : (_busy ? SaveStatus.saving : SaveStatus.idle);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else if (_busy) {
      // Opened without a page below (a deep link): stay, ready for more.
      setState(() {
        _busy = false;
        _status = SaveStatus.idle;
      });
    }
  }

  List<ProjectDocumentCandidate> _visible(List<ProjectDocumentCandidate> all) {
    final q = _search.text.trim().toLowerCase();
    return [
      for (final d in all)
        if ((_chip == _LinkChip.all || _typeOf(d) == _chip) &&
            (q.isEmpty || d.name.toLowerCase().contains(q)))
          d,
    ];
  }

  static _LinkChip? _typeOf(ProjectDocumentCandidate d) =>
      switch (d.suggestedLinkType) {
        'receipt' => _LinkChip.receipt,
        'permit' => _LinkChip.permit,
        'contract' => _LinkChip.contract,
        'warranty' => _LinkChip.warranty,
        _ => null,
      };

  /// Links the picked documents through the save sequence (arch, "Saved",
  /// hold), then closes. Nothing picked: just closes.
  Future<void> _done(List<ProjectDocumentCandidate> all) async {
    final chosen = [
      for (final d in all)
        if (_selected.contains(d.id) && !d.alreadyLinked) d,
    ];
    if (chosen.isEmpty) return _close();
    if (!ProjdocOnline.ensure(
      context,
      ref,
      ProjectDocumentsCopy.needsConnection,
    )) {
      return;
    }
    final notifier = ref.read(projectDocumentsProvider(_pid).notifier);
    setState(() => _busy = true);
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          await notifier.linkAll([
            for (final d in chosen)
              (documentId: d.id, linkType: d.suggestedLinkType),
          ]);
          return SaveOutcome.saved;
        },
        onDone: () {
          SnackbarService.showSuccess(
            context,
            ProjectDocumentsCopy.linkedSnack(chosen.length),
          );
          _close();
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        SnackbarService.showError(context, ProjectDocumentsCopy.saveFailed);
      }
    }
  }

  Future<void> _scanNew() async {
    if (!ProjdocOnline.ensure(
      context,
      ref,
      ProjectDocumentsCopy.needsConnection,
    )) {
      return;
    }
    setState(() {
      _busy = true;
      _status = SaveStatus.idle;
    });
    try {
      final created = await ProjdocAddFlow.run(context, ref, _pid);
      if (created.isNotEmpty) {
        await ref.read(projectDocumentsProvider(_pid).notifier).linkAll([
          for (final d in created)
            (documentId: d.id, linkType: d.suggestedLinkType),
        ]);
        if (mounted) {
          SnackbarService.showSuccess(
            context,
            ProjectDocumentsCopy.newLinkedSnack(created.length),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, ProjectDocumentsCopy.saveFailed);
      }
    } finally {
      ref.invalidate(projdocCandidatesProvider(_pid));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(onlineStatusProvider);
    final async = ref.watch(projdocCandidatesProvider(_pid));
    final all = async.value;
    final count = all == null
        ? 0
        : all.where((d) => _selected.contains(d.id) && !d.alreadyLinked).length;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: ProjdocSheetFrame(
          title: ProjectDocumentsCopy.sheetTitle,
          cancelLabel: ProjectDocumentsCopy.cancel,
          onCancel: _close,
          saveLabel: ProjectDocumentsCopy.done,
          onSave: _busy || all == null ? null : () => _done(all),
          status: _saveStatus,
          onRefresh: () async {
            ref.invalidate(projdocCandidatesProvider(_pid));
            await ref.read(projdocCandidatesProvider(_pid).future);
          },
          child: _body(async, all, count),
        ),
      ),
    );
  }

  Widget _body(
    AsyncValue<List<ProjectDocumentCandidate>> async,
    List<ProjectDocumentCandidate>? all,
    int count,
  ) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjdocScanNewRow(onTap: _scanNew, busy: _busy),
        gap,
        AuroraTextField(
          label: ProjectDocumentsCopy.search,
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
        gap,
        _chips(),
        gap,
        if (async.hasError && all == null)
          ErrorView(
            message: ProjectDocumentsCopy.loadError,
            onRetry: () => ref.invalidate(projdocCandidatesProvider(_pid)),
          )
        else
          AuroraSkeletonSwitcher(
            loading: all == null,
            skeleton: const ProjdocSkeleton(),
            child: all == null
                ? const SizedBox.shrink()
                : AuroraRevealItem(index: 0, child: _list(all)),
          ),
        gap,
        SaveButton(
          label: count == 0
              ? ProjectDocumentsCopy.ctaNone
              : ProjectDocumentsCopy.cta(count),
          onPressed: count == 0 || _busy ? null : () => _done(all!),
          status: _saveStatus,
          expand: true,
          large: true,
        ),
      ],
    );
  }

  Widget _chips() {
    final a = context.aurora;
    const labels = {
      _LinkChip.all: ProjectDocumentsCopy.chipAll,
      _LinkChip.receipt: ProjectDocumentsCopy.chipReceipts,
      _LinkChip.permit: ProjectDocumentsCopy.chipPermits,
      _LinkChip.contract: ProjectDocumentsCopy.chipContracts,
      _LinkChip.warranty: ProjectDocumentsCopy.chipWarranties,
    };
    return AuroraGlideGroup<_LinkChip>(
      values: _LinkChip.values,
      selected: _chip,
      onChanged: (c) => setState(() => _chip = c),
      spacing: a.of(AuroraSpacing.space3),
      runSpacing: a.of(AuroraSpacing.space3),
      semanticLabelOf: (c) => labels[c]!,
      itemBuilder: (context, c, selected) =>
          FilterPillFace(label: labels[c]!, selected: selected),
    );
  }

  Widget _list(List<ProjectDocumentCandidate> all) {
    final shown = _visible(all);
    final shownIds = {for (final d in shown) d.id};
    final firstId = shown.isEmpty ? null : shown.first.id;
    // C9: every candidate stays in the tree, the search and chip decide which
    // show and the list re-sorts instead of rebuilding.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown.isEmpty)
          Text(
            all.isEmpty
                ? ProjectDocumentsCopy.noDocuments
                : ProjectDocumentsCopy.noMatch,
            style: AuroraType.body,
          ),
        if (shown.isNotEmpty)
          ProjdocGroupCard(
            children: [
              AuroraResortList<ProjectDocumentCandidate>(
                items: all,
                keyOf: (d) => d.id,
                isVisible: (d) => shownIds.contains(d.id),
                builder: (context, d) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (d.id != firstId)
                      const Divider(
                        height: AuroraBorders.hairline,
                        thickness: AuroraBorders.hairline,
                        color: AuroraColors.inkBorder,
                      ),
                    ProjdocLinkRow(
                      icon: ProjdocIcons.forLinkType(d.suggestedLinkType),
                      name: d.name,
                      meta: _meta(d),
                      checked: _selected.contains(d.id),
                      locked: d.alreadyLinked,
                      onTap: () => setState(() {
                        if (!_selected.add(d.id)) _selected.remove(d.id);
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  String _meta(ProjectDocumentCandidate d) {
    final type = d.typeName?.trim();
    return [
      (type == null || type.isEmpty
              ? DocumentLinkTypes.labelFor(d.suggestedLinkType)
              : type)
          .toUpperCase(),
      if (d.createdAt != null) ProjdocFormat.shortDate(d.createdAt!),
    ].join(' · ');
  }
}
