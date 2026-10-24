import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import '../../../models/project_budget_summary.dart';
import '../../../models/project_trip.dart';
import '../../../services/project_budget_service.dart';

/// How the receipt is grouped.
enum ReceiptMode { byTrip, byItem }

/// One trip of the receipt view: the lines to show and its words.
class ReceiptTripView {
  const ReceiptTripView({
    required this.id,
    required this.group,
    required this.lines,
    required this.meta,
  });

  /// Stable key (trip id, or vendor + day for loose lines).
  final String id;
  final TripGroup group;

  /// Lines that match the search (all of them without one).
  final List<ProjectBudgetItem> lines;
  final String meta;
}

/// One by-item row of the receipt view.
class ReceiptItemView {
  const ReceiptItemView({
    required this.group,
    required this.qtyText,
    required this.merged,
    required this.barFraction,
  });

  final ItemGroup group;
  final String qtyText;

  /// The same product came from several trips / a return (shown in cobalt).
  final bool merged;

  /// Share of the biggest item's money, 0-1.
  final double barFraction;
}

/// The itemized receipt of one category: trips or items, search, totals.
/// Pure Dart; rebuilt when the lines, mode or search change.
class BudgetReceiptModel {
  BudgetReceiptModel._({
    required this.allItems,
    required this.shown,
    required this.trips,
    required this.itemRows,
    required this.hiddenItems,
    required this.totals,
    required this.leftOfBudget,
    required this.spent,
    required this.searching,
    required this.noMatch,
    required this.tripCount,
  });

  /// Every line of the category.
  final List<ProjectBudgetItem> allItems;

  /// Lines that match the search.
  final List<ProjectBudgetItem> shown;
  final List<ReceiptTripView> trips;
  final List<ReceiptItemView> itemRows;

  /// By item, past the top rows: "11 smaller items $445.40".
  final List<ItemGroup> hiddenItems;
  final ReceiptTotals totals;

  /// Budget minus everything spent in the category (ignores the search).
  final double leftOfBudget;

  /// Everything spent in the category (ignores the search).
  final double spent;
  final bool searching;
  final bool noMatch;
  final int tripCount;

  factory BudgetReceiptModel.from({
    required List<ProjectBudgetItem> items,
    required List<ProjectTrip> allTrips,
    required double budget,
    required String query,
    required bool showAllItems,
    required int topItems,
  }) {
    final searching = query.trim().isNotEmpty;
    final shown = ProjectBudgetService.search(items, query);
    final everyTrip = ProjectBudgetService.groupByTrip(items, allTrips);
    final totalLines = {for (final g in everyTrip) _key(g): g.lines.length};
    final tripViews = [
      for (final g in ProjectBudgetService.groupByTrip(shown, allTrips))
        ReceiptTripView(
          id: _key(g),
          group: g,
          lines: g.lines,
          meta: BudgetCopy.tripMeta(
            totalLines[_key(g)] ?? g.lines.length,
            g.hasReceipt,
            matches: searching ? g.lines.length : null,
          ),
        ),
    ];
    final groups = ProjectBudgetService.groupByItem(shown);
    final biggest = groups.isEmpty ? 1.0 : groups.first.total.abs();
    final visible = searching || showAllItems
        ? groups
        : groups.take(topItems).toList();
    final itemRows = [
      for (final g in visible)
        ReceiptItemView(
          group: g,
          qtyText: _qtyText(g),
          merged: g.parts.length > 1,
          barFraction: biggest <= 0 ? 0 : (g.total.abs() / biggest).clamp(0, 1),
        ),
    ];
    final spentAll = ProjectBudgetService.receiptTotals(items, budget: budget);
    return BudgetReceiptModel._(
      allItems: items,
      shown: shown,
      trips: tripViews,
      itemRows: itemRows,
      hiddenItems: searching || showAllItems
          ? const []
          : groups.skip(topItems).toList(),
      totals: ProjectBudgetService.receiptTotals(shown, budget: budget),
      leftOfBudget: spentAll.left,
      spent: spentAll.total,
      searching: searching,
      noMatch: searching && shown.isEmpty,
      tripCount: everyTrip.length,
    );
  }

  static String _key(TripGroup g) =>
      g.trip?.id ?? '${g.vendor.toLowerCase()}:${g.date.toIso8601String()}';

  /// "100 + 30 − 6" style quantity words for a by-item row.
  static String _qtyText(ItemGroup g) {
    if (g.parts.length > 1) {
      final parts = StringBuffer();
      for (var i = 0; i < g.parts.length; i++) {
        final p = g.parts[i];
        final n = BudgetFormat.quantity(p.abs());
        if (i == 0) {
          parts.write(n);
        } else {
          parts.write(p < 0 ? ' − $n' : ' + $n');
        }
      }
      return BudgetCopy.itemTotals(
        BudgetFormat.quantity(g.totalQuantity),
        parts.toString(),
        g.tripCount,
      ).toUpperCase();
    }
    final qty = g.totalQuantity;
    if (qty <= 0) return '';
    return BudgetCopy.quantityAt(
      BudgetFormat.quantity(qty),
      BudgetFormat.money2(g.total / qty),
    ).toUpperCase();
  }

  /// A trip line's quantity words ("100 @ $4.28", "FLAT FEE", "RETURNED 6 @ …").
  static String? lineQty(ProjectBudgetItem i) {
    if (i.isFee) return BudgetCopy.flatFee;
    final qty = i.quantity;
    if (qty == null) return null;
    final price = i.unitPrice ?? (qty == 0 ? 0 : i.amount.abs() / qty);
    final q = BudgetFormat.quantity(qty.abs());
    final p = BudgetFormat.money2(price);
    return (i.isReturn ? BudgetCopy.returnedAt(q, p) : BudgetCopy.quantityAt(q, p))
        .toUpperCase();
  }
}
