import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../emergency/models/emergency_contact.dart';
import '../../emergency/providers/online_status_provider.dart';
import '../../emergency/widgets/contact_form_sheet.dart';
import '../contractors_copy.dart';
import '../models/project_contractor.dart';
import '../models/project_phase.dart';
import '../presenters/contractor_presenter.dart';
import '../presenters/projdoc_format.dart';
import '../project_people_routes.dart';
import '../providers/project_contractors_provider.dart';
import '../providers/projdoc_lookup_provider.dart';
import '../widgets/contractor_edit_sheet.dart';
import '../widgets/contractor_picker_sheet.dart';
import '../widgets/contractor_rating_card.dart';
import '../widgets/contractor_row.dart';
import '../widgets/contractor_skeleton.dart';
import '../widgets/projdoc_group_card.dart';
import '../widgets/projdoc_header.dart';
import '../widgets/projdoc_online.dart';
import '../widgets/projdoc_outline_pill.dart';
import '../widgets/projdoc_page.dart';
import '../widgets/projdoc_top_bar.dart';

/// The contractors on one project (kit 5.17): who is on the job, what each
/// was paid, a rating prompt once their phase is done, and "+ Add" from the
/// shared contact pool.
class ProjectContractorsScreen extends ConsumerStatefulWidget {
  const ProjectContractorsScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectContractorsScreen> createState() =>
      _ProjectContractorsScreenState();
}

