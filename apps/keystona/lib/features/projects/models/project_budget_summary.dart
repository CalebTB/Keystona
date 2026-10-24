import 'project_budget_item.dart';
import 'project_trip.dart';

/// Bar / text color family of a budget (words always accompany the color).
enum BudgetTone {
  /// Under 80% used: cobalt.
  onTrack,

  /// 80-100% used: amber, text shows what is LEFT.
  watch,

  /// Over: coral, text shows "$X OVER".
  over,

  /// Finished under budget: lime / olive, "SAVED $X".
  saved,

  /// Nothing planned (grey bar).
  none,
}

/// One category row: planned vs spent.
class CategoryBudgetLine {
  const CategoryBudgetLine({
    required this.category,
    required this.planned,
    required this.spent,
    required this.notPaid,
    required this.itemCount,
  });

  final String category;
  final double planned;

  /// All lines in the category (paid or not), returns subtracted.
  final double spent;

  /// Unpaid, positive lines.
  final double notPaid;
  final int itemCount;

  bool get isContingency => category == 'contingency';
  double get left => planned - spent;
  bool get isOver => planned > 0 && spent > planned;
  double get overBy => isOver ? spent - planned : 0;
  double get fraction => planned <= 0 ? 0 : spent / planned;
}

/// A project's budget at a glance.
class ProjectBudgetSummary {
  const ProjectBudgetSummary({
    required this.total,
    required this.spent,
    required this.notPaid,
    required this.categories,
    required this.itemCount,
  });

  /// Total budget (`projects.estimated_budget`, else the sum of categories).
  final double total;

  /// Everything bought so far, returns subtracted, paid or not.
  final double spent;

  /// Unpaid, positive lines.
  final double notPaid;

  /// Planned categories plus any category with spending, kit order.
  final List<CategoryBudgetLine> categories;
  final int itemCount;

  double get left => total - spent;
  bool get isOver => total > 0 && spent > total;
  double get overBy => isOver ? spent - total : 0;
  double get fraction => total <= 0 ? 0 : spent / total;

  /// Categories (not contingency) that are over their plan, most over first.
  List<CategoryBudgetLine> get overCategories => [
        for (final c in categories)
          if (!c.isContingency && c.isOver) c,
      ]..sort((a, b) => b.overBy.compareTo(a.overBy));

  CategoryBudgetLine? get contingency {
    for (final c in categories) {
      if (c.isContingency) return c;
    }
    return null;
  }

  static const empty = ProjectBudgetSummary(
    total: 0,
    spent: 0,
    notPaid: 0,
    categories: [],
    itemCount: 0,
  );
}

/// A point on the spend or plan line of the budget chart.
class BudgetPoint {
  const BudgetPoint(this.date, this.amount);
  final DateTime date;

  /// Cumulative amount at [date].
  final double amount;
}

/// One store trip with its lines (receipt "By trip" view).
class TripGroup {
  const TripGroup({
    required this.trip,
    required this.vendor,
    required this.date,
    required this.lines,
    required this.total,
  });

  /// Null for lines without a trip (grouped by vendor and day).
  final ProjectTrip? trip;
  final String vendor;
  final DateTime date;
  final List<ProjectBudgetItem> lines;
  final double total;

  bool get hasReceipt => trip?.receiptDocumentId != null;
}

/// The same product across trips (receipt "By item" view).
class ItemGroup {
  const ItemGroup({
    required this.key,
    required this.name,
    required this.parts,
    required this.totalQuantity,
    required this.tripCount,
    required this.total,
  });

  final String key;
  final String name;

  /// Signed quantities in date order (`100 + 30 - 6`).
  final List<double> parts;
  final double totalQuantity;
  final int tripCount;
  final double total;
}

/// Footer of the receipt view.
class ReceiptTotals {
  const ReceiptTotals({
    required this.subtotal,
    required this.returns,
    required this.total,
    required this.budget,
  });

  /// Positive lines.
  final double subtotal;

  /// Returns as a negative number.
  final double returns;

  /// [subtotal] + [returns].
  final double total;
  final double budget;
  double get left => budget - total;
}

/// What was bought before under the same item key (price memory).
class BoughtBefore {
  const BoughtBefore({
    required this.name,
    this.unitPrice,
    this.unit,
    this.vendor,
    this.purchasedOn,
    this.quantity,
  });

  final String name;
  final double? unitPrice;
  final String? unit;
  final String? vendor;
  final DateTime? purchasedOn;
  final double? quantity;
}

/// A line read from a receipt photo (scan is not built yet).
class ScannedReceiptLine {
  const ScannedReceiptLine({
    required this.name,
    required this.amount,
    this.quantity,
    this.unit,
    this.unitPrice,
  });

  final String name;
  final double amount;
  final double? quantity;
  final String? unit;
  final double? unitPrice;
}
