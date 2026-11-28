import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_form_section.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../../services/providers/service_providers.dart';
import '../../budget_copy.dart';
import '../../budget_format.dart';
import '../../models/project_budget_item.dart';
import '../../providers/budget_data.dart';
import '../../providers/project_budget_provider.dart';
import '../../services/project_budget_service.dart';
import '../../../../core/widgets/aurora/save_flow.dart';
import 'budget_actions.dart';
import 'receipt_fly/budget_receipt_fly.dart';
import 'budget_sheet_header.dart';
import 'expense/budget_money_field.dart';

/// "Edit budget." sheet body: the project's total and the money set aside for
/// each category. Saves only what changed.
class BudgetEditForm extends ConsumerStatefulWidget {
  const BudgetEditForm({
    super.key,
    required this.projectId,
    required this.data,
    required this.onClose,
  });

  final String projectId;

  /// The budget as it is when the sheet opens.
  final BudgetData data;
  final VoidCallback onClose;

  @override
  ConsumerState<BudgetEditForm> createState() => _BudgetEditFormState();
}

class _BudgetEditFormState extends ConsumerState<BudgetEditForm> {
  late final TextEditingController _total;
  late final Map<String, TextEditingController> _planned;
  SaveStatus _status = SaveStatus.idle;

  @override
  void initState() {
    super.initState();
    final s = widget.data.summary;
    _total = TextEditingController(text: _text(s.total));
    _planned = {
      for (final c in BudgetCategories.kit)
        c: TextEditingController(
          text: _text(widget.data.line(c)?.planned ?? 0),
        ),
    };
  }

  @override
  void dispose() {
    _total.dispose();
    for (final c in _planned.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(double v) => v <= 0 ? '' : BudgetFormat.field(v);

  Future<void> _save() async {
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!BudgetActions.requireOnline(context, online: online)) return;
    final notifier = ref.read(projectBudgetProvider(widget.projectId).notifier);
    final changed = <String, double>{};
    for (final e in _planned.entries) {
      final next = ProjectBudgetService.round2(
        BudgetFormat.parse(e.value.text),
      );
      final was = widget.data.line(e.key)?.planned ?? 0;
      if (next != ProjectBudgetService.round2(was)) changed[e.key] = next;
    }
    final total = ProjectBudgetService.round2(BudgetFormat.parse(_total.text));
    final totalChanged =
        total != ProjectBudgetService.round2(widget.data.summary.total);
    final route = ModalRoute.of(context);
    final fly = ref.read(budgetReceiptFlyProvider);
    // C2: the overview keeps its old bar until the sheet has closed.
    final holding = fly.hold(widget.projectId);
    var closed = false;
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          await notifier.saveBudget(
            total: totalChanged && total > 0 ? total : null,
            planned: changed,
          );
          return SaveOutcome.saved;
        },
        onDone: () {
          closed = true;
          widget.onClose();
          if (holding) afterClosed(route?.animation, fly.release);
        },
      );
    } catch (_) {
      if (!mounted) return;
      SnackbarService.showError(context, BudgetCopy.saveFailed);
    } finally {
      if (holding && !closed) fly.release();
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraSpacing.screenPadH);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: BudgetSheetHeader(
            title: BudgetCopy.editSheetTitle,
            canSave: true,
            status: _status,
            onCancel: widget.onClose,
            onSave: _save,
          ),
        ),
        const Divider(
          height: AuroraBorders.hairline,
          thickness: AuroraBorders.hairline,
          color: AuroraColors.inkBorder,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              side,
              a.of(AuroraSpacing.space8),
              side,
              a.of(AuroraSpacing.space10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BudgetMoneyField(
                  label: BudgetCopy.totalBudgetLabel,
                  controller: _total,
                  onChanged: (_) {},
                ),
                AuroraFormSection(
                  title: BudgetCopy.categoriesSection,
                  children: [
                    for (final e in _planned.entries)
                      BudgetMoneyField(
                        label: BudgetCategories.kitLabel(e.key),
                        controller: e.value,
                        onChanged: (_) {},
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
