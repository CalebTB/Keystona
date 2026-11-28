import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../../core/widgets/aurora/save_flow.dart';
import '../../../../../core/widgets/error_view.dart';
import '../../../../../core/widgets/photo_picker.dart';
import '../../../../../core/widgets/snackbar_service.dart';
import '../../../../../services/providers/service_providers.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import '../../../models/project_budget_summary.dart';
import '../../../providers/budget_data.dart';
import '../../../providers/budget_expense_writer.dart';
import '../../../providers/budget_receipt_uploader.dart';
import '../../../providers/project_budget_provider.dart';
import '../../../providers/project_budget_repository_provider.dart';
import '../../../services/project_plan_service.dart';
import '../budget_actions.dart';
import '../receipt_fly/budget_receipt_fly.dart';
import 'budget_bought_before.dart';
import 'budget_expense_controllers.dart';
import 'budget_expense_cost_section.dart';
import 'budget_expense_estimate_section.dart';
import 'budget_expense_fields.dart';
import '../budget_sheet_header.dart';
import 'budget_expense_item_section.dart';
import 'budget_expense_paid_section.dart';

/// The add / edit expense form (kit AddExpense): header, then the item, cost,
/// paid & receipt and estimate sections. Used inside the sheet and the
/// full-screen route; [onClose] dismisses whichever hosts it, using its own
/// context.
class BudgetExpenseForm extends ConsumerStatefulWidget {
  const BudgetExpenseForm({
    super.key,
    required this.projectId,
    required this.onClose,
    this.existing,
    this.defaultCategory,
  });

  final String projectId;
  final VoidCallback onClose;

  /// The line being edited; null adds a new one.
  final ProjectBudgetItem? existing;

  /// Category chip selected first (the category screen passes its own).
  final String? defaultCategory;

  @override
  ConsumerState<BudgetExpenseForm> createState() => _BudgetExpenseFormState();
}

class _BudgetExpenseFormState extends ConsumerState<BudgetExpenseForm> {
  late final BudgetExpenseFields _fields;
  late final BudgetExpenseControllers _controllers;
  Timer? _debounce;
  BoughtBefore? _before;
  File? _photo;
  bool _saving = false;
  SaveStatus _status = SaveStatus.idle;

  /// The budget as it was when Save (or Delete) was pressed; the total card
  /// reads its category line from here so the write that is already in the
  /// overview's data is not counted a second time.
  BudgetData? _base;
  bool _estimateOpen = false;
  final GlobalKey _thumbKey = GlobalKey();

