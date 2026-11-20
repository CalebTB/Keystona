import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_report_b.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_skeleton_card.dart';
import '../../../services/providers/service_providers.dart';
import '../../home_profile/models/home_profile_overview.dart';
import '../../home_profile/providers/home_profile_provider.dart';
import '../../home_profile/widgets/home_common/home_back_link.dart';
import '../../home_profile/widgets/home_common/home_page_frame.dart';
import '../models/report_config.dart';
import '../models/report_snapshot.dart';
import '../providers/report_builder_data.dart';
import '../providers/report_draft_provider.dart';
import '../providers/report_providers.dart';
import '../report_builder_copy.dart';
import '../services/report_presets.dart';
import '../widgets/builder/builder_section_label.dart';
import '../widgets/builder/report_builder_header.dart';
import '../widgets/builder/report_builder_skeleton.dart';
import '../widgets/builder/report_documents_picker.dart';
import '../widgets/builder/report_money_picker.dart';
import '../widgets/builder/report_preview_button.dart';
import '../widgets/builder/report_privacy_group.dart';
import '../widgets/builder/report_purpose_picker.dart';
import '../widgets/builder/report_record_card.dart';
import '../widgets/builder/report_sections_group.dart';
import '../widgets/projects/report_projects_sheet.dart';

/// Home History Report builder (kit ReportBuilder 6.12). Route
/// `AppRoutes.reportBuilder`; reached from the Home profile card and the
/// Settings Export card. The projects picker (6.15) is a sheet over it.
///
/// Builder -> preview contract: Preview does
/// `context.push(AppRoutes.reportPreview, extra: <ReportConfig>)`. The extra
/// is the draft exactly as chosen; the property comes from
/// `homeProfileProvider`. The draft also lives in
/// `reportDraftProvider(propertyId)` for as long as the builder is on the
/// stack, so the preview's "Edit" / "Change" just pop back to it.
///
/// [preselectProjectId] arrives as the route `extra` from a finished project's
/// share sheet; it is applied once when the draft is seeded. A free user is
/// sent to the Premium screen instead (publishing is a Premium action).
class ReportBuilderScreen extends ConsumerStatefulWidget {
  const ReportBuilderScreen({super.key, this.preselectProjectId});

  final String? preselectProjectId;

  @override
  ConsumerState<ReportBuilderScreen> createState() =>
      _ReportBuilderScreenState();
}

class _ReportBuilderScreenState extends ConsumerState<ReportBuilderScreen> {
  @override
  void initState() {
    super.initState();
    // Once, after the first frame; never from build().
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(isPremiumProvider)) return;
      context.pushReplacement(AppRoutes.settingsPremium);
    });
  }

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homeProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(homeProfileProvider);
    return overview.when(
      loading: () => _Frame(
        onBack: () => _back(context),
        child: const ReportBuilderSkeleton(),
      ),
      error: (error, _) => _Frame(
        onBack: () => _back(context),
        child: error is NoPropertyException
            ? EmptyState(
                icon: Icons.home_outlined,
                title: ReportBuilderCopy.noHomeTitle,
                subtitle: ReportBuilderCopy.noHomeBody,
                actionLabel: ReportBuilderCopy.noHomeAction,
                onAction: () => context.push(AppRoutes.onboardingProperty),
                accent: true,
              )
            : ErrorView(
                message: ReportBuilderCopy.loadError,
                onRetry: () => ref.invalidate(homeProfileProvider),
              ),
      ),
      data: (HomeProfileOverview data) => _Loaded(
        propertyId: data.property.id,
        address: data.property.addressLine1,
        preselectProjectId: widget.preselectProjectId,
        onBack: () => _back(context),
      ),
    );
  }
}

/// Back link over [child], in the scrolling frame.
class _Frame extends StatelessWidget {
  const _Frame({required this.onBack, required this.child, this.onRefresh});

  final VoidCallback onBack;
  final Widget child;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return HomePageFrame(
      onRefresh: onRefresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space8),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HomeBackLink(label: ReportBuilderCopy.back, onTap: onBack),
          ),
          child,
        ],
      ),
    );
  }
}

/// Waits for the property's active report (its config seeds the draft), then
/// shows the form. A failed lookup is not fatal: the form starts from the
/// preset.
class _Loaded extends ConsumerWidget {
  const _Loaded({
    required this.propertyId,
    required this.address,
    required this.onBack,
    this.preselectProjectId,
  });

