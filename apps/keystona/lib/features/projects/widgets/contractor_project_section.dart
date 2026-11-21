import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/snackbar_service.dart';
import '../contractors_copy.dart';
import '../models/project_contractor.dart';
import '../models/project_payment.dart';
import '../models/project_phase.dart';
import '../presenters/contractor_presenter.dart';
import '../presenters/projdoc_format.dart';
import '../project_people_routes.dart';
import '../providers/project_budget_provider.dart';
import '../providers/project_budget_repository_provider.dart';
import '../providers/project_contractors_provider.dart';
import 'contractor_expense_sheet.dart';
import 'contractor_payment_row.dart';
import 'contractor_payment_sheet.dart';
import 'contractor_project_card.dart';
import 'contractor_section.dart';
import 'projdoc_online.dart';
import '../../../core/theme/aurora_motion.dart';

/// "On this project": the contractor's phase, the payment schedule with
/// "Mark balance paid", and "Other payment" (an expense, not a contract
/// payment). Owns the payment interactions.
class ContractorProjectSection extends ConsumerStatefulWidget {
  const ContractorProjectSection({
    super.key,
    required this.projectId,
    required this.contractor,
    required this.phases,
    required this.payments,
    required this.money,
  });

  final String projectId;
  final ProjectContractor contractor;
  final List<ProjectPhase> phases;

  /// This contractor's payments, due date first.
  final List<ProjectPayment> payments;
  final ContractorMoney money;

  @override
  ConsumerState<ContractorProjectSection> createState() =>
      _ContractorProjectSectionState();
}

class _ContractorProjectSectionState
    extends ConsumerState<ContractorProjectSection> {
  /// The payment marked paid during this visit; its button turns to Undo.
  String? _justPaidId;

  ProjectContractorsNotifier get _notifier =>
      ref.read(projectContractorsProvider(widget.projectId).notifier);

  bool _online() =>
      ProjdocOnline.ensure(context, ref, ContractorsCopy.needsConnection);

  void _failed() {
    if (mounted) SnackbarService.showError(context, ContractorsCopy.saveFailed);
  }

  Future<void> _markPaid(ProjectPayment p) async {
    if (!_online()) return;
    try {
      await _notifier.markPaid(p.id);
      if (!mounted) return;
      setState(() => _justPaidId = p.id);
    } catch (_) {
      _failed();
    }
  }

  Future<void> _undoPaid(String id) async {
    if (!_online()) return;
    try {
      await _notifier.markUnpaid(id);
      if (mounted) setState(() => _justPaidId = null);
    } catch (_) {
      _failed();
    }
  }

  Future<void> _openPayment({ProjectPayment? existing}) async {
    if (!_online()) return;
    final notifier = _notifier;
    final contractorId = widget.contractor.id;
    final messenger = context;
    await ContractorPaymentSheet.show(
      context,
      existing: existing,
      suggestedLabel: existing != null
          ? existing.label
          : (widget.payments.isEmpty
                ? ContractorsCopy.deposit
                : ContractorsCopy.balance),
      onSave: (v) async {
        try {
          if (existing == null) {
            await notifier.addPayment(
              contractorId,
              label: v.label,
              amount: v.amount,
              dueOn: v.dueOn,
              paidOn: v.paidOn,
              method: v.method,
            );
          } else {
            await notifier.editPayment(existing.id, {
              'label': v.label,
              'amount': v.amount,
              'due_on': v.dueOn,
              'paid_on': v.paidOn,
              'method': v.method,
            });
          }
          return true;
        } catch (_) {
          _failed();
          return false;
        }
      },
      onDelete: existing == null
          ? null
          : () async {
              try {
                final removed = await notifier.deletePayment(existing.id);
                if (messenger.mounted) {
                  SnackbarService.showUndo(
                    messenger,
                    message: ContractorsCopy.paymentDeletedSnack(removed.label),
                    duration: AuroraMotion.undoDelete,
                    onUndo: () => notifier.restorePayment(removed),
                  );
                }
                return true;
              } catch (_) {
                _failed();
                return false;
              }
            },
    );
  }

  Future<void> _otherPayment() async {
    if (!_online()) return;
    final c = widget.contractor;
    final title = ContractorPresenter.title(c);
    final repo = ref.read(projectBudgetRepositoryProvider);
    await ContractorExpenseSheet.show(
      context,
      suggestedName: ContractorsCopy.expenseDefaultName(title),
      onSave: (v) async {
        try {
          await repo.addExpense(
            widget.projectId,
            name: v.name,
            category: 'labor',
            amount: v.amount,
            vendor: title,
            phaseId: c.phaseId,
            purchasedOn: v.on,
            isPaid: v.paid,
          );
          if (mounted) {
            ref.invalidate(projectBudgetProvider(widget.projectId));
            ref.invalidate(projectBudgetSummaryProvider(widget.projectId));
            SnackbarService.showSuccess(
              context,
              ContractorsCopy.expenseSaved(ProjdocFormat.money(v.amount)),
            );
          }
          return true;
        } catch (_) {
          _failed();
          return false;
        }
      },
    );
  }

  String _meta(ProjectPayment p) {
    if (p.paidOn != null) {
      return ContractorsCopy.paidMeta(
        ProjdocFormat.shortDate(p.paidOn!),
        p.method?.toUpperCase(),
      );
    }
    return p.dueOn == null
        ? ContractorsCopy.noDate
        : ContractorsCopy.dueMeta(ProjdocFormat.shortDate(p.dueOn!));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.contractor;
    final phase = ContractorPresenter.phaseOf(c, widget.phases);
    final role = c.role?.trim();
    final line = [
      phase?.name ?? ContractorsCopy.noPhase,
      if (role != null && role.isNotEmpty) role,
    ].join(' · ');
    final justPaid = _justPaidId == null
        ? null
        : widget.payments.where((p) => p.id == _justPaidId).firstOrNull;
    final next = ContractorPresenter.nextUnpaid(widget.payments);
    final undo = justPaid != null && justPaid.isPaid;
    final money = widget.money;
    return ContractorSection(
      label: ContractorsCopy.onThisProject,
      child: ContractorProjectCard(
        phaseLine: line,
        dateRange: phase == null
            ? null
            : ProjdocFormat.range(
                phase.actualStartDate ?? phase.plannedStartDate,
                phase.actualEndDate ?? phase.plannedEndDate,
              ),
        onPhaseTap: phase == null
            ? null
            : () => context.push(ProjectPeopleRoutes.phases(widget.projectId)),
        paidText: ProjdocFormat.money(money.paid),
        ofText: money.hasTotal
            ? ContractorsCopy.ofPaid(ProjdocFormat.money(money.total))
            : ContractorsCopy.paidWord,
        fraction: money.fraction,
        paidInFull: money.paidInFull,
        payments: [
          for (final p in widget.payments)
            ContractorPaymentRow(
              label: p.label,
              meta: _meta(p),
              amount: ProjdocFormat.money(p.amount),
              paid: p.isPaid,
              noReceipt: p.receiptDocumentId == null,
              onTap: () => _openPayment(existing: p),
            ),
        ],
        primaryLabel: undo
            ? ContractorsCopy.undo
            : (next == null ? null : ContractorsCopy.markLabelPaid(next.label)),
        primaryIsUndo: undo,
        onPrimary: undo
            ? () => _undoPaid(justPaid.id)
            : (next == null ? null : () => _markPaid(next)),
        onAddPayment: _openPayment,
        onOtherPayment: _otherPayment,
      ),
    );
  }
}