class _ProjectContractorsScreenState
    extends ConsumerState<ProjectContractorsScreen> {
  /// The contractor rated during this visit, so its card stays to change it.
  String? _ratedId;

  /// The contractor just linked: the row grows in and flashes lime (B4).
  String? _newId;

  /// The contractor just linked while its details sheet is open. Its row is
  /// held back so it can grow in (and flash) once the sheet has closed,
  /// instead of animating unseen underneath it.
  String? _pendingId;

  String get _pid => widget.projectId;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ProjectPeopleRoutes.project(_pid));
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(projdocPhasesProvider(_pid));
    ref.invalidate(contractorContactPoolProvider);
    await ref.read(projectContractorsProvider(_pid).notifier).refresh();
  }

  Future<void> _add(ContractorsData data) async {
    if (!ProjdocOnline.ensure(context, ref, ContractorsCopy.needsConnection)) {
      return;
    }
    List<EmergencyContact> pool;
    try {
      pool = await ref.read(contractorContactPoolProvider.future);
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, ContractorsCopy.pickLoadError);
      }
      return;
    }
    if (!mounted) return;
    final pick = await ContractorPickerSheet.show(
      context,
      contacts: pool,
      linkedContactIds: {for (final c in data.contractors) c.contactId},
    );
    if (pick == null || !mounted) return;
    var contactId = pick.contactId;
    if (pick.createNew) contactId = await showAddContactSheet(context);
    if (contactId == null || !mounted) return;
    await _link(contactId);
  }

  Future<void> _link(String contactId) async {
    final notifier = ref.read(projectContractorsProvider(_pid).notifier);
    try {
      final created = await notifier.link(contactId);
      if (!mounted) return;
      setState(() => _pendingId = created.id);
      SnackbarService.showSuccess(
        context,
        ContractorsCopy.linkedSnack(ContractorPresenter.title(created)),
      );
      final phases =
          ref.read(projdocPhasesProvider(_pid)).value ?? const <ProjectPhase>[];
      await ContractorEditSheet.show(
        context,
        contractor: created,
        phases: phases,
        onSave: (values) async {
          try {
            await notifier.edit(created.id, values);
            return true;
          } catch (_) {
            if (mounted) {
              SnackbarService.showError(context, ContractorsCopy.saveFailed);
            }
            return false;
          }
        },
      );
      if (!mounted) return;
      setState(() {
        _newId = created.id;
        _pendingId = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _pendingId = null);
      SnackbarService.showError(context, ContractorsCopy.saveFailed);
    }
  }

  Future<void> _rate(ProjectContractor c, int stars) async {
    if (!ProjdocOnline.ensure(context, ref, ContractorsCopy.needsConnection)) {
      return;
    }
    setState(() => _ratedId = c.id);
    try {
      await ref
          .read(projectContractorsProvider(_pid).notifier)
          .setRating(c.id, stars);
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, ContractorsCopy.saveFailed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watched so the provider has read connectivity before a write handler
    // reads it.
    ref.watch(onlineStatusProvider);
    final project = ref.watch(projdocProjectProvider(_pid)).value;
    final async = ref.watch(projectContractorsProvider(_pid));
    final phases =
        ref.watch(projdocPhasesProvider(_pid)).value ?? const <ProjectPhase>[];
    final pool =
        ref.watch(contractorContactPoolProvider).value ??
        const <EmergencyContact>[];
    final data = async.value;
    final a = context.aurora;

    final totals = data == null
        ? null
        : ContractorPresenter.totals(data.contractors, data.payments);
    return ProjdocPage(
      onRefresh: _refresh,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProjdocTopBar(
              backLabel: project?.name ?? '',
              onBack: _back,
              trailing: data == null
                  ? null
                  : ProjdocOutlinePill(
                      label: ContractorsCopy.add,
                      onTap: () => _add(data),
                    ),
            ),
            SizedBox(height: a.of(AuroraSpacing.space3)),
            ProjdocHeader(
              eyebrow: project?.name ?? '',
              title: ContractorsCopy.title,
              meta: data == null || data.contractors.isEmpty
                  ? null
                  : ContractorsCopy.summary(
                      data.contractors.length,
                      ProjdocFormat.money(totals!.contracted),
                      ProjdocFormat.money(totals.paid),
                    ),
            ),
          ],
        ),
        ..._body(async, data, phases, pool),
      ],
    );
  }

  List<Widget> _body(
    AsyncValue<ContractorsData> async,
    ContractorsData? data,
    List<ProjectPhase> phases,
    List<EmergencyContact> pool,
  ) {
    if (async.hasError && data == null) {
      return [
        ErrorView(
          message: ContractorsCopy.loadError,
          onRetry: () =>
              ref.read(projectContractorsProvider(_pid).notifier).refresh(),
        ),
      ];
    }
    return [
      AuroraSkeletonSwitcher(
        loading: data == null,
        skeleton: const ContractorSkeleton(),
        child: data == null
            ? const SizedBox.shrink()
            : _loaded(data, phases, pool),
      ),
    ];
  }

  Widget _loaded(
    ContractorsData data,
    List<ProjectPhase> phases,
    List<EmergencyContact> pool,
  ) {
    final gap = SizedBox(
      height: context.aurora.of(AuroraPeopleSizes.sectionGap),
    );
    if (data.contractors.isEmpty) {
      return AuroraRevealItem(
        index: 0,
        child: EmptyState(
          icon: Icons.engineering_outlined,
          title: ContractorsCopy.emptyTitle,
          subtitle: ContractorsCopy.emptyBody,
          actionLabel: ContractorsCopy.emptyAction,
          onAction: () => _add(data),
        ),
      );
    }
    final pinned = {
      for (final c in pool)
        if (c.isFavorite) c.id,
    };
    final prompt = ContractorPresenter.ratingPrompt(
      data.contractors,
      phases,
      keep: _ratedId,
    );
    final shown = [
      for (final c in data.contractors)
        if (c.id != _pendingId) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown.isNotEmpty)
          AuroraRevealItem(
            index: 0,
            child: ProjdocGroupCard(
              children: [
                for (final c in shown)
                  AuroraRowEnterOnce(
                    key: ValueKey(c.id),
                    active: c.id == _newId,
                    child: _row(c, data, phases, pinned.contains(c.contactId)),
                  ),
              ],
            ),
          ),
        if (prompt != null) ...[gap, _prompt(prompt, phases)],
        gap,
        AuroraRevealItem(
          index: 1,
          child: Text(
            ContractorsCopy.sharedListNote,
            style: AuroraType.meta.copyWith(color: AuroraColors.inkSecondary),
          ),
        ),
      ],
    );
  }

  Widget _row(
    ProjectContractor c,
    ContractorsData data,
    List<ProjectPhase> phases,
    bool pinned,
  ) {
    final money = ContractorPresenter.money(c, data.payments);
    final phase = ContractorPresenter.phaseOf(c, phases);
    final person = ContractorPresenter.person(c);
    final first = phase?.name ?? c.role;
    final second =
        person ?? (pinned ? ContractorsCopy.pinnedInEmergency : null);
    final status = ContractorPresenter.isDone(c, phases)
        ? ContractorStatus.done
        : ContractorPresenter.onSiteToday(c, phases, DateTime.now())
        ? ContractorStatus.onSite
        : ContractorStatus.none;
    String? text;
    if (money.hasTotal) {
      text = money.paidInFull
          ? ContractorsCopy.paidInFull(ProjdocFormat.money(money.total))
          : ContractorsCopy.paidOf(
              ProjdocFormat.money(money.paid),
              ProjdocFormat.money(money.total),
            );
    } else if (money.paid > 0) {
      text = ContractorsCopy.paidOnly(ProjdocFormat.money(money.paid));
    }
    return ContractorRow(
      initials: ContractorPresenter.initials(c),
      pinned: pinned,
      title: ContractorPresenter.title(c),
      meta: [?first, ?second].join(' · '),
      status: status,
      moneyText: text,
      fraction: money.fraction,
      paidInFull: money.paidInFull,
      onTap: () => context.push(ProjectPeopleRoutes.contractor(_pid, c.id)),
    );
  }

  Widget _prompt(ProjectContractor c, List<ProjectPhase> phases) {
    final phase = ContractorPresenter.phaseOf(c, phases);
    final name = ContractorPresenter.title(c);
    final wrapped = phase == null
        ? null
        : (phase.actualEndDate ?? phase.plannedEndDate);
    return ContractorRatingCard(
      question: phase == null
          ? ContractorsCopy.rateQuestionPlain(name)
          : ContractorsCopy.rateQuestion(name, phase.name.toLowerCase()),
      rating: c.rating,
      note: c.rating == null
          ? ContractorsCopy.rateNoteBefore(
              wrapped == null ? null : ProjdocFormat.shortDate(wrapped),
            )
          : ContractorsCopy.rateNoteAfter(c.rating!),
      onRate: (stars) => _rate(c, stars),
    );
  }
}
