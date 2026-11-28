import 'package:flutter/painting.dart' show Rect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/home_report.dart';
import '../models/report_config.dart';
import '../models/report_errors.dart';
import '../services/pdf/report_pages/report_format.dart';
import '../services/pdf/report_pages/sign_page.dart';
import '../services/report_link.dart';
import '../services/report_presets.dart';
import 'report_preview_provider.dart';
import 'report_providers.dart';
import 'report_services_provider.dart';
import 'report_share_state.dart';

part 'report_share_controller.g.dart';

/// State and actions of the Share sheet. Auto-disposed with the sheet. Every
/// action throws a `ReportException` (or the raw error); the sheet catches it
/// and shows a snackbar.
@riverpod
class ReportShareController extends _$ReportShareController {
  static const String pdfMime = 'application/pdf';
  static const String pngMime = 'image/png';
  static const String qrFileName = 'Home-History-QR.png';

  @override
  Future<ReportShareState> build(String propertyId, ReportConfig config) async {
    HomeReport? active;
    try {
      active = await ref.watch(activeHomeReportProvider(propertyId).future);
    } on Object {
      active = null;
    }
    final linkOk = ReportPresets.linkAllowed(config);
    return ReportShareState(
      way: linkOk ? ShareWay.link : ShareWay.pdf,
      mode: active?.mode ?? ReportMode.live,
      expiry: active?.expiry ?? ReportExpiry.days30,
      closingDate: active?.closingDate,
      report: active,
    );
  }

  ReportShareState get _s => state.requireValue;

  void selectWay(ShareWay way) {
    if (way != ShareWay.pdf && !ReportPresets.linkAllowed(config)) return;
    state = AsyncData(_s.copyWith(way: way));
  }

  /// Live vs frozen. Applied to the link at once when one exists; rolled back
  /// when the server refuses.
  Future<void> setMode(ReportMode mode) async {
    final before = _s;
    if (before.mode == mode) return;
    state = AsyncData(before.copyWith(mode: mode));
    final report = before.report;
    if (report == null) return;
    try {
      final updated = await ref
          .read(reportRepositoryProvider)
          .updateLink(id: report.id, mode: mode);
      _adopt(updated);
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  Future<void> setExpiry(ReportExpiry expiry, {DateTime? closingDate}) async {
    final before = _s;
    state = AsyncData(
      before.copyWith(expiry: expiry, closingDate: closingDate),
    );
    final report = before.report;
    if (report == null) return;
    try {
      final updated = await ref
          .read(reportRepositoryProvider)
          .updateLink(id: report.id, expiry: expiry, closingDate: closingDate);
      _adopt(updated);
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Optimistic: the link looks off at once; rolled back if it fails.
  Future<void> turnOff() async {
    final before = _s;
    final report = before.report;
    if (report == null) return;
    final repo = ref.read(reportRepositoryProvider);
    final refreshStore = ref.read(reportRefreshStoreProvider);
    final container = ref.container;
    state = AsyncData(before.copyWith(clearReport: true));
    try {
      final changed = await repo.revoke(report.id);
      if (!changed) throw const ReportNotFoundException();
      await refreshStore.clear(propertyId);
      container.invalidate(activeHomeReportProvider(propertyId));
    } on Object {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  /// Publishes (or reuses) the link and returns it.
  Future<Uri> ensureLink() async {
    final current = _s;
    final existing = current.report;
    if (existing != null && existing.hasPdf) {
      return ReportLink.linkFor(existing.linkToken);
    }
    state = AsyncData(current.copyWith(busy: true));
    final container = ref.container;
    try {
      final published = await ref
          .read(reportPublisherProvider)
          .publish(
            propertyId: propertyId,
            config: config,
            mode: current.mode,
            expiry: current.expiry,
            closingDate: current.closingDate,
          );
      _adopt(published.report);
      container.invalidate(activeHomeReportProvider(propertyId));
      return ReportLink.linkFor(published.report.linkToken);
    } finally {
      if (ref.mounted) state = AsyncData(_s.copyWith(busy: false));
    }
  }

  Future<void> copyLink() async {
    final report = _s.report;
    if (report == null) return;
    await ref
        .read(reportSharerProvider)
        .copy(ReportLink.linkFor(report.linkToken).toString());
  }

  Future<void> shareLink({Rect? origin}) async {
    final link = await ensureLink();
    // The sheet was dismissed while the link published: it is saved, but there
    // is no sheet left to share from.
    if (!ref.mounted) return;
    await ref.read(reportSharerProvider).shareLink(link, origin: origin);
  }

  /// Shares the same PDF the Preview shows.
  Future<void> sharePdf({Rect? origin}) async {
    final data = await ref.read(
      reportPreviewProvider(propertyId, config).future,
    );
    if (!ref.mounted) return;
    await ref
        .read(reportSharerProvider)
        .shareFile(
          data.pdf,
          ReportFormat.fileName(data.snapshot.property.street),
          pdfMime,
          origin: origin,
        );
  }

  /// "Share QR code" and "Save image": the share sheet carries Save Image.
  Future<void> shareQr({Rect? origin}) async {
    final link = await ensureLink();
    if (!ref.mounted) return;
    final png = await ref.read(reportQrPngProvider)(link.toString());
    if (!ref.mounted) return;
    await ref
        .read(reportSharerProvider)
        .shareFile(png, qrFileName, pngMime, origin: origin);
  }

  Future<void> printSign() async {
    final link = await ensureLink();
    if (!ref.mounted) return;
    final code = _s.report?.code ?? '';
    final data = await ref.read(
      reportPreviewProvider(propertyId, config).future,
    );
    final pdf = await buildSignPdf(
      street: data.snapshot.property.street ?? '',
      link: link,
      code: code,
    );
    if (!ref.mounted) return;
    await ref
        .read(reportSharerProvider)
        .printPdf(pdf, data.snapshot.property.street ?? '');
  }

  void _adopt(HomeReport updated) {
    if (!ref.mounted) return;
    final current = _s.report;
    state = AsyncData(
      _s.copyWith(
        report: updated.copyWith(
          linkToken: updated.linkToken.isEmpty
              ? current?.linkToken ?? ''
              : updated.linkToken,
          code: updated.code.isEmpty ? current?.code ?? '' : updated.code,
          viewCount: current != null && updated.viewCount == 0
              ? current.viewCount
              : updated.viewCount,
          lastViewedAt: updated.lastViewedAt ?? current?.lastViewedAt,
        ),
      ),
    );
  }
}
