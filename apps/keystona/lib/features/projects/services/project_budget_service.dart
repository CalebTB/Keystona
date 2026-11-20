import '../models/budget_category.dart';
import '../models/project_budget_item.dart';
import '../models/project_budget_summary.dart';
import '../models/project_document_link.dart';
import '../models/project_phase.dart';
import '../models/project_trip.dart';

/// Pure budget math for projects. All money is summed in whole cents so
/// `0.1 + 0.2` never drifts; models carry doubles rounded to cents.
abstract final class ProjectBudgetService {
  // ── Cents ────────────────────────────────────────────────────────────────

  static int toCents(double value) => (value * 100).round();
  static double fromCents(int cents) => cents / 100;
  static double round2(double value) => fromCents(toCents(value));

  static double sum(Iterable<double> values) =>
      fromCents(values.fold<int>(0, (s, v) => s + toCents(v)));

  /// Quantity x unit price, rounded to the cent (`100 x 4.28 = 428.00`).
  static double lineTotal(double quantity, double unitPrice) =>
      fromCents((quantity * toCents(unitPrice)).round());

  // ── Item identity ────────────────────────────────────────────────────────

  /// Key that ties the same product across trips: lower case, one space,
  /// no quote or prime marks, `x` for the multiplication sign.
  static String itemKeyFor(String name) => name
      .toLowerCase()
      .replaceAll('×', 'x')
      .replaceAll(RegExp('[′″\'"`]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // ── Summary ──────────────────────────────────────────────────────────────

  /// Totals and one line per category (planned or with spending), in kit
  /// order. [total] is the project's total budget; when null it is the sum of
  /// the planned categories.
  static ProjectBudgetSummary summarize({
    required double? total,
    required List<BudgetCategory> categories,
    required List<ProjectBudgetItem> items,
  }) {
    final planned = <String, int>{
      for (final c in categories) c.category: toCents(c.plannedAmount),
    };
    final spent = <String, int>{};
    final unpaid = <String, int>{};
    final counts = <String, int>{};
    var spentAll = 0;
    var unpaidAll = 0;
    for (final item in items) {
      final cents = toCents(item.amount);
      spent[item.category] = (spent[item.category] ?? 0) + cents;
      counts[item.category] = (counts[item.category] ?? 0) + 1;
      spentAll += cents;
      if (!item.isPaid && cents > 0) {
        unpaid[item.category] = (unpaid[item.category] ?? 0) + cents;
        unpaidAll += cents;
      }
    }
    final keys = {...planned.keys, ...spent.keys}.toList()
      ..sort((a, b) => _kitIndex(a).compareTo(_kitIndex(b)));
    final lines = [
      for (final k in keys)
        CategoryBudgetLine(
          category: k,
          planned: fromCents(planned[k] ?? 0),
          spent: fromCents(spent[k] ?? 0),
          notPaid: fromCents(unpaid[k] ?? 0),
          itemCount: counts[k] ?? 0,
        ),
    ];
    final plannedSum = planned.values.fold<int>(0, (s, v) => s + v);
    return ProjectBudgetSummary(
      total: total != null && total > 0 ? round2(total) : fromCents(plannedSum),
      spent: fromCents(spentAll),
      notPaid: fromCents(unpaidAll),
      categories: lines,
      itemCount: items.length,
    );
  }

  static int _kitIndex(String category) {
    final i = BudgetCategories.kit.indexOf(category);
    return i < 0 ? BudgetCategories.kit.length : i;
  }

  /// Bar tone: cobalt under 80%, amber 80-100%, coral over; lime when a
  /// [finished] project came in at or under its plan.
  static BudgetTone toneFor({
    required double spent,
    required double planned,
    bool finished = false,
  }) {
    if (planned <= 0) return BudgetTone.none;
    final s = toCents(spent);
    final p = toCents(planned);
    if (finished && s <= p) return BudgetTone.saved;
    if (s > p) return BudgetTone.over;
    if (s * 10 >= p * 8) return BudgetTone.watch;
    return BudgetTone.onTrack;
  }

  // ── Chart ────────────────────────────────────────────────────────────────

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Cumulative spend, one point per purchase day (stepped line).
  static List<BudgetPoint> spendCurve(List<ProjectBudgetItem> items) {
    final byDay = <DateTime, int>{};
    for (final item in items) {
      final d = _day(item.date);
      byDay[d] = (byDay[d] ?? 0) + toCents(item.amount);
    }
    final days = byDay.keys.toList()..sort();
    var running = 0;
    return [
      for (final d in days)
        BudgetPoint(d, fromCents(running += byDay[d]!)),
    ];
  }

  /// The plan line: each phase's planned money spread evenly over its dates.
  /// Phases without a budget or without both dates are left out.
  static List<BudgetPoint> planCurve(List<ProjectPhase> phases) {
    final spans = <({DateTime start, DateTime end, double budget})>[];
    for (final p in phases) {
      final b = p.plannedBudget;
      final s = p.plannedStartDate;
      final e = p.plannedEndDate;
      if (p.status == 'cancelled' || b == null || b <= 0 || s == null || e == null) {
        continue;
      }
      final start = _day(s);
      var end = _day(e);
      if (end.isBefore(start)) end = start;
      spans.add((start: start, end: end, budget: b));
    }
    if (spans.isEmpty) return const [];
    final days = {
      for (final s in spans) ...[s.start, s.end],
    }.toList()
      ..sort();
    return [for (final d in days) BudgetPoint(d, _planAtSpans(spans, d))];
  }

  static double _planAtSpans(
    List<({DateTime start, DateTime end, double budget})> spans,
    DateTime day,
  ) {
    var cents = 0;
    for (final s in spans) {
      if (day.isBefore(s.start)) continue;
      final span = s.end.difference(s.start).inDays;
      final f = span <= 0
          ? 1.0
          : (day.difference(s.start).inDays / span).clamp(0.0, 1.0);
      cents += (toCents(s.budget) * f).round();
    }
    return fromCents(cents);
  }

  /// The plan's cumulative amount on [day] (interpolated between points).
  static double planAt(List<BudgetPoint> curve, DateTime day) {
    if (curve.isEmpty) return 0;
    final d = _day(day);
    if (!d.isAfter(curve.first.date)) return d == curve.first.date ? curve.first.amount : 0;
    if (!d.isBefore(curve.last.date)) return curve.last.amount;
    for (var i = 1; i < curve.length; i++) {
      final a = curve[i - 1];
      final b = curve[i];
      if (d.isAfter(b.date)) continue;
      final span = b.date.difference(a.date).inDays;
      if (span <= 0) return b.amount;
      final f = d.difference(a.date).inDays / span;
      return round2(a.amount + (b.amount - a.amount) * f);
    }
    return curve.last.amount;
  }

  /// Spent minus the plan on [today]: positive = ahead of the plan (spent
  /// more than planned so far), negative = behind it. Null without a plan.
  static double? aheadOfPlan({
    required double spent,
    required List<BudgetPoint> plan,
    required DateTime today,
  }) {
    if (plan.isEmpty) return null;
    return round2(spent - planAt(plan, today));
  }

  /// The line that pushed [items] past [planned] ("went over on Oct 1 -
  /// toilet"), or null when it never did.
  static ProjectBudgetItem? wentOverOn(
    List<ProjectBudgetItem> items,
    double planned,
  ) {
    if (planned <= 0) return null;
    final sorted = [...items]..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
      });
    final limit = toCents(planned);
    var running = 0;
    for (final item in sorted) {
      running += toCents(item.amount);
      if (running > limit) return item;
    }
    return null;
  }

