import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../../core/widgets/upgrade_sheet.dart';
import '../../../../services/providers/service_providers.dart';
import '../../../report/models/report_config.dart';
import '../../../report/models/report_errors.dart';
import '../../../report/providers/report_providers.dart';
import '../../../report/services/report_link.dart';
import '../../project_share_copy.dart';
import '../../providers/project_share_providers.dart';
import 'project_share_args.dart';
import 'project_share_header.dart';
import 'project_share_link_row.dart';
import 'project_share_option_card.dart';
import 'project_share_report_note.dart';
import 'project_share_switches.dart';

enum _Way { page, pair, report }

/// The sheet's content and its actions. Selection and switches live here
/// (they belong to this sheet and die with it).
class ProjectShareBody extends ConsumerStatefulWidget {
  const ProjectShareBody({super.key, required this.args});

  final ProjectShareArgs args;

  @override
  ConsumerState<ProjectShareBody> createState() => _ProjectShareBodyState();
}

class _ProjectShareBodyState extends ConsumerState<ProjectShareBody> {
  _Way _way = _Way.page;
  bool _showCost = false;
  bool _showWho = true;
  bool _showNotes = false;
  bool _busy = false;
  bool _turnedOff = false;

  ProjectShareArgs get _args => widget.args;

  ProjectPageConfig get _config => ProjectPageConfig(
    showCost: _showCost,
    showContractors: _showWho,
    showNextTime: _showNotes,
  );

  String get _cta => switch (_way) {
    _Way.page => ProjectShareCopy.copyLink,
    _Way.pair => ProjectShareCopy.shareImage,
    _Way.report => ProjectShareCopy.openReport,
  };

  Rect? _origin() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _run() async {
    switch (_way) {
      case _Way.page:
        return _shareLink();
      case _Way.pair:
        return _sharePair();
      case _Way.report:
        return _openReport();
    }
  }

  Future<void> _shareLink() async {
    if (!(ref.read(isOnlineProvider).value ?? true)) {
      SnackbarService.showWarning(context, ProjectShareCopy.needsConnection);
      return;
    }
    if (!ref.read(isPremiumProvider)) {
      await UpgradeSheet.show(context, config: ProjectShareCopy.linkGate);
      return;
    }
    final service = ref.read(projectShareServiceProvider);
    final launcher = ref.read(projectShareLauncherProvider);
    final origin = _origin();
    setState(() => _busy = true);
    try {
      final row = await service.publishLink(
        projectId: _args.projectId,
        config: _config,
      );
      ref.invalidate(activeProjectReportProvider(_args.projectId));
      if (!mounted) return;
      setState(() => _turnedOff = false);
      await launcher.shareLink(
        ReportLink.linkFor(row.linkToken),
        origin: origin,
      );
      if (mounted) {
        SnackbarService.showSuccess(context, ProjectShareCopy.linkReady);
      }
    } on ReportPremiumRequiredException {
      if (mounted) {
        await UpgradeSheet.show(context, config: ProjectShareCopy.linkGate);
      }
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, ProjectShareCopy.linkFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sharePair() async {
    final before = _args.beforePath;
    final after = _args.afterPath;
    if (before == null || after == null) return;
    final sharer = ref.read(projectPairSharerProvider);
    final origin = _origin();
    setState(() => _busy = true);
    var shared = false;
    try {
      shared = await sharer.share(
        projectId: _args.projectId,
        beforePath: before,
        afterPath: after,
        origin: origin,
      );
    } catch (_) {
      // note: one message covers every failure
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!shared) {
      SnackbarService.showError(context, ProjectShareCopy.imageFailed);
    }
  }

  void _openReport() {
    // The router is read first; this sheet's context is gone after the pop.
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.go(AppRoutes.reportBuilder, extra: _args.projectId);
  }

  Future<void> _turnOff(String reportId) async {
    final repo = ref.read(reportRepositoryProvider);
    setState(() => _turnedOff = true);
    try {
      await repo.revoke(reportId);
      ref.invalidate(activeProjectReportProvider(_args.projectId));
      if (mounted) {
        SnackbarService.showInfo(context, ProjectShareCopy.turnedOff);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _turnedOff = false);
      SnackbarService.showError(context, ProjectShareCopy.turnOffFailed);
    }
  }

  List<ProjectShareSwitch> get _switches => [
    ProjectShareSwitch(
      title: ProjectShareCopy.costTitle,
      subtitle: ProjectShareCopy.costSubFor(_args.totalText),
      value: _showCost,
      onChanged: (v) => setState(() => _showCost = v),
    ),
    ProjectShareSwitch(
      title: ProjectShareCopy.whoTitle,
      subtitle: ProjectShareCopy.whoSub(_args.companies),
      value: _showWho,
      onChanged: (v) => setState(() => _showWho = v),
    ),
    ProjectShareSwitch(
      title: ProjectShareCopy.notesTitle,
      subtitle: _showNotes
          ? ProjectShareCopy.notesShown
          : ProjectShareCopy.notesHidden,
      value: _showNotes,
      onChanged: (v) => setState(() => _showNotes = v),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final active = ref.watch(activeProjectReportProvider(_args.projectId));
    final link = _turnedOff ? null : active.value;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final tight = SizedBox(height: a.of(AuroraSpacing.space3));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectShareHeader(
          name: _args.name,
          meta: _args.meta,
          thumbUrl: _args.thumbUrl,
        ),
        gap,
        ProjectShareOptionCard(
          title: ProjectShareCopy.pageTitle,
          subtitle: ProjectShareCopy.pageSub,
          selected: _way == _Way.page,
          onTap: () => setState(() => _way = _Way.page),
        ),
        tight,
        ProjectShareOptionCard(
          title: ProjectShareCopy.pairTitle,
          subtitle: _args.hasPair
              ? ProjectShareCopy.pairSub
              : ProjectShareCopy.pairDisabledSub,
          selected: _way == _Way.pair,
          onTap: _args.hasPair ? () => setState(() => _way = _Way.pair) : null,
        ),
        tight,
        ProjectShareOptionCard(
          title: ProjectShareCopy.reportTitle,
          subtitle: ProjectShareCopy.reportSub,
          selected: _way == _Way.report,
          onTap: () => setState(() => _way = _Way.report),
        ),
        gap,
        if (_way == _Way.page) ...[ProjectShareSwitches(rows: _switches), gap],
        if (_way == _Way.report) ...[const ProjectShareReportNote(), gap],
        if (_way == _Way.page && link != null) ...[
          ProjectShareLinkRow(onTurnOff: () => _turnOff(link.id)),
          tight,
        ],
        PrimaryButton(
          label: _cta,
          large: true,
          expand: true,
          loading: _busy,
          onPressed: _busy ? null : _run,
        ),
      ],
    );
  }
}