  /// Most recent stores offered as chips.
  static const int _recentVendorCount = 3;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _fields = item != null
        ? BudgetExpenseFields.fromItem(item)
        : BudgetExpenseFields(
            category: widget.defaultCategory ?? BudgetUnits.categories.first,
            date: ProjectPlanService.dateOnly(DateTime.now()),
          );
    _controllers = BudgetExpenseControllers(_fields);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controllers.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
    _scheduleLookup();
  }

  /// The name the last lookup ran for.
  String _lookedUp = '';

  void _scheduleLookup() {
    final name = _fields.name.trim();
    if (_editing || name == _lookedUp) return;
    _lookedUp = name;
    _debounce?.cancel();
    if (name.isEmpty) {
      if (_before != null) setState(() => _before = null);
      return;
    }
    final repo = ref.read(projectBudgetRepositoryProvider);
    _debounce = Timer(AuroraMotion.searchDebounce, () async {
      try {
        final found = await repo.boughtBefore(widget.projectId, name);
        if (mounted) setState(() => _before = found);
      } catch (_) {
        // The suggestion is optional.
      }
    });
  }

  void _useBefore() {
    final offer = BoughtBeforeOffer.from(_before);
    if (offer == null) return;
    _fields
      ..mode = CostMode.quantity
      ..price = BudgetFormat.field(offer.unitPrice)
      ..unit = offer.unit;
    _controllers.price.text = _fields.price;
    if (offer.vendor.isNotEmpty) {
      _fields.vendor = offer.vendor;
      _controllers.vendor.text = offer.vendor;
    }
    setState(() {});
  }

  Future<void> _takePhoto() async {
    try {
      final file = await PhotoPicker.pickFromCamera();
      if (file != null && mounted) setState(() => _photo = file);
    } catch (_) {
      if (mounted) SnackbarService.showError(context, BudgetCopy.cameraFailed);
    }
  }

  /// Where the receipt thumbnail is on screen now (C2 flies from it).
  Rect? _thumbRect() {
    final box = _thumbKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _save() async {
    if (!_fields.isValid || _saving) return;
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!BudgetActions.requireOnline(context, online: online)) return;
    final container = ProviderScope.containerOf(context);
    final notifier = ref.read(projectBudgetProvider(widget.projectId).notifier);
    final uploader = ref.read(budgetReceiptUploaderProvider);
    final fly = ref.read(budgetReceiptFlyProvider);
    final route = ModalRoute.of(context);
    final draft = _fields.toDraft();
    final existing = widget.existing;
    final photo = _photo;
    // C2: the thumbnail's place is read before anything can close the sheet.
    final from = photo == null ? null : _thumbRect();
    // The overview keeps its old bar until the sheet has fully closed (and
    // the receipt, if any, has landed).
    final holding = fly.hold(widget.projectId);
    // The total card keeps the category as it was when Save was pressed: the
    // write lands in the overview's data before the sheet closes.
    _base = ref.read(projectBudgetProvider(widget.projectId)).value;
    var closed = false;
    setState(() => _saving = true);

    try {
      String? documentId;
      var receiptFailed = false;
      SavedExpense? saved;
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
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
      _base = null;
      if (!mounted) return;
      setState(() => _saving = false);
      SnackbarService.showError(context, BudgetCopy.expenseSaveFailed);
    } finally {
      // Every way out before the sheet closed ends the hold.
      if (holding && !closed) fly.release();
    }
  }

  String _receiptName() {
    final vendor = _fields.vendor.trim();
    final what = vendor.isEmpty ? _fields.name.trim() : vendor;
    return BudgetCopy.receiptName(what);
  }

  Future<void> _delete() async {
    final item = widget.existing;
    if (item == null || _saving) return;
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!BudgetActions.requireOnline(context, online: online)) return;
    final container = ProviderScope.containerOf(context);
    final notifier = ref.read(projectBudgetProvider(widget.projectId).notifier);
    final fly = ref.read(budgetReceiptFlyProvider);
    final route = ModalRoute.of(context);
    final holding = fly.hold(widget.projectId);
    _base = ref.read(projectBudgetProvider(widget.projectId)).value;
    setState(() => _saving = true);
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
      _base = null;
      if (!mounted) return;
      setState(() => _saving = false);
      SnackbarService.showError(context, BudgetCopy.deleteFailed);
    }
  }

  List<String> _recentVendors(BudgetData data) {
    final seen = <String>[];
    for (final i in data.items) {
      final v = i.vendor?.trim();
      if (v != null && v.isNotEmpty && !seen.contains(v)) seen.add(v);
      if (seen.length == _recentVendorCount) break;
    }
    return seen;
  }

  bool _receiptSaved(BudgetData data) {
    final item = widget.existing;
    if (item == null) return false;
    if (item.receiptDocumentId != null) return true;
    for (final t in data.trips) {
      if (t.id == item.tripId) return t.receiptDocumentId != null;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectBudgetProvider(widget.projectId));
    final data = async.value;
    final a = context.aurora;
    final side = a.of(AuroraSpacing.screenPadH);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: side),
          child: BudgetSheetHeader(
            title: _editing
                ? BudgetCopy.editExpenseTitle
                : BudgetCopy.newExpenseTitle,
            canSave: _fields.isValid && data != null,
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
          child: data == null
              ? _Pending(
                  failed: async.hasError,
                  onRetry: () =>
                      ref.invalidate(projectBudgetProvider(widget.projectId)),
                )
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    side,
                    a.of(AuroraSpacing.space8),
                    side,
                    a.of(AuroraSpacing.space10),
                  ),
                  child: _body(data),
                ),
        ),
      ],
    );
  }

  Widget _body(BudgetData data) {
    final a = context.aurora;
    final offer = _fields.price.trim().isEmpty && !_editing
        ? BoughtBeforeOffer.from(_before)
        : null;
    final line = (_base ?? data).line(_fields.category);
    final tripsHelp = data.trips.isEmpty
        ? null
        : BudgetCopy.tripsWithReceipt(data.tripsWithReceipt, data.trips.length);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BudgetExpenseItemSection(
          fields: _fields,
          controllers: _controllers,
          phases: data.phases,
          boughtBefore: offer,
          onUseBefore: _useBefore,
          onChanged: _changed,
        ),
        BudgetExpenseCostSection(
          fields: _fields,
          controllers: _controllers,
          categoryLine: line,
          editing: widget.existing,
          priceHelp: BudgetExpenseCostSection.helpFor(
            typed: _fields.unitPrice,
            before: _before,
          ),
          onChanged: _changed,
        ),
        BudgetExpensePaidSection(
          fields: _fields,
          controllers: _controllers,
          recentVendors: _recentVendors(data),
          hasPhoto: _photo != null,
          alreadySaved: _receiptSaved(data),
          thumbKey: _thumbKey,
          tripsHelp: tripsHelp,
          onTakePhoto: _takePhoto,
          onRemovePhoto: () => setState(() => _photo = null),
          onChanged: _changed,
        ),
        SizedBox(height: a.of(AuroraSpacing.formSection)),
        BudgetExpenseEstimateSection(
          fields: _fields,
          controllers: _controllers,
          open: _estimateOpen,
          onToggle: () => setState(() => _estimateOpen = !_estimateOpen),
          onChanged: _changed,
        ),
        if (_editing) ...[
          SizedBox(height: a.of(AuroraSpacing.formSection)),
          Align(
            child: AuroraPressable(
              onTap: _saving ? null : _delete,
              semanticLabel: BudgetCopy.deleteExpense,
              enforceTouchTarget: true,
              child: Text(
                BudgetCopy.deleteExpense,
                style: AuroraType.button.copyWith(color: AuroraColors.coral),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Pending extends StatelessWidget {
  const _Pending({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!failed) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    return ErrorView(message: BudgetCopy.loadFailed, onRetry: onRetry);
  }
}
