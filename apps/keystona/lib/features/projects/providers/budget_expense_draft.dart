/// The fields of one expense as the form collects them. Amounts are positive;
/// [isReturn] flips the sign when it is stored.
class ExpenseDraft {
  const ExpenseDraft({
    required this.name,
    required this.category,
    required this.amount,
    required this.purchasedOn,
    this.phaseId,
    this.quantity,
    this.unit,
    this.unitPrice,
    this.isReturn = false,
    this.isFee = false,
    this.vendor,
    this.isPaid = true,
    this.estimatedCost,
  });

  final String name;
  final String category;
  final double amount;
  final DateTime purchasedOn;
  final String? phaseId;
  final double? quantity;
  final String? unit;
  final double? unitPrice;
  final bool isReturn;
  final bool isFee;
  final String? vendor;
  final bool isPaid;
  final double? estimatedCost;

  /// Whether the line belongs on a store trip (it has a store name).
  bool get hasVendor => vendor != null && vendor!.trim().isNotEmpty;

  /// Columns for `updateExpense` (snake_case; the signed `actual_cost`).
  /// Null values clear their column.
  Map<String, dynamic> toUpdate({String? tripId, String? receiptDocumentId}) => {
        'name': name,
        'category': category,
        'actual_cost': isReturn ? -amount.abs() : amount,
        'estimated_cost': estimatedCost,
        'phase_id': phaseId,
        'quantity': quantity,
        'unit': unit,
        'unit_price': unitPrice,
        'is_return': isReturn,
        'is_fee': isFee,
        'vendor': hasVendor ? vendor!.trim() : null,
        'purchased_on': purchasedOn,
        'is_paid': isPaid,
        'trip_id': tripId,
        'receipt_document_id': ?receiptDocumentId,
      };
}
