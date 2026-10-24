import '../models/budget_category.dart';
import '../models/project.dart';
import '../models/project_budget_item.dart';
import '../models/project_budget_summary.dart';
import '../models/project_phase.dart';
import '../models/project_trip.dart';
import '../services/project_budget_service.dart';

/// Everything the budget screens read: the project, its lines, category
/// plans, store trips and phases, with the derived [summary].
///
/// Immutable: writes build a new value with [withItems] / [withCategories] /
/// [withTrips] so the notifier can update optimistically.
class BudgetData {
  BudgetData({
    required this.project,
    required List<ProjectBudgetItem> items,
    required this.categories,
    required this.trips,
    required this.phases,
  })  : items = _sorted(items),
        summary = ProjectBudgetService.summarize(
          total: project.estimatedBudget,
          categories: categories,
          items: items,
        );

  final Project project;

  /// Live lines, newest purchase first.
  final List<ProjectBudgetItem> items;
  final List<BudgetCategory> categories;
  final List<ProjectTrip> trips;

  /// Live phases in order.
  final List<ProjectPhase> phases;
  final ProjectBudgetSummary summary;

  static List<ProjectBudgetItem> _sorted(List<ProjectBudgetItem> items) =>
      [...items]..sort((a, b) {
          final c = b.date.compareTo(a.date);
          return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
        });

  /// Lines of one category.
  List<ProjectBudgetItem> itemsIn(String category) => [
        for (final i in items)
          if (i.category == category) i,
      ];

  /// The summary line of [category], or null when nothing is planned or spent.
  CategoryBudgetLine? line(String category) {
    for (final c in summary.categories) {
      if (c.category == category) return c;
    }
    return null;
  }

  /// Nothing planned, nothing bought.
  bool get isEmpty =>
      items.isEmpty && summary.total <= 0 && summary.categories.isEmpty;

  /// Store trips with a receipt saved.
  int get tripsWithReceipt =>
      trips.where((t) => t.receiptDocumentId != null).length;

  BudgetData withItems(List<ProjectBudgetItem> next) => BudgetData(
        project: project,
        items: next,
        categories: categories,
        trips: trips,
        phases: phases,
      );

  BudgetData withCategories(List<BudgetCategory> next) => BudgetData(
        project: project,
        items: items,
        categories: next,
        trips: trips,
        phases: phases,
      );

  BudgetData withTrips(List<ProjectTrip> next) => BudgetData(
        project: project,
        items: items,
        categories: categories,
        trips: next,
        phases: phases,
      );

  BudgetData withProject(Project next) => BudgetData(
        project: next,
        items: items,
        categories: categories,
        trips: trips,
        phases: phases,
      );
}
