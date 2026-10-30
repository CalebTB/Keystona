import '../../home_profile/lifespan/lifespan_reading.dart';
import '../models/home_task.dart';
import '../services/away_service.dart';
import '../services/home_format.dart';
import '../services/insights_service.dart';

/// Pure row-to-model mapping for the Home queries (no Supabase types, so it
/// is unit-testable).
abstract final class HomeRowMapper {
  static DateTime? date(Object? v) {
    final d = v == null ? null : DateTime.tryParse(v as String);
    return d == null ? null : HomeFormat.dateOnly(d.toLocal());
  }

  static int? whole(Object? v) => (v as num?)?.toInt();

  static HomeTask task(Map<String, dynamic> r) {
    final tools = r['tools_needed'];
    return HomeTask(
      id: r['id'] as String,
      name: r['name'] as String,
      dueDate: date(r['due_date']) ?? DateTime.now(),
      description: r['description'] as String?,
      estimatedMinutes: whole(r['estimated_minutes']),
      estimatedCost: (r['estimated_cost'] as num?)?.toDouble(),
      diyOrPro: r['diy_or_pro'] as String?,
      toolsNeeded: tools is List ? [for (final t in tools) '$t'] : const [],
      category: r['category'] as String?,
      itemName:
          (r['systems'] as Map<String, dynamic>?)?['name'] as String? ??
          (r['appliances'] as Map<String, dynamic>?)?['name'] as String?,
    );
  }

  /// Life reading of a system or appliance row. [startKey] is
  /// `installation_date` or `purchase_date`; [yearBuilt] only for systems.
  static LifespanReading lifespan(
    Map<String, dynamic> r,
    String startKey,
    DateTime now, {
    int? yearBuilt,
  }) {
    return LifespanReading.from(
      start: date(r[startKey]),
      min: whole(r['expected_lifespan_min']),
      max: whole(r['expected_lifespan_max']),
      override: whole(r['lifespan_override']),
      yearBuilt: yearBuilt,
      now: now,
    );
  }

  /// Insight item for rows past [InsightsService.lifespanUsed] of their life.
  static LifespanInsightItem? lifespanItem(
    Map<String, dynamic> r,
    LifespanReading reading,
  ) {
    final age = reading.ageYears;
    final life = reading.lifeYears;
    if (age == null || life == null) return null;
    return LifespanInsightItem(
      id: r['id'] as String,
      name: r['name'] as String,
      ageYears: age.round(),
      lifeYears: life,
    );
  }

  /// Warranty with days left (negative once ended); null without a date.
  static WarrantyInsightItem? warranty(Map<String, dynamic> r, DateTime today) {
    final ends = date(r['warranty_expiration']);
    if (ends == null) return null;
    return WarrantyInsightItem(
      id: r['id'] as String,
      name: r['name'] as String,
      daysLeft: HomeFormat.daysBetween(today, ends),
    );
  }

  /// A warranty that ended after [since] and on or before [today].
  static AwayWarranty? endedWarranty(
    Map<String, dynamic> r,
    DateTime since,
    DateTime today,
  ) {
    final ends = date(r['warranty_expiration']);
    if (ends == null || !ends.isAfter(since) || ends.isAfter(today)) {
      return null;
    }
    return AwayWarranty(
      id: r['id'] as String,
      name: r['name'] as String,
      brand: r['brand'] as String?,
      endedOn: ends,
    );
  }

  /// Share of counted phases that are completed, 0..100; null without phases.
  static int? projectPercent(List<dynamic>? phases) {
    if (phases == null) return null;
    final live = [
      for (final p in phases.cast<Map<String, dynamic>>())
        if (p['deleted_at'] == null && p['status'] != 'cancelled') p,
    ];
    if (live.isEmpty) return null;
    final done = live.where((p) => p['status'] == 'completed').length;
    return (done * 100 / live.length).round();
  }

  /// First name from `display_name`, else [fallback].
  static String firstName(String? displayName, String fallback) {
    final first = displayName?.trim().split(RegExp(r'\s+')).first ?? '';
    return first.isEmpty ? fallback : first;
  }
}
