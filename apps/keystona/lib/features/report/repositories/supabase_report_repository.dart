import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/home_report.dart';
import '../models/report_config.dart';
import '../models/report_snapshot.dart';
import '../services/report_errors.dart';
import 'report_repository.dart';

/// Supabase implementation. The RPCs own every rule (Premium, ownership,
/// redaction); nothing here trusts a client-supplied user id.
class SupabaseReportRepository implements ReportRepository {
  SupabaseReportRepository(this._client);

  final SupabaseClient _client;

  static const String bucket = 'reports';

  /// Every column except the (large) snapshot.
  static const String _rowColumns =
      'id, kind, property_id, project_id, code, link_token, purpose, mode, '
      'expiry, closing_date, expires_at, revoked_at, view_count, '
      'last_viewed_at, snapshot_hash, snapshot_built_at, pdf_path, pdf_pages, '
      'pdf_bytes, pdf_hash, updated_at';

  /// Runs an RPC and maps the report SQLSTATEs to typed exceptions.
  Future<Map<String, dynamic>> _rpc(
    String fn,
    Map<String, dynamic> params,
  ) async {
    try {
      final data = await _client.rpc(fn, params: params);
      return Map<String, dynamic>.from(data as Map);
    } on PostgrestException catch (e) {
      throw ReportErrors.map(e.code, e.message) ?? e;
    }
  }

  @override
  Future<ReportSnapshot> build(String propertyId, ReportConfig config) async =>
      ReportSnapshot.fromJson(
        await _rpc('build_home_report', {
          'p_property_id': propertyId,
          'p_config': config.toJson(),
        }),
      );

  @override
  Future<ReportSnapshot> buildProject(
    String projectId,
    ProjectPageConfig config,
  ) async => ReportSnapshot.fromJson(
    await _rpc('build_project_page', {
      'p_project_id': projectId,
      'p_config': config.toJson(),
    }),
  );

  @override
  Future<HomeReport> publish({
    required String propertyId,
    required ReportConfig config,
    ReportMode mode = ReportMode.live,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) async => HomeReport.fromJson(
    await _rpc('publish_home_report', {
      'p_property_id': propertyId,
      'p_config': config.toJson(),
      'p_mode': mode.wire,
      'p_expiry': expiry.wire,
      'p_closing_date': _day(closingDate),
    }),
  );

  @override
  Future<HomeReport> publishProject({
    required String projectId,
    required ProjectPageConfig config,
    ReportExpiry expiry = ReportExpiry.days30,
    DateTime? closingDate,
  }) async => HomeReport.fromJson(
    await _rpc('publish_project_link', {
      'p_project_id': projectId,
      'p_config': config.toJson(),
      'p_expiry': expiry.wire,
      'p_closing_date': _day(closingDate),
    }),
  );

  @override
  Future<HomeReport> attachPdf({
    required String id,
    required Uint8List pdf,
    required int pages,
    required String snapshotHash,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw StateError('Not signed in');
    final path = '$uid/$id/report.pdf';
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          pdf,
          fileOptions: const FileOptions(
            contentType: 'application/pdf',
            upsert: true,
          ),
        );
    return HomeReport.fromJson(
      await _rpc('attach_report_pdf', {
        'p_id': id,
        'p_path': path,
        'p_pages': pages,
        'p_bytes': pdf.length,
        'p_snapshot_hash': snapshotHash,
      }),
    );
  }

  @override
  Future<HomeReport> updateLink({
    required String id,
    ReportMode? mode,
    ReportExpiry? expiry,
    DateTime? closingDate,
  }) async => HomeReport.fromJson(
    await _rpc('update_report_link', {
      'p_id': id,
      'p_mode': mode?.wire,
      'p_expiry': expiry?.wire,
      'p_closing_date': _day(closingDate),
    }),
  );

  @override
  Future<bool> revoke(String id) async {
    try {
      final data = await _client.rpc(
        'revoke_home_report',
        params: {'p_id': id},
      );
      return data == true;
    } on PostgrestException catch (e) {
      throw ReportErrors.map(e.code, e.message) ?? e;
    }
  }

  @override
  Future<HomeReport?> activeForProperty(String propertyId) async {
    final row = await _client
        .from('home_reports')
        .select(_rowColumns)
        .eq('property_id', propertyId)
        .eq('kind', ReportKind.home.wire)
        .isFilter('revoked_at', null)
        .maybeSingle();
    return row == null ? null : HomeReport.fromJson(row);
  }

  @override
  Future<HomeReport?> activeForProject(String projectId) async {
    final row = await _client
        .from('home_reports')
        .select(_rowColumns)
        .eq('project_id', projectId)
        .eq('kind', ReportKind.project.wire)
        .isFilter('revoked_at', null)
        .maybeSingle();
    return row == null ? null : HomeReport.fromJson(row);
  }

  /// DATE columns are `YYYY-MM-DD`.
  static String? _day(DateTime? d) => d?.toIso8601String().split('T')[0];
}
