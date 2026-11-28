import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/widgets/aurora/save_flow.dart';
import '../../../../../core/widgets/snackbar_service.dart';
import '../../../../../services/providers/service_providers.dart';
import '../../../budget_copy.dart';
import '../../../providers/budget_data.dart';
import '../../../providers/budget_expense_writer.dart';
import '../../../providers/budget_receipt_uploader.dart';
import '../../../providers/project_budget_provider.dart';
import '../budget_actions.dart';
import '../receipt_fly/budget_receipt_fly.dart';
import 'budget_expense_fields.dart';
import 'budget_expense_form.dart';

/// Save and Delete of the expense form: the full save (arch, Saved, close),
/// then the Undo snackbar and the bar's growth (or the receipt flight) once
/// the sheet is gone. Split from the form so each file stays small.
mixin BudgetExpenseSubmit on ConsumerState<BudgetExpenseForm> {
  BudgetExpenseFields get fields;
  File? get photo;

  bool saving = false;
  SaveStatus status = SaveStatus.idle;

  /// The budget as it was when Save (or Delete) was pressed; the total card
  /// reads its category line from here so the write that is already in the
  /// overview's data is not counted a second time.
  BudgetData? base;
  final GlobalKey thumbKey = GlobalKey();

  /// Where the receipt thumbnail is on screen now (C2 flies from it).
  Rect? _thumbRect() {
    final box = thumbKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> save() async {
    if (!fields.isValid || saving) return;
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!BudgetActions.requireOnline(context, online: online)) return;
    final container = ProviderScope.containerOf(context);
    final notifier = ref.read(projectBudgetProvider(widget.projectId).notifier);
    final uploader = ref.read(budgetReceiptUploaderProvider);
    final fly = ref.read(budgetReceiptFlyProvider);
    final route = ModalRoute.of(context);
    final draft = fields.toDraft();
    final existing = widget.existing;
    final photo = this.photo;
    // C2: the thumbnail's place is read before anything can close the sheet.
    final from = photo == null ? null : _thumbRect();
    // The overview keeps its old bar until the sheet has fully closed (and
    // the receipt, if any, has landed).
    final holding = fly.hold(widget.projectId);
    // The total card keeps the category as it was when Save was pressed: the
    // write lands in the overview's data before the sheet closes.
    base = ref.read(projectBudgetProvider(widget.projectId)).value;
    var closed = false;
    setState(() => saving = true);

    try {
      String? documentId;
      var receiptFailed = false;
      SavedExpense? saved;
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => status = s);
        },
        save: () async {
          if (photo != null) {
            try {
              documentId = await uploader.upload(photo, name: _receiptName());
            } catch (_) {
              receiptFailed = true;
            }
          }
          saved = existing == null
              ? await notifier.addExpense(draft, receiptDocumentId: documentId)
              : await notifier.updateExpense(
                  existing,
                  draft,
                  receiptDocumentId: documentId,
                );
          return SaveOutcome.saved;
        },
        // After "Saved" has played: close, then, once the sheet is gone, the
        // snackbars and the receipt flight (or the bar's growth).
        onDone: () {
          closed = true;
          final item = saved!.item;
          final flight = !receiptFailed && documentId != null && from != null
              ? BudgetReceiptFlight(
                  projectId: widget.projectId,
                  file: photo!,
                  from: from,
                )
              : null;
          if (flight != null) {
            unawaited(
              precacheImage(
                ResizeImage(
                  FileImage(photo!),
                  width: AuroraMotionBudgetFly.snapshotCacheWidth,
                ),
                context,
                onError: (_, _) {},
              ),
            );
          }
          final sheet = context;
          widget.onClose();
          afterClosed(route?.animation, () {
            if (sheet.mounted) {
              if (receiptFailed) {
                SnackbarService.showWarning(sheet, BudgetCopy.receiptFailed);
              } else if (existing == null) {
                BudgetActions.addedUndo(
                  sheet,
                  container: container,
                  item: item,
                );
              }
            }
            if (!holding) return;
            if (flight != null) {
              fly.launch(flight);
            } else {
              fly.release();
            }
          });
        },
      );
    } catch (_) {
      base = null;
      if (!mounted) return;
      setState(() => saving = false);
      SnackbarService.showError(context, BudgetCopy.expenseSaveFailed);
    } finally {
      // Every way out before the sheet closed ends the hold.
      if (holding && !closed) fly.release();
    }
  }

  String _receiptName() {
    final vendor = fields.vendor.trim();
    final what = vendor.isEmpty ? fields.name.trim() : vendor;
    return BudgetCopy.receiptName(what);
  }

  Future<void> delete() async {
    final item = widget.existing;
    if (item == null || saving) return;
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!BudgetActions.requireOnline(context, online: online)) return;
    final container = ProviderScope.containerOf(context);
    final notifier = ref.read(projectBudgetProvider(widget.projectId).notifier);
    final fly = ref.read(budgetReceiptFlyProvider);
    final route = ModalRoute.of(context);
    final holding = fly.hold(widget.projectId);
    base = ref.read(projectBudgetProvider(widget.projectId)).value;
    setState(() => saving = true);
    try {
      await notifier.deleteExpense(item);
      if (!mounted) {
        if (holding) fly.release();
        return;
      }
      final sheet = context;
      widget.onClose();
      afterClosed(route?.animation, () {
        if (sheet.mounted) {
          BudgetActions.deletedUndo(sheet, container: container, item: item);
        }
        if (holding) fly.release();
      });
    } catch (_) {
      if (holding) fly.release();
      base = null;
      if (!mounted) return;
      setState(() => saving = false);
      SnackbarService.showError(context, BudgetCopy.deleteFailed);
    }
  }
}
