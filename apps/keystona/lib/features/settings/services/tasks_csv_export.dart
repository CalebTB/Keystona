import 'dart:io';
import 'dart:ui' show Rect;

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/aurora_settings_c.dart';
import '../../documents/repositories/current_property.dart';
import 'tasks_csv.dart';

/// Where the exported rows come from. Tests override it with a fake.
abstract interface class TasksCsvSource {
  /// Every completion of the signed-in user's home, newest first.
  Future<List<CompletedTaskRow>> rows();
}

/// Hands the finished file to the system share sheet. Tests override it.
abstract interface class TasksCsvSharer {
  Future<void> share({
    required String fileName,
    required String content,
    Rect? origin,
  });
}

/// [TasksCsvSource] on `task_completions` joined to the task name.
class SupabaseTasksCsvSource implements TasksCsvSource {
  const SupabaseTasksCsvSource(this._client);

  final SupabaseClient _client;

  static const String columns =
      'completed_date, completed_by, contractor_name, contractor_company, '
      'service_cost, materials_cost, time_spent_minutes, notes, '
      'task:maintenance_tasks(name)';

  @override
  Future<List<CompletedTaskRow>> rows() async {
    final propertyId = await currentPropertyId(_client);
    if (propertyId == null) return const [];
    final data = await _client
        .from('task_completions')
        .select(columns)
        .eq('property_id', propertyId)
        .order('completed_date', ascending: false)
        .limit(AuroraSettingsCLimits.csvRows);
    return data.map(_row).toList();
  }

  static CompletedTaskRow _row(Map<String, dynamic> json) {
    final task = json['task'] as Map<String, dynamic>?;
    final person = json['contractor_name'] as String?;
    final company = json['contractor_company'] as String?;
    return CompletedTaskRow(
      completedDate: DateTime.parse(json['completed_date'] as String),
      taskName: (task?['name'] as String?) ?? '',
      completedBy: (json['completed_by'] as String?) ?? 'diy',
      contractor: [
        person,
        company,
      ].whereType<String>().where((s) => s.isNotEmpty).join(', '),
      serviceCost: (json['service_cost'] as num?)?.toDouble(),
      materialsCost: (json['materials_cost'] as num?)?.toDouble(),
      minutes: (json['time_spent_minutes'] as num?)?.toInt(),
      notes: json['notes'] as String?,
    );
  }
}

/// [TasksCsvSharer] that writes a temp file and opens the share sheet.
class SharePlusTasksCsvSharer implements TasksCsvSharer {
  const SharePlusTasksCsvSharer();

  @override
  Future<void> share({
    required String fileName,
    required String content,
    Rect? origin,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(content);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin),
    );
  }
}
