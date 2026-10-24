import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../budget_copy.dart';
import '../models/project_budget_item.dart';
import '../providers/budget_data.dart';
import '../providers/project_budget_provider.dart';
import '../widgets/budget/budget_actions.dart';
import '../widgets/budget/budget_category_body.dart';
import '../widgets/budget/budget_category_model.dart';
import '../widgets/budget/budget_edit_sheet.dart';
import '../widgets/budget/budget_page.dart';
import '../widgets/budget/budget_paths.dart';
import '../widgets/budget/budget_state_views.dart';
import '../widgets/budget/budget_top_bar.dart';
import '../widgets/budget/expense/budget_expense_sheet.dart';
import '../widgets/budget_skeleton.dart';

/// One budget category: its purchases against its own budget, or the
/// itemized receipt (By trip / By item) for big categories. Cover an overage
/// from the Contingency, add or edit an expense.
/// Route: `/projects/:projectId/budget/category/:category`.
class BudgetCategoryScreen extends ConsumerStatefulWidget {
  const BudgetCategoryScreen({
    super.key,
    required this.projectId,
    required this.category,
  });

  final String projectId;

  /// A `budget_category` enum value (materials, labor, ...).
  final String category;

  @override
  ConsumerState<BudgetCategoryScreen> createState() =>
      _BudgetCategoryScreenState();
}

class _BudgetCategoryScreenState extends ConsumerState<BudgetCategoryScreen> {
  BudgetData? _modelData;
  BudgetCategoryModel? _model;

  static const String _contingency = 'contingency';

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(BudgetPaths.overview(widget.projectId));
    }
  }

  BudgetCategoryModel _modelFor(BudgetData data) {
    if (!identical(data, _modelData)) {
      _modelData = data;
      _model = BudgetCategoryModel.from(
        data,
        widget.category,
        today: DateTime.now(),
      );
    }
    return _model!;
  }

  void _addExpense() => BudgetExpenseSheet.show(
        context,
        projectId: widget.projectId,
        defaultCategory: widget.category,
      );

  void _editLine(ProjectBudgetItem item) => BudgetExpenseSheet.show(
        context,
        projectId: widget.projectId,
        existing: item,
      );

  Future<void> _cover(CoverOffer offer) async {
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!BudgetActions.requireOnline(context, online: online)) return;
    final container = ProviderScope.containerOf(context);
    final notifier =
        ref.read(projectBudgetProvider(widget.projectId).notifier);
    try {
      await notifier.moveBudget(
        from: _contingency,
        to: widget.category,
        amount: offer.amount,
      );
      if (!mounted) return;
      BudgetActions.movedUndo(
        context,
        container: container,
        projectId: widget.projectId,
        from: _contingency,
        to: widget.category,
        amount: offer.amount,
      );
    } catch (_) {
      if (mounted) SnackbarService.showError(context, BudgetCopy.moveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectBudgetProvider(widget.projectId));
    final data = async.value;
    final model = data == null ? null : _modelFor(data);
    final receipt = model?.receiptMode ?? false;
    return BudgetPage(
      topBar: BudgetTopBar(
        backLabel: BudgetCopy.backToBudget,
        onBack: _back,
        actionLabel: model == null
            ? null
            : receipt
                ? BudgetCopy.add
                : BudgetCopy.edit,
        onAction: model == null
            ? null
            : receipt
                ? _addExpense
                : () => BudgetEditSheet.show(
                      context,
                      projectId: widget.projectId,
                      data: data!,
                    ),
      ),
      onRefresh: () =>
          ref.read(projectBudgetProvider(widget.projectId).notifier).refresh(),
      padBody: data != null,
      body: _body(async, data, model),
    );
  }

  Widget _body(
    AsyncValue<BudgetData> async,
    BudgetData? data,
    BudgetCategoryModel? model,
  ) {
    if (data == null || model == null) {
      if (async.hasError) {
        return BudgetErrorBody(
          error: async.error!,
          onRetry: () => ref.invalidate(projectBudgetProvider(widget.projectId)),
        );
      }
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.aurora.of(AuroraSpacing.screenPadH),
        ),
        child: const BudgetSkeleton(),
      );
    }
    return BudgetCategoryBody(
      model: model,
      projectName: data.project.name,
      trips: data.trips,
      onEditLine: _editLine,
      onAddExpense: _addExpense,
      onCover: () => _cover(model.cover!),
    );
  }
}
