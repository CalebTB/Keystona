// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_payment.freezed.dart';
part 'project_payment.g.dart';

/// A scheduled or made payment to a contractor on a project (deposit,
/// balance, other) - `project_contractor_payments`.
///
/// Payments are NOT budget items: the budget counts what was bought; this
/// tracks what a contractor was paid. An "Other payment" from the contractor
/// screen is an expense (budget item), not a row here.
@freezed
abstract class ProjectPayment with _$ProjectPayment {
  const ProjectPayment._();

  const factory ProjectPayment({
    required String id,
    required String projectId,
    required String projectContractorId,
    required String userId,
    required String label,
    required double amount,
    DateTime? dueOn,
    DateTime? paidOn,

    /// Free text ("Zelle", "check").
    String? method,
    String? receiptDocumentId,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProjectPayment;

  factory ProjectPayment.fromJson(Map<String, dynamic> json) =>
      _$ProjectPaymentFromJson(json);

  bool get isPaid => paidOn != null;
}
