import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../emergency/models/emergency_contact.dart';
import '../../emergency/presenters/contact_presenter.dart';
import '../../emergency/providers/online_status_provider.dart';
import '../actions/contractor_contact_actions.dart';
import '../contractors_copy.dart';
import '../models/project_contractor.dart';
import '../presenters/note_presenter.dart';
import '../models/project_phase.dart';
import '../presenters/contractor_presenter.dart';
import '../project_people_routes.dart';
import '../providers/project_contractors_provider.dart';
import '../providers/project_documents_provider.dart';
import '../providers/project_journal_provider.dart';
import '../providers/projdoc_lookup_provider.dart';
import '../widgets/contractor_action_row.dart';
import '../widgets/contractor_edit_sheet.dart';
import '../widgets/contractor_hero.dart';
import '../widgets/contractor_key_value_card.dart';
import '../widgets/contractor_note_tile.dart';
import '../widgets/contractor_paperwork_card.dart';
import '../widgets/contractor_project_section.dart';
import '../widgets/contractor_rating_card.dart';
import '../widgets/contractor_section.dart';
import '../widgets/contractor_skeleton.dart';
import '../widgets/projdoc_online.dart';
import '../widgets/projdoc_page.dart';
import '../widgets/projdoc_text_action.dart';
import '../widgets/projdoc_top_bar.dart';
import '../../../core/theme/aurora_motion.dart';

/// One contractor on one project (kit 5.18): contact actions, what was paid
/// and what is still due, site info, notes that mention them, paperwork,
/// their contact card and "Remove from this project".
class ContractorDetailScreen extends ConsumerStatefulWidget {
  const ContractorDetailScreen({
    super.key,
    required this.projectId,
    required this.contractorId,
  });

  final String projectId;
  final String contractorId;

  @override
  ConsumerState<ContractorDetailScreen> createState() =>
      _ContractorDetailScreenState();
}