  final String propertyId;
  final String address;
  final VoidCallback onBack;
  final String? preselectProjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeHomeReportProvider(propertyId));
    if (active.isLoading && !active.hasValue) {
      return _Frame(onBack: onBack, child: const ReportBuilderSkeleton());
    }
    final report = active.value;
    return _Form(
      propertyId: propertyId,
      address: address,
      onBack: onBack,
      preselectProjectId: preselectProjectId,
      initial: report == null
          ? null
          : report.snapshot?.config ?? ReportPresets.forPurpose(report.purpose),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({
    required this.propertyId,
    required this.address,
    required this.onBack,
    this.initial,
    this.preselectProjectId,
  });

  final String propertyId;
  final String address;
  final VoidCallback onBack;
  final ReportConfig? initial;
  final String? preselectProjectId;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  ReportDraft get _draft =>
      ref.read(reportDraftProvider(widget.propertyId).notifier);

  @override
  void initState() {
    super.initState();
    // Later results of the project list pick the default projects once.
    ref.listenManual(reportProjectChoicesProvider(widget.propertyId), (
      _,
      next,
    ) {
      final choices = next.value;
      if (choices != null) _draft.applyDefaultProjects(choices.defaultIds);
    });
    // The draft is written once, after the first frame, never from build().
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _draft.seed(
        widget.initial,
        preselectProjectId: widget.preselectProjectId,
      );
      final cached = ref
          .read(reportProjectChoicesProvider(widget.propertyId))
          .value;
      if (cached != null) _draft.applyDefaultProjects(cached.defaultIds);
    });
  }

  Future<void> _refresh() async {
    final id = widget.propertyId;
    ref.invalidate(reportRecordProvider(id));
    ref.invalidate(reportProjectChoicesProvider(id));
    await ref
        .read(reportRecordProvider(id).future)
        .catchError((_) => const ReportGlance());
  }

  void _chooseProjects(ReportConfig config) => ReportProjectsSheet.show(
    context,
    propertyId: widget.propertyId,
    initialIds: config.projectIds,
    includeInProgress: config.includeInProgress,
    onDone: (ids, inProgress) =>
        _draft.setProjects(ids, includeInProgress: inProgress),
  );

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final id = widget.propertyId;
    final config = ref.watch(reportDraftProvider(id));
    final record = ref.watch(reportRecordProvider(id));
    final choices = ref.watch(reportProjectChoicesProvider(id)).value;
    final finishedIds = {for (final p in choices?.finished ?? []) p.id};
    final picked = config.projectIds.where(finishedIds.contains).length;
    final pages = ReportPresets.pageCount(config);
    final glance = record.value;
    final suggestion = glance?.suggestion;
    return _Frame(
      onBack: widget.onBack,
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space8),
        children: [
          ReportBuilderHeader(address: widget.address),
          if (glance != null)
            ReportRecordCard(
              percent: glance.recordPercent,
              documented: glance.entriesDocumented,
              total: glance.entriesTotal,
              suggestion: suggestion == null
                  ? null
                  : ReportBuilderCopy.recordSuggestion(
                      suggestion.title,
                      suggestion.percentAfter,
                    ),
              onSuggestion: () => context.push(AppRoutes.documentsUpload),
            )
          else if (record.isLoading)
            LoadingSkeletonCard(height: a.of(AuroraReportBSizes.skelCard)),
          BuilderSection(
            label: ReportBuilderCopy.whoLabel,
            help: ReportBuilderCopy.whoHelp,
            child: ReportPurposePicker(
              selected: config.purpose,
              onSelect: _draft.setPurpose,
            ),
          ),
          BuilderSection(
            label: ReportBuilderCopy.sectionsLabel,
            trailing: ReportBuilderCopy.pages(
              ReportPresets.pageCount(
                config.copyWith(attachments: ReportAttachments.list),
              ),
            ),
            help: ReportPresets.linkAllowed(config)
                ? null
                : ReportBuilderCopy.emergencyNote,
            child: ReportSectionsGroup(
              config: config,
              logEntries: glance?.entriesTotal,
              improvementsSub: choices == null
                  ? ReportBuilderCopy.improvementsSubUnknown
                  : ReportBuilderCopy.improvementsSub(
                      picked,
                      finishedIds.length,
                    ),
              onToggle: _draft.setSection,
              onChooseProjects: () => _chooseProjects(config),
            ),
          ),
          BuilderSection(
            label: ReportBuilderCopy.moneyLabel,
            child: ReportMoneyPicker(
              selected: config.money,
              onSelect: _draft.setMoney,
            ),
          ),
          BuilderSection(
            label: ReportBuilderCopy.privacyLabel,
            child: ReportPrivacyGroup(
              privacy: config.privacy,
              onChanged: _draft.setPrivacy,
            ),
          ),
          BuilderSection(
            label: ReportBuilderCopy.documentsLabel,
            child: ReportDocumentsPicker(
              selected: config.attachments,
              onSelect: _draft.setAttachments,
            ),
          ),
          ReportPreviewButton(
            label: ReportBuilderCopy.preview(pages),
            onPressed: () =>
                context.push(AppRoutes.reportPreview, extra: config),
          ),
        ],
      ),
    );
  }
}
