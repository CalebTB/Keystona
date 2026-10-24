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
import '../widgets/budget_skeleton.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';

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

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(BudgetPaths.project(widget.projectId));
    }
  }

  BudgetOverviewModel _modelFor(BudgetData data) {
    if (!identical(data, _modelData)) {
      _modelData = data;
      _model = BudgetOverviewModel.from(data, today: DateTime.now());
    }
    return _model!;
  }

  void _addExpense() =>
      BudgetExpenseSheet.show(context, projectId: widget.projectId);

  void _edit(BudgetData data) => BudgetEditSheet.show(
        context,
        projectId: widget.projectId,
        data: data,
      );

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectBudgetProvider(widget.projectId));
    final data = async.value;
    return BudgetPage(
      topBar: BudgetTopBar(
        backLabel: data?.project.name ?? BudgetCopy.budgetTitle,
        onBack: _back,
        actionLabel: data == null ? null : BudgetCopy.edit,
        onAction: data == null ? null : () => _edit(data),
      ),
      onRefresh: () =>
          ref.read(projectBudgetProvider(widget.projectId).notifier).refresh(),
      padBody: data != null,
      body: _body(async, data),
    );
  }

  Widget _body(AsyncValue<BudgetData> async, BudgetData? data) {
    if (data == null) {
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
    if (data.isEmpty) {
      return BudgetEmptyBody(
        onAddExpense: _addExpense,
        onSetAside: () => _edit(data),
      );
    }
    return BudgetOverviewView(
      projectName: data.project.name,
      onHold: data.project.status == 'on_hold',
      model: _modelFor(data),
      onOpenCategory: (c) =>
          context.push(BudgetPaths.category(widget.projectId, c)),
      onAddExpense: _addExpense,
    );
  }
}