class _ContractorDetailScreenState
    extends ConsumerState<ContractorDetailScreen> {
  /// True from a remove until the screen pops, so "not found" never flashes.
  bool _leaving = false;

  String get _pid => widget.projectId;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ProjectPeopleRoutes.contractors(_pid));
    }
  }

  ProjectContractorsNotifier get _notifier =>
      ref.read(projectContractorsProvider(_pid).notifier);

  bool _online() =>
      ProjdocOnline.ensure(context, ref, ContractorsCopy.needsConnection);

  void _failed() {
    if (mounted) SnackbarService.showError(context, ContractorsCopy.saveFailed);
  }

  Future<void> _refresh() async {
    ref.invalidate(projdocPhasesProvider(_pid));
    ref.invalidate(projectJournalProvider(_pid));
    await _notifier.refresh();
  }

  Future<void> _edit(ProjectContractor c) async {
    if (!_online()) return;
    final phases =
        ref.read(projdocPhasesProvider(_pid)).value ?? const <ProjectPhase>[];
    await ContractorEditSheet.show(
      context,
      contractor: c,
      phases: phases,
      onSave: (values) async {
        try {
          await _notifier.edit(c.id, values);
          return true;
        } catch (_) {
          _failed();
          return false;
        }
      },
    );
  }

  Future<void> _rate(ProjectContractor c, int stars) async {
    if (!_online()) return;
    try {
      await _notifier.setRating(c.id, stars);
    } catch (_) {
      _failed();
    }
  }

  Future<void> _remove(ProjectContractor c) async {
    if (!_online()) return;
    // The container outlives this screen, so Undo still works after the pop.
    final container = ProviderScope.containerOf(context);
    try {
      final removed = await _notifier.remove(c.id);
      if (!mounted) return;
      setState(() => _leaving = true);
      SnackbarService.showUndo(
        context,
        message: ContractorsCopy.removedSnack(ContractorPresenter.title(c)),
        duration: AuroraMotion.undoDelete,
        onUndo: () => container
            .read(projectContractorsProvider(_pid).notifier)
            .restore(removed),
      );
      _back();
    } catch (_) {
      _failed();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(onlineStatusProvider);
    final project = ref.watch(projdocProjectProvider(_pid)).value;
    final async = ref.watch(projectContractorsProvider(_pid));
    final phases =
        ref.watch(projdocPhasesProvider(_pid)).value ?? const <ProjectPhase>[];
    final pool =
        ref.watch(contractorContactPoolProvider).value ??
        const <EmergencyContact>[];
    final data = async.value;
    final contractor = data?.contractor(widget.contractorId);
    final a = context.aurora;

    return ProjdocPage(
      onRefresh: _refresh,
      children: [
        ProjdocTopBar(
          backLabel: ContractorsCopy.back,
          onBack: _back,
          trailing: contractor == null
              ? null
              : ProjdocTextAction(
                  label: ContractorsCopy.edit,
                  onTap: () => _edit(contractor),
                ),
        ),
        if (_leaving)
          SizedBox(height: a.of(AuroraSpacing.space3))
        else if (async.hasError && data == null)
          ErrorView(
            message: ContractorsCopy.loadError,
            onRetry: _notifier.refresh,
          )
        else
          AuroraSkeletonSwitcher(
            loading: data == null,
            skeleton: const ContractorSkeleton(),
            child: data == null
                ? const SizedBox.shrink()
                : contractor == null
                ? const ErrorView(
                    title: ContractorsCopy.notFoundTitle,
                    message: ContractorsCopy.notFoundBody,
                  )
                : _stack(
                    _content(project?.name, contractor, data, phases, pool),
                  ),
          ),
      ],
    );
  }

  /// The blocks of the loaded page, with the page's gap and the C10 reveal.
  Widget _stack(List<Widget> blocks) {
    final gap = SizedBox(
      height: context.aurora.of(AuroraPeopleSizes.sectionGap),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) gap,
          AuroraRevealItem(index: i, child: blocks[i]),
        ],
      ],
    );
  }

  List<Widget> _content(
    String? projectName,
    ProjectContractor c,
    ContractorsData data,
    List<ProjectPhase> phases,
    List<EmergencyContact> pool,
  ) {
    EmergencyContact? contact;
    for (final p in pool) {
      if (p.id == c.contactId) contact = p;
    }
    final title = ContractorPresenter.title(c);
    final phone = c.contactPhone?.trim() ?? '';
    final email = c.contactEmail?.trim() ?? '';
    final notes = ref.watch(projectJournalProvider(_pid)).value ?? const [];
    final links = ref.watch(projectDocumentsProvider(_pid)).value ?? const [];
    final alsoDid =
        ref.watch(contractorAlsoDidProvider(_pid, c.contactId)).value ??
        const <String>[];
    final payments = ContractorPresenter.paymentsOf(c, data.payments);
    final hasContract =
        c.linkedDocumentId != null ||
        links.any(
          (l) => l.linkType == 'contract' && l.contactId == c.contactId,
        );

    final site = [
      if (_has(c.siteDays))
        ContractorKeyValue(ContractorsCopy.days, c.siteDays!),
      if (_has(c.siteHours))
        ContractorKeyValue(ContractorsCopy.hours, c.siteHours!),
      if (_has(c.siteNotes))
        ContractorKeyValue(ContractorsCopy.siteNotes, c.siteNotes!),
    ];
    final mine = [
      for (final n in notes)
        if (n.contactId == c.contactId) n,
    ];
    final contactRows = [
      if (phone.isNotEmpty)
        ContractorKeyValue(
          ContractorsCopy.phone,
          ContactPresenter.formatPhone(phone),
        ),
      if (email.isNotEmpty)
        ContractorKeyValue(ContractorsCopy.emailLabel, email),
      if (_has(c.foundVia))
        ContractorKeyValue(ContractorsCopy.foundThem, c.foundVia!),
      if (alsoDid.isNotEmpty)
        ContractorKeyValue(ContractorsCopy.alsoDid, alsoDid.join('\n')),
    ];
    return [
      ContractorHero(
        initials: ContractorPresenter.initials(c),
        pinned: contact?.isFavorite ?? false,
        title: title,
        trade: contact == null
            ? null
            : ContactPresenter.categoryShort(contact.category),
        person: ContractorPresenter.person(c),
        onSite: ContractorPresenter.onSiteToday(c, phases, DateTime.now()),
        done: ContractorPresenter.isDone(c, phases),
      ),
      ContractorActionRow(
        onCall: phone.isEmpty
            ? null
            : () => ContractorContactActions.call(phone),
        onText: phone.isEmpty
            ? null
            : () => ContractorContactActions.text(phone),
        onEmail: email.isEmpty
            ? null
            : () => ContractorContactActions.email(email),
      ),
      ContractorProjectSection(
        projectId: _pid,
        contractor: c,
        phases: phases,
        payments: payments,
        money: ContractorPresenter.money(c, data.payments),
      ),
      if (site.isNotEmpty)
        ContractorSection(
          label: ContractorsCopy.whenTheyreHere,
          child: ContractorKeyValueCard(rows: site),
        ),
      if (mine.isNotEmpty)
        ContractorSection(
          label: ContractorsCopy.inYourNotes(mine.length),
          trailing: ProjdocTextAction(
            label: ContractorsCopy.allNotes,
            onTap: () => context.push(ProjectPeopleRoutes.notes(_pid)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final n in mine.take(AuroraPeopleSizes.detailNotes))
                Padding(
                  padding: EdgeInsets.only(
                    bottom: context.aurora.of(AuroraSpacing.space4),
                  ),
                  child: ContractorNoteTile(
                    label: NotePresenter.tileLabel(n),
                    title: NotePresenter.displayTitle(n),
                    body: NotePresenter.bodyUnderTitle(n),
                    accent: NotePresenter.accentFor(n.noteKind),
                  ),
                ),
            ],
          ),
        ),
      ContractorSection(
        label: ContractorsCopy.paperwork,
        child: ContractorPaperworkCard(
          contractor: c,
          hasContract: hasContract,
          onEdit: () => _edit(c),
          onContract: () {
            final id = c.linkedDocumentId;
            if (id != null) context.push(ProjectPeopleRoutes.document(id));
          },
          onDocuments: () => context.push(ProjectPeopleRoutes.documents(_pid)),
        ),
      ),
      ContractorRatingCard(
        question: ContractorsCopy.rateQuestionPlain(title),
        rating: c.rating,
        note: c.rating == null
            ? ContractorsCopy.rateNoteBefore(null)
            : ContractorsCopy.rateNoteAfter(c.rating!),
        onRate: (stars) => _rate(c, stars),
      ),
      if (contactRows.isNotEmpty)
        ContractorSection(
          label: ContractorsCopy.contact,
          child: ContractorKeyValueCard(rows: contactRows),
        ),
      Center(
        child: ProjdocTextAction(
          label: ContractorsCopy.remove,
          color: AuroraColors.coralDeep,
          onTap: () => _remove(c),
        ),
      ),
    ];
  }

  static bool _has(String? value) => value != null && value.trim().isNotEmpty;
}
