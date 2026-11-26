import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/budget_data.dart';
import '../providers/project_budget_provider.dart';
import '../budget_copy.dart';
import '../widgets/budget/budget_edit_sheet.dart';
import '../widgets/budget/budget_overview_model.dart';
import '../widgets/budget/budget_overview_view.dart';
import '../widgets/budget/budget_page.dart';
import '../widgets/budget/budget_paths.dart';
import '../widgets/budget/budget_state_views.dart';
import '../widgets/budget/budget_top_bar.dart';
import '../widgets/budget/expense/budget_expense_sheet.dart';
import '../widgets/budget/receipt_fly/budget_receipt_fly_host.dart';
import '../widgets/budget_skeleton.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';

/// Budget overview (kit BudgetTimeline 5.9 / BudgetScale 5.10): the total,
/// plan-vs-spend chart and the categories. Tapping a category opens its page.
/// Route: `/projects/:projectId/budget`.
class ProjectBudgetScreen extends ConsumerStatefulWidget {
  const ProjectBudgetScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectBudgetScreen> createState() =>
      _ProjectBudgetScreenState();
}

class _ProjectBudgetScreenState extends ConsumerState<ProjectBudgetScreen> {
  BudgetData? _modelData;
  BudgetOverviewModel? _model;
  final GlobalKey _barKey = GlobalKey();

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(BudgetPaths.project(widget.projectId));
    }
  }

  /// The model of the newest data, and the one on screen: they differ while
  /// a receipt flies (C2) and the bar waits to grow.
  BudgetOverviewModel? _latest;

  BudgetOverviewModel _modelFor(BudgetData data, {required bool holding}) {
    if (!identical(data, _modelData)) {
      _modelData = data;
      _latest = BudgetOverviewModel.from(data, today: DateTime.now());
      if (!holding || _model == null) _model = _latest;
    } else if (!holding) {
      _model = _latest;
    }
    return _model!;
  }

  void _addExpense() =>
      BudgetExpenseSheet.show(context, projectId: widget.projectId);

  void _edit(BudgetData data) =>
      BudgetEditSheet.show(context, projectId: widget.projectId, data: data);

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectBudgetProvider(widget.projectId));
    final data = async.value;
    final failed = data == null && async.hasError;
    return BudgetReceiptFlyHost(
      projectId: widget.projectId,
      trackKey: _barKey,
      targetFraction: () => _latest?.fraction,
      builder: (context, holding) => BudgetPage(
        topBar: BudgetTopBar(
          backLabel: data?.project.name ?? BudgetCopy.budgetTitle,
          onBack: _back,
          actionLabel: data == null ? null : BudgetCopy.edit,
          onAction: data == null ? null : () => _edit(data),
        ),
        onRefresh: () => ref
            .read(projectBudgetProvider(widget.projectId).notifier)
            .refresh(),
        padBody: !failed && !(data?.isEmpty ?? false),
        body: _body(async, data, holding),
      ),
    );
  }

  Widget _body(AsyncValue<BudgetData> async, BudgetData? data, bool holding) {
    if (data == null && async.hasError) {
      return BudgetErrorBody(
        error: async.error!,
        onRetry: () => ref.invalidate(projectBudgetProvider(widget.projectId)),
      );
    }
    if (data != null && data.isEmpty) {
      return BudgetEmptyBody(
        onAddExpense: _addExpense,
        onSetAside: () => _edit(data),
      );
    }
    return AuroraSkeletonSwitcher(
      loading: data == null,
      skeleton: const BudgetSkeleton(),
      child: data == null
          ? const SizedBox.shrink()
          : BudgetOverviewView(
              projectName: data.project.name,
              onHold: data.project.status == 'on_hold',
              model: _modelFor(data, holding: holding),
              barKey: _barKey,
              onOpenCategory: (c) =>
                  context.push(BudgetPaths.category(widget.projectId, c)),
              onAddExpense: _addExpense,
            ),
    );
  }
}
