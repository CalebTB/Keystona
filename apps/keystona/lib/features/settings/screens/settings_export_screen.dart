import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../models/account_summary.dart';
import '../models/data_export_request.dart';
import '../providers/account_repository_provider.dart';
import '../providers/export_providers.dart';
import '../services/export_formatters.dart';
import '../services/tasks_csv.dart';
import '../settings_copy.dart';
import '../widgets/export/export_header.dart';
import '../widgets/export/export_skeleton.dart';
import '../widgets/export/home_history_report_card.dart';
import '../widgets/export/more_exports_group.dart';
import '../widgets/export/report_stats_grid.dart';
import '../widgets/export/your_data_card.dart';

/// Export your home's record (kit SettingsExport): the Premium Home History
/// Report, the Premium document and task exports, and the free "Request a
/// copy" on any plan.
class SettingsExportScreen extends ConsumerStatefulWidget {
  const SettingsExportScreen({super.key});

  @override
  ConsumerState<SettingsExportScreen> createState() =>
      _SettingsExportScreenState();
}

class _SettingsExportScreenState extends ConsumerState<SettingsExportScreen> {
  MoreExport? _busyRow;
  bool _requesting = false;

  Future<void> _refresh() async {
    ref.invalidate(accountSummaryProvider);
    ref.invalidate(exportRequestsProvider);
    await ref
        .read(accountSummaryProvider.future)
        .catchError((_) => const AccountSummary());
  }

  void _openPremium() => context.push(AppRoutes.settingsPremium);

  void _onReport(bool premium) =>
      premium ? context.go(AppRoutes.reportBuilder) : _openPremium();

  Future<void> _request(ExportKind kind) async {
    final requests = ref.read(exportRequestsProvider.notifier);
    setState(() {
      _requesting = kind == ExportKind.full;
      _busyRow = kind == ExportKind.documents ? MoreExport.documents : null;
    });
    final outcome = await requests.request(kind);
    if (!mounted) return;
    setState(() {
      _requesting = false;
      _busyRow = null;
    });
    switch (outcome) {
      case ExportOutcome.requested:
        if (kind == ExportKind.documents) {
          SnackbarService.showSuccess(
            context,
            SettingsDataCopy.exportDocsRequested,
          );
        }
      case ExportOutcome.alreadyOpen:
        break; // The refreshed request shows as "Requested".
      case ExportOutcome.rateLimited:
        SnackbarService.showInfo(context, SettingsDataCopy.exportRateLimited);
      case ExportOutcome.failed:
        SnackbarService.showError(context, SettingsDataCopy.exportFailed);
    }
  }

  Future<void> _shareTasks() async {
    final source = ref.read(tasksCsvSourceProvider);
    final sharer = ref.read(tasksCsvSharerProvider);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _busyRow = MoreExport.tasks);
    try {
      final rows = await source.rows();
      if (!mounted) return;
      if (rows.isEmpty) {
        SnackbarService.showInfo(context, SettingsDataCopy.csvEmpty);
        return;
      }
      await sharer.share(
        fileName: SettingsDataCopy.csvFileName,
        content: TasksCsv.build(rows),
        origin: origin,
      );
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, SettingsDataCopy.csvFailed);
      }
    } finally {
      if (mounted) setState(() => _busyRow = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final summary = ref.watch(accountSummaryProvider);
    final premium = ref.watch(isPremiumProvider);
    final latest = ref.watch(exportRequestsProvider).value;

    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AuroraArchRefresh(onRefresh: _refresh),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadTop),
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadBottom),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: a.of(AuroraSpacing.space8),
                      children: [
                        ExportHeader(onBack: () => context.pop()),
                        if (summary.hasError && summary.value == null)
                          ErrorView(
                            message: SettingsDataCopy.exportLoadFailed,
                            onRetry: _refresh,
                          )
                        else
                          AuroraSkeletonSwitcher(
                            loading: summary.value == null,
                            skeleton: const ExportSkeleton(),
                            child: summary.value == null
                                ? const SizedBox.shrink()
                                : _Content(
                                    summary: summary.value!,
                                    premium: premium,
                                    latest: latest,
                                    requesting: _requesting,
                                    busyRow: _busyRow,
                                    onReport: () => _onReport(premium),
                                    onDocuments: premium
                                        ? () => _request(ExportKind.documents)
                                        : _openPremium,
                                    onTasks: premium
                                        ? _shareTasks
                                        : _openPremium,
                                    onRequest: () => _request(ExportKind.full),
                                  ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The three blocks under the header once the counts are in.
class _Content extends StatelessWidget {
  const _Content({
    required this.summary,
    required this.premium,
    required this.latest,
    required this.requesting,
    required this.busyRow,
    required this.onReport,
    required this.onDocuments,
    required this.onTasks,
    required this.onRequest,
  });

  final AccountSummary summary;
  final bool premium;
  final DataExportRequest? latest;
  final bool requesting;
  final MoreExport? busyRow;
  final VoidCallback onReport;
  final VoidCallback onDocuments;
  final VoidCallback onTasks;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final gap = context.aurora.of(AuroraSpacing.space8);
    final stats = <ReportStat>[
      (value: '${summary.itemsCount}', label: SettingsDataCopy.statSystems),
      (
        value: '${summary.taskCompletionsCount}',
        label: SettingsDataCopy.statMaintenance,
      ),
      (
        value: '${summary.projectsCount}',
        label: SettingsDataCopy.statProjects(
          ExportFormatters.compactMoney(summary.projectsActualSpent),
        ),
      ),
      (value: '${summary.documentsCount}', label: SettingsDataCopy.statDocs),
    ];
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        AuroraRevealItem(
          index: 0,
          child: HomeHistoryReportCard(
            stats: stats,
            isPremium: premium,
            onPressed: onReport,
          ),
        ),
        AuroraRevealItem(
          index: 1,
          child: _Section(
            label: SettingsCopy.exportMore,
            child: MoreExportsGroup(
              isPremium: premium,
              documentsMeta: SettingsDataCopy.exportAllDocsMeta(
                summary.documentsCount,
                ExportFormatters.bytes(summary.documentsBytes),
              ),
              tasksMeta: SettingsDataCopy.exportTasksMeta(
                summary.taskCompletionsCount,
              ),
              onDocuments: onDocuments,
              onTasks: onTasks,
              busy: busyRow,
            ),
          ),
        ),
        AuroraRevealItem(
          index: 2,
          child: YourDataCard(
            line: ExportFormatters.lineFor(latest, now),
            weekday: ExportFormatters.emailWeekday(latest?.requestedAt ?? now),
            busy: requesting,
            onRequest: onRequest,
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.aurora.of(AuroraSpacing.space3),
      children: [
        Text(label, style: _eyebrow),
        child,
      ],
    );
  }

  static TextStyle get _eyebrow => AuroraType.label;
}
