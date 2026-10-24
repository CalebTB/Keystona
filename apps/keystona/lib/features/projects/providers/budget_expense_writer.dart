import '../models/project_budget_item.dart';
import '../models/project_trip.dart';
import '../repositories/project_budget_repository.dart';
import 'budget_expense_draft.dart';

/// A saved expense and the store trip it joined (if any).
class SavedExpense {
  const SavedExpense(this.item, this.trip);

  final ProjectBudgetItem item;
  final ProjectTrip? trip;
}

/// Turns an [ExpenseDraft] into repository writes: the store trip first
/// (a line with a store name joins the trip for that store and day), then
/// the line, then the receipt. Plain Dart, so it runs without Flutter and
/// outlives a closed screen (Undo uses it after the form is gone).
class BudgetExpenseWriter {
  const BudgetExpenseWriter(this._repo, this.projectId);

  final ProjectBudgetRepository _repo;
  final String projectId;

  Future<SavedExpense> add(
    ExpenseDraft draft, {
    String? receiptDocumentId,
  }) async {
    final trip = await _tripFor(draft);
    var item = await _repo.addExpense(
      projectId,
      name: draft.name,
      category: draft.category,
      amount: draft.amount,
      phaseId: draft.phaseId,
      quantity: draft.quantity,
      unit: draft.unit,
      unitPrice: draft.unitPrice,
      isReturn: draft.isReturn,
      isFee: draft.isFee,
      vendor: draft.hasVendor ? draft.vendor!.trim() : null,
      purchasedOn: draft.purchasedOn,
      isPaid: draft.isPaid,
      estimatedCost: draft.estimatedCost,
      tripId: trip?.id,
      receiptDocumentId: trip == null ? receiptDocumentId : null,
    );
    var savedTrip = trip;
    if (trip != null && receiptDocumentId != null) {
      savedTrip = await _repo.setTripReceipt(trip.id, receiptDocumentId);
    }
    return SavedExpense(item, savedTrip);
  }

  Future<SavedExpense> update(
    ProjectBudgetItem existing,
    ExpenseDraft draft, {
    String? receiptDocumentId,
  }) async {
    final trip = await _tripFor(draft);
    final item = await _repo.updateExpense(
      existing.id,
      draft.toUpdate(
        tripId: trip?.id,
        receiptDocumentId: trip == null ? receiptDocumentId : null,
      ),
    );
    var savedTrip = trip;
    if (trip != null && receiptDocumentId != null) {
      savedTrip = await _repo.setTripReceipt(trip.id, receiptDocumentId);
    }
    return SavedExpense(item, savedTrip);
  }

  Future<ProjectTrip?> _tripFor(ExpenseDraft draft) {
    if (!draft.hasVendor) return Future.value();
    return _repo.tripFor(
      projectId,
      vendor: draft.vendor!.trim(),
      purchasedOn: draft.purchasedOn,
    );
  }
}
