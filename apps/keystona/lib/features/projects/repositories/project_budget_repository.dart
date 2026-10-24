import 'dart:typed_data';

import '../models/budget_category.dart';
import '../models/project_budget_item.dart';
import '../models/project_budget_summary.dart';
import '../models/project_trip.dart';

/// Data access for a project's budget: category plans, expense lines, store
/// trips and moving money between categories.
///
/// Money rules: a line's [ProjectBudgetItem.actualCost] is stored signed
/// (negative for returns, with `is_return = true`). "Spent" counts every
/// line, paid or not; "not paid yet" is the unpaid positive lines. Soft
/// delete / restore of lines are plain `deleted_at` updates. After every
/// write the implementation refreshes `projects.actual_spent`.
abstract interface class ProjectBudgetRepository {
  /// Totals and per-category lines (planned vs spent) for the project.
  Future<ProjectBudgetSummary> summary(String projectId);

  /// Planned money per category (`project_budget_categories`).
  Future<List<BudgetCategory>> categories(String projectId);

  /// Sets (creates or replaces) the planned amount of a category.
  Future<BudgetCategory> setCategoryBudget(
    String projectId,
    String category,
    double plannedAmount,
  );

  /// Lines not deleted, newest purchase first. [category] limits to one
  /// category.
  Future<List<ProjectBudgetItem>> items(String projectId, {String? category});

  /// Adds an expense line. [amount] is the positive money of the line (for a
  /// return too); the implementation stores it negative when [isReturn].
  /// `item_key` is derived from [name]. Group lines into a store trip by
  /// passing [tripId] from [tripFor].
  Future<ProjectBudgetItem> addExpense(
    String projectId, {
    required String name,
    required String category,
    required double amount,
    String? phaseId,
    double? quantity,
    String? unit,
    double? unitPrice,
    bool isReturn = false,
    bool isFee = false,
    String? vendor,
    DateTime? purchasedOn,
    bool isPaid = true,
    String? receiptDocumentId,
    double? estimatedCost,
    String? notes,
    String? tripId,
  });

  /// Updates the given columns of a line (snake_case; amounts positive
  /// unless you pass `actual_cost` yourself).
  Future<ProjectBudgetItem> updateExpense(
    String itemId,
    Map<String, dynamic> data,
  );

  /// Soft delete. Undo with [restoreItem].
  Future<void> softDeleteItem(String itemId);

  Future<ProjectBudgetItem> restoreItem(String itemId);

  /// Points a line at a receipt document (`receipt_document_id`).
  Future<ProjectBudgetItem> attachReceipt(String itemId, String documentId);

  /// The store trips of the project, newest first.
  Future<List<ProjectTrip>> trips(String projectId);

  /// The trip for [vendor] on [purchasedOn] (same project), created when it
  /// does not exist yet.
  Future<ProjectTrip> tripFor(
    String projectId, {
    required String vendor,
    required DateTime purchasedOn,
  });

  /// Sets or clears the receipt of a whole trip.
  Future<ProjectTrip> setTripReceipt(String tripId, String? documentId);

  /// Moves planned money between two categories atomically (RPC
  /// `move_budget`). Throws when [from] has less than [amount] planned. Undo
  /// = the same call with [from] and [to] swapped.
  Future<void> moveBudget(
    String projectId, {
    required String from,
    required String to,
    required double amount,
  });

  /// The latest earlier purchase with the same item key ("Bought before ·
  /// $4.28 each"), or null.
  Future<BoughtBefore?> boughtBefore(String projectId, String name);

  /// Re-reads the lines and writes `projects.actual_spent`.
  Future<void> syncActualSpent(String projectId);

  /// Reads a whole receipt photo into lines. NOT BUILT: throws
  /// [UnimplementedError] until the receipt-scan issue lands; the UI hides
  /// the scan row.
  Future<List<ScannedReceiptLine>> scanReceipt(Uint8List imageBytes);
}
