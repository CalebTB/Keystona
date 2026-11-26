import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../../../core/widgets/aurora/aurora_swipe_delete.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../../services/providers/service_providers.dart';
import '../../budget_copy.dart';
import '../../models/project_budget_item.dart';
import '../../providers/project_budget_provider.dart';
import 'budget_actions.dart';
import 'budget_expense_row.dart';

/// A category's purchases in one bordered list. A row swipes left to delete
/// (B9) through the same path as "Delete this expense" in the edit sheet:
/// the row leaves at once, "Deleted X" offers Undo for ten seconds, and the
/// row comes back if the delete fails. A row that appears (a saved expense,
/// Undo) grows in and flashes lime (B4).
class BudgetExpenseList extends ConsumerStatefulWidget {
  const BudgetExpenseList({
    super.key,
    required this.projectId,
    required this.items,
    required this.onOpen,
  });

  final String projectId;
  final List<ProjectBudgetItem> items;
  final ValueChanged<ProjectBudgetItem> onOpen;

  @override
  ConsumerState<BudgetExpenseList> createState() => _BudgetExpenseListState();
}

class _BudgetExpenseListState extends ConsumerState<BudgetExpenseList> {
  /// Lines swiped away here, hidden at once while the server catches up.
  final Set<String> _hidden = <String>{};

  /// Rows that already slid out by hand: their exit starts at the collapse.
  final Set<Object> _slidOut = <Object>{};

  /// The row that leads: the one that appeared last.
  String? _flashId;

  @override
  void didUpdateWidget(BudgetExpenseList old) {
    super.didUpdateWidget(old);
    final before = {for (final i in old.items) i.id};
    final added = [
      for (final i in widget.items)
        if (!before.contains(i.id)) i.id,
    ];
    if (added.isNotEmpty) _flashId = added.first;
  }

  Future<bool> _confirm() async {
    final online = ref.read(isOnlineProvider).value ?? true;
    return BudgetActions.requireOnline(context, online: online);
  }

  Future<void> _onDeleted(ProjectBudgetItem item) async {
    final container = ProviderScope.containerOf(context);
    final notifier = ref.read(projectBudgetProvider(widget.projectId).notifier);
    setState(() {
      _hidden.add(item.id);
      _slidOut.add(item.id);
      _flashId = null;
    });
    try {
      await notifier.deleteExpense(item);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hidden.remove(item.id);
        _slidOut.remove(item.id);
      });
      SnackbarService.showError(context, BudgetCopy.deleteFailed);
      return;
    }
    if (!mounted) return;
    setState(() => _hidden.remove(item.id));
    BudgetActions.deletedUndo(context, container: container, item: item);
  }

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (final item in widget.items)
        if (!_hidden.contains(item.id)) item,
    ];
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.hairline,
        ),
      ),
      child: ClipRRect(
        borderRadius: AuroraRadius.xl,
        child: AuroraAnimatedRows<ProjectBudgetItem>(
          items: visible,
          keyOf: (item) => item.id,
          flashKey: _flashId,
          slidOutKeys: _slidOut,
          divider: const Divider(
            height: AuroraBorders.hairline,
            thickness: AuroraBorders.hairline,
            color: AuroraColors.inkBorder,
          ),
          builder: (context, item) => AuroraSwipeToDelete(
            key: ValueKey(item.id),
            confirm: _confirm,
            onDeleted: () => _onDeleted(item),
            child: BudgetExpenseRow(
              item: item,
              onTap: () => widget.onOpen(item),
            ),
          ),
        ),
      ),
    );
  }
}
