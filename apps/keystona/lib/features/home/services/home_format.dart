import '../models/home_snapshot.dart';
import '../models/home_task.dart';

/// Pure text formatting for the Home tab (kit copy: mono labels are
/// uppercase, "Done" dates are mixed case). No locale: the kit is English.
abstract final class HomeFormat {
  static const List<String> _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];
  static const List<String> _days = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];

  /// Below this many days a due date reads in days, from here in weeks.
  static const int daysUntilWeeks = 14;

  static const int daysPerWeek = 7;

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static int daysBetween(DateTime from, DateTime to) =>
      dateOnly(to).difference(dateOnly(from)).inDays;

  /// "SUN · OCT 4".
  static String eyebrowDate(DateTime d) =>
      '${_days[d.weekday - 1]} · ${shortDate(d)}';

  /// "OCT 7".
  static String shortDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';

  /// "Oct 2" (Done rows).
  static String doneDate(DateTime d) {
    final m = _months[d.month - 1];
    return '${m[0]}${m.substring(1).toLowerCase()} ${d.day}';
  }

  /// "IN 3 DAYS", "IN 3 WEEKS"; null for today or a past date.
  static String? dueIn(DateTime due, DateTime today) {
    final days = daysBetween(today, due);
    if (days < 0) return null;
    if (days == 0) return null;
    if (days < daysUntilWeeks) return 'IN $days ${days == 1 ? 'DAY' : 'DAYS'}';
    return 'IN ${(days / daysPerWeek).round()} WEEKS';
  }

  /// "15 MIN".
  static String? minutes(int? m) => m == null || m <= 0 ? null : '$m MIN';

  /// "$25" (whole dollars; cents only when present).
  static String? cost(double? c) {
    if (c == null || c <= 0) return null;
    return c == c.roundToDouble()
        ? '\$${c.round()}'
        : '\$${c.toStringAsFixed(2)}';
  }

  /// "$14,120".
  static String money(double amount) {
    final whole = amount.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
      buf.write(whole[i]);
    }
    return '\$$buf';
  }

  /// "N DAYS OVERDUE" for the pill on the big overdue card.
  static String overduePill(HomeTask t, DateTime today) {
    final n = daysBetween(t.dueDate, today);
    return '$n ${n == 1 ? 'DAY' : 'DAYS'} OVERDUE';
  }

  /// "4 DAYS" for the right label of a compact overdue row.
  static String overdueShort(HomeTask t, DateTime today) {
    final n = daysBetween(t.dueDate, today);
    return '$n ${n == 1 ? 'DAY' : 'DAYS'}';
  }

  /// Coming up row meta: "IN 3 DAYS · 15 MIN · $25" (today: "10 MIN").
  static String upcomingMeta(HomeTask t, DateTime today) => _join([
    dueIn(t.dueDate, today),
    minutes(t.estimatedMinutes),
    cost(t.estimatedCost),
  ]);

  /// Compact overdue row meta: "FURNACE · 15 MIN · $25" / "SAFETY · 10 MIN".
  static String overdueMeta(HomeTask t) => _join([
    (t.itemName ?? t.category)?.toUpperCase(),
    minutes(t.estimatedMinutes),
    cost(t.estimatedCost),
  ]);

  /// Big card meta: "45 MIN · DIY · LADDER + GLOVES".
  static String doThisNextMeta(HomeTask t) => _join([
    minutes(t.estimatedMinutes),
    switch (t.diyOrPro) {
      'diy' => 'DIY',
      'professional' => 'PRO',
      'either' => 'DIY OR PRO',
      _ => null,
    },
    t.toolsNeeded.isEmpty ? null : t.toolsNeeded.join(' + ').toUpperCase(),
  ]);

  static String _join(List<String?> parts) =>
      parts.whereType<String>().where((s) => s.isNotEmpty).join(' · ');

  /// "8:00 AM" style clock for the offline banner ("2:14 PM").
  static String clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
  }

  /// "· 5 systems · 5 appliances" for the "Your home" row ("· 2 systems"
  /// when there are no appliances); empty when nothing is added.
  static String homeSuffix(HomeCounts c) {
    final parts = [
      if (c.systems > 0)
        '${c.systems} ${c.systems == 1 ? 'system' : 'systems'}',
      if (c.appliances > 0)
        '${c.appliances} ${c.appliances == 1 ? 'appliance' : 'appliances'}',
    ];
    return parts.isEmpty ? '' : '· ${parts.join(' · ')}';
  }

  /// "1 task" / "3 tasks".
  static String tasks(int n) => '$n ${n == 1 ? 'task' : 'tasks'}';
}
