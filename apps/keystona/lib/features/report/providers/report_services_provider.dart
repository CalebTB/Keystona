import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../services/supabase_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../services/report_file_source.dart';
import '../services/report_photo_loader.dart';
import '../services/report_publisher.dart';
import '../services/report_qr_image.dart';
import '../services/report_refresh_store.dart';
import '../services/report_refresher.dart';
import '../services/report_renderer.dart';
import '../services/report_sharer.dart';
import 'report_providers.dart';

part 'report_services_provider.g.dart';

/// Renders and rasterises the PDF. Tests override it with a fake.
@riverpod
ReportRenderer reportRenderer(Ref ref) => const IsolateReportRenderer();

/// Private storage reads (photos, documents). Tests override it.
@riverpod
ReportFileSource reportFileSource(Ref ref) {
  ref.watch(authStateProvider.select((s) => s.value?.session?.user.id));
  return SupabaseReportFileSource(SupabaseService.client);
}

@riverpod
ReportPhotoLoader reportPhotoLoader(Ref ref) {
  final uid = ref.watch(
    authStateProvider.select((s) => s.value?.session?.user.id),
  );
  return ReportPhotoLoader(
    source: ref.watch(reportFileSourceProvider),
    userId: uid ?? SupabaseService.client.auth.currentUser?.id,
  );
}

@riverpod
ReportRefreshStore reportRefreshStore(Ref ref) =>
    const PrefsReportRefreshStore();

/// Clipboard, share sheet and printer. Tests override it.
@riverpod
ReportSharer reportSharer(Ref ref) => const SharePlusReportSharer();

@riverpod
QrPngBuilder reportQrPng(Ref ref) => qrPngFor;

@riverpod
ReportPublisher reportPublisher(Ref ref) => ReportPublisher(
  repository: ref.watch(reportRepositoryProvider),
  renderer: ref.watch(reportRendererProvider),
  photos: ref.watch(reportPhotoLoaderProvider),
  store: ref.watch(reportRefreshStoreProvider),
);

/// Call `maybeRefresh(propertyId)` once when the app opens a signed-in
/// session (not from `build()`).
@riverpod
ReportRefresher reportRefresher(Ref ref) => ReportRefresher(
  repository: ref.watch(reportRepositoryProvider),
  publisher: ref.watch(reportPublisherProvider),
  store: ref.watch(reportRefreshStoreProvider),
);