  // ── Receipt views ────────────────────────────────────────────────────────

  /// The itemized receipt shows instead of the plain list when any line has a
  /// quantity or the category has more than [maxPlainLines] lines.
  static bool useReceiptMode(
    List<ProjectBudgetItem> items, {
    int maxPlainLines = 12,
  }) =>
      items.length > maxPlainLines || items.any((i) => i.quantity != null);

  /// One group per store trip, newest first. Lines without a trip group by
  /// vendor and day.
  static List<TripGroup> groupByTrip(
    List<ProjectBudgetItem> items,
    List<ProjectTrip> trips,
  ) {
    final tripById = {for (final t in trips) t.id: t};
    final groups = <String, List<ProjectBudgetItem>>{};
    final tripOf = <String, ProjectTrip?>{};
    final vendorOf = <String, String>{};
    final dateOf = <String, DateTime>{};
    for (final item in items) {
      final trip = item.tripId == null ? null : tripById[item.tripId];
      final vendor = trip?.vendor ?? item.vendor ?? '';
      final date = _day(trip?.purchasedOn ?? item.date);
      final key = trip != null
          ? 'trip:${trip.id}'
          : 'loose:${vendor.toLowerCase()}:${date.toIso8601String()}';
      groups.putIfAbsent(key, () => []).add(item);
      tripOf[key] = trip;
      vendorOf[key] = vendor;
      dateOf[key] = date;
    }
    final result = [
      for (final e in groups.entries)
        TripGroup(
          trip: tripOf[e.key],
          vendor: vendorOf[e.key]!,
          date: dateOf[e.key]!,
          lines: [...e.value]..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
          total: sum(e.value.map((i) => i.amount)),
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  /// The same product across trips as one group, biggest total first. Flat
  /// fees are left out.
  static List<ItemGroup> groupByItem(List<ProjectBudgetItem> items) {
    final byKey = <String, List<ProjectBudgetItem>>{};
    for (final item in items) {
      if (item.isFee) continue;
      final key = (item.itemKey != null && item.itemKey!.isNotEmpty)
          ? item.itemKey!
          : itemKeyFor(item.name);
      byKey.putIfAbsent(key, () => []).add(item);
    }
    final result = <ItemGroup>[];
    for (final e in byKey.entries) {
      final lines = [...e.value]..sort((a, b) {
          final c = a.date.compareTo(b.date);
          return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
        });
      final parts = [
        for (final l in lines) ((l.isReturn ? -1 : 1) * (l.quantity ?? 1)).toDouble(),
      ];
      final trips = {
        for (final l in lines)
          l.tripId ?? '${l.vendor}:${_day(l.date).toIso8601String()}',
      };
      result.add(ItemGroup(
        key: e.key,
        name: lines.last.name,
        parts: parts,
        totalQuantity: parts.fold<double>(0, (s, v) => s + v),
        tripCount: trips.length,
        total: sum(lines.map((l) => l.amount)),
      ));
    }
    result.sort((a, b) => b.total.compareTo(a.total));
    return result;
  }

  /// Subtotal, returns and what is left of [budget].
  static ReceiptTotals receiptTotals(
    List<ProjectBudgetItem> items, {
    required double budget,
  }) {
    var plus = 0;
    var minus = 0;
    for (final i in items) {
      final c = toCents(i.amount);
      if (c >= 0) {
        plus += c;
      } else {
        minus += c;
      }
    }
    return ReceiptTotals(
      subtotal: fromCents(plus),
      returns: fromCents(minus),
      total: fromCents(plus + minus),
      budget: round2(budget),
    );
  }

  /// Case-insensitive match on name or vendor (receipt search).
  static List<ProjectBudgetItem> search(
    List<ProjectBudgetItem> items,
    String query,
  ) {
    final q = itemKeyFor(query);
    if (q.isEmpty) return items;
    return [
      for (final i in items)
        if (itemKeyFor(i.name).contains(q) ||
            (i.vendor != null && itemKeyFor(i.vendor!).contains(q)))
          i,
    ];
  }

  // ── Paperwork ────────────────────────────────────────────────────────────

  /// Purchases without a receipt. Lines on a trip are reported once per trip
  /// (the receipt belongs to the trip). A receipt whose document was deleted
  /// counts as missing: pass [liveDocumentIds] (every referenced document
  /// that still exists); null trusts every id.
  static List<MissingPaperwork> missingReceipts(
    List<ProjectBudgetItem> items,
    List<ProjectTrip> trips, {
    Set<String>? liveDocumentIds,
  }) {
    bool has(String? id) =>
        id != null && (liveDocumentIds == null || liveDocumentIds.contains(id));
    final tripById = {for (final t in trips) t.id: t};
    final seenTrips = <String>{};
    final missing = <MissingPaperwork>[];
    final sorted = [...items]..sort((a, b) => b.date.compareTo(a.date));
    for (final i in sorted) {
      if (i.isReturn || toCents(i.amount) <= 0) continue;
      if (has(i.receiptDocumentId)) continue;
      final trip = i.tripId == null ? null : tripById[i.tripId];
      if (trip != null) {
        if (has(trip.receiptDocumentId)) continue;
        if (!seenTrips.add(trip.id)) continue;
        missing.add(MissingPaperwork(
          kind: 'receipt',
          title: trip.vendor,
          tripId: trip.id,
          date: trip.purchasedOn,
          amount: sum(items
              .where((l) => l.tripId == trip.id)
              .map((l) => l.amount)),
        ));
      } else {
        missing.add(MissingPaperwork(
          kind: 'receipt',
          title: i.name,
          detail: i.vendor,
          itemId: i.id,
          date: i.date,
          amount: i.amount,
        ));
      }
    }
    return missing;
  }
}
