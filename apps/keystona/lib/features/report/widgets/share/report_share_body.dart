import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_report_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../models/home_report.dart';
import '../../models/report_config.dart';
import '../../providers/report_preview_provider.dart';
import '../../providers/report_share_controller.dart';
import '../../providers/report_share_state.dart';
import '../../report_share_copy.dart';
import '../../services/pdf/report_pages/report_format.dart';
import '../../services/report_link.dart';
import '../../services/report_presets.dart';
import '../../services/report_share_errors.dart';
import 'share_link_panel.dart';
import 'share_pdf_panel.dart';
import 'share_qr_panel.dart';
import 'share_way_card.dart';

/// Content of the Share sheet: the three ways, the panel of the chosen way,
/// the call to action and the id line.
class ReportShareBody extends ConsumerWidget {
  const ReportShareBody({
    super.key,
    required this.propertyId,
    required this.config,
  });

  final String propertyId;
  final ReportConfig config;

  /// Runs [action]; a failure becomes a snackbar, never a crash.
  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Object catch (e) {
      if (context.mounted) {
        SnackbarService.showError(context, ReportShareErrors.message(e));
      }
    }
  }

  Rect? _origin(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _pickClosing(
    BuildContext context,
    ReportShareController controller,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: ReportShareCopy.pickClosingHelp,
      initialDate: now.add(AuroraReportC.defaultExpiry),
      firstDate: now,
      lastDate: DateTime(
        now.year + AuroraReportC.closingPickerYears,
        now.month,
        now.day,
      ),
    );
    if (picked == null || !context.mounted) return;
    await _run(
      context,
      () => controller.setExpiry(ReportExpiry.closing, closingDate: picked),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final provider = reportShareControllerProvider(propertyId, config);
    final controller = ref.read(provider.notifier);
    final async = ref.watch(provider);
    final preview = ref.watch(reportPreviewProvider(propertyId, config)).value;
    final s = async.value;
    if (s == null) {
      return Padding(
        padding: a.all(AuroraSpacing.space7),
        child: const LoadingSkeletonCard(height: AuroraReportC.qrView),
      );
    }
    final linkOk = ReportPresets.linkAllowed(config);
    final report = s.report;
    final link = report == null ? null : ReportLink.linkFor(report.linkToken);
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final now = DateTime.now();

    final pdfMeta = preview == null
        ? null
        : ReportShareCopy.pdfMeta(
            preview.pages,
            ReportFormat.fileSize(preview.pdf.length),
          );

    return SingleChildScrollView(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space7,
        vertical: AuroraSpacing.space7,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShareWayCard(
            icon: Icons.link_rounded,
            title: ReportShareCopy.wayLinkTitle,
            sub: ReportShareCopy.wayLinkSub,
            selected: s.way == ShareWay.link,
            onTap: linkOk ? () => controller.selectWay(ShareWay.link) : null,
          ),
          SizedBox(height: a.of(AuroraReportC.optionGap)),
          ShareWayCard(
            icon: Icons.description_outlined,
            title: ReportShareCopy.wayPdfTitle,
            sub: ReportShareCopy.wayPdfSub,
            selected: s.way == ShareWay.pdf,
            onTap: () => controller.selectWay(ShareWay.pdf),
          ),
          SizedBox(height: a.of(AuroraReportC.optionGap)),
          ShareWayCard(
            icon: Icons.qr_code_2_rounded,
            title: ReportShareCopy.wayQrTitle,
            sub: ReportShareCopy.wayQrSub,
            selected: s.way == ShareWay.qr,
            onTap: linkOk ? () => controller.selectWay(ShareWay.qr) : null,
          ),
          if (!linkOk) ...[
            SizedBox(height: a.of(AuroraSpacing.space4)),
            Text(ReportShareCopy.emergencyNoLink, style: AuroraType.helper),
          ],
          gap,
          switch (s.way) {
            ShareWay.link => ShareLinkPanel(
              report: report,
              mode: s.mode,
              expiry: s.expiry,
              frozenDate: ReportFormat.dayLabel(report?.snapshotBuiltAt ?? now),
              now: now,
              onCopy: () => _run(context, () async {
                await controller.copyLink();
                if (context.mounted) {
                  SnackbarService.showSuccess(
                    context,
                    ReportShareCopy.linkCopied,
                  );
                }
              }),
              onMode: (m) => _run(context, () => controller.setMode(m)),
              onExpiry: (e) => e == ReportExpiry.closing
                  ? _pickClosing(context, controller)
                  : _run(context, () => controller.setExpiry(e)),
              onTurnOff: () => _run(context, () async {
                await controller.turnOff();
                if (context.mounted) {
                  SnackbarService.showInfo(context, ReportShareCopy.linkOff);
                }
              }),
            ),
            ShareWay.pdf => SharePdfPanel(
              fileName: ReportFormat.fileName(
                preview?.snapshot.property.street,
              ),
              meta: pdfMeta,
            ),
            ShareWay.qr => ShareQrPanel(
              link: link,
              onSave: () => _run(
                context,
                () => controller.shareQr(origin: _origin(context)),
              ),
              onPrint: () => _run(context, controller.printSign),
            ),
          },
          gap,
          PrimaryButton(
            label: switch (s.way) {
              ShareWay.link => ReportShareCopy.ctaLink,
              ShareWay.pdf => ReportShareCopy.ctaPdf,
              ShareWay.qr => ReportShareCopy.ctaQr,
            },
            expand: true,
            large: true,
            loading: s.busy,
            onPressed: switch (s.way) {
              ShareWay.pdf =>
                preview == null
                    ? null
                    : () => _run(
                        context,
                        () => controller.sharePdf(origin: _origin(context)),
                      ),
              ShareWay.link => () => _run(
                context,
                () => controller.shareLink(origin: _origin(context)),
              ),
              ShareWay.qr => () => _run(
                context,
                () => controller.shareQr(origin: _origin(context)),
              ),
            },
          ),
          if (report != null) ...[
            SizedBox(height: a.of(AuroraSpacing.space5)),
            Text(
              ReportShareCopy.idFooter(
                ReportLink.displayCode(report.code),
                Uri.parse(AppConfig.reportBaseUrl).host,
              ),
              textAlign: TextAlign.center,
              style: AuroraType.helper.copyWith(color: AuroraColors.inkHelper),
            ),
          ],
        ],
      ),
    );
  }
}
