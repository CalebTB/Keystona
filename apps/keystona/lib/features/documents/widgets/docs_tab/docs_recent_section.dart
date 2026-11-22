import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_docs_a.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../../../core/widgets/aurora/aurora_swipe_delete.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../docs_copy.dart';
import '../../models/docs_tab_data.dart';
import '../../providers/document_removal.dart';
import '../document_row.dart';
import '../peek/peekable.dart';

/// "RECENTLY ADDED": the newest documents in one bordered list.
///
/// A row swipes left to delete (B9): confirm, the row slides out and
/// collapses, then Undo is offered for ten seconds. The row leaves at once
/// and returns if the delete fails; Undo restores it through the same
/// `restore_document` path the detail screen uses.
class DocsRecentSection extends ConsumerStatefulWidget {
  const DocsRecentSection({
    super.key,
    required this.items,
    required this.totalCount,
    required this.onOpen,
    required this.onSeeAll,
    this.arrivedId,
  });

  final List<DocsTabItem> items;
  final int totalCount;
  final ValueChanged<DocsTabItem> onOpen;
  final VoidCallback onSeeAll;

  /// A row that just landed from an upload (C4): it flashes lime.
  final String? arrivedId;

  @override
  ConsumerState<DocsRecentSection> createState() => _DocsRecentSectionState();
}

class _DocsRecentSectionState extends ConsumerState<DocsRecentSection> {
  static const _deleteTitle = 'Delete this document?';
  static const _deleteMessage =
      'It leaves your vault. You can undo right after.';
  static const _deleteLabel = 'Delete document';
  static const _deletedMessage = 'Document deleted';
  static const _deleteFailed = "Couldn't delete document. Try again.";
  static const _restoreFailed = "Couldn't restore document. Try again.";

  /// Documents deleted here, hidden at once while the server catches up.
  final Set<String> _hidden = <String>{};

  /// Rows that already slid out by hand: their exit starts at the collapse.
  final Set<Object> _slidOut = <Object>{};

  /// The row Undo just brought back: it flashes lime.
  String? _flashId;

  Future<bool> _confirm() async {
    final choice = await ConfirmDialog.show(
      context,
      title: _deleteTitle,
      message: _deleteMessage,
      confirmLabel: _deleteLabel,
      onConfirm: () {},
    );
    return choice == true;
  }

  void _onDeleted(DocsTabItem item) {
    final container = ProviderScope.containerOf(context);
    setState(() {
      _hidden.add(item.id);
      _slidOut.add(item.id);
      _flashId = null;
    });
    _delete(container, item);
  }

  Future<void> _delete(ProviderContainer container, DocsTabItem item) async {
    try {
      await deleteDocument(container, item.id);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hidden.remove(item.id);
        _slidOut.remove(item.id);
      });
      SnackbarService.showError(context, _deleteFailed);
      return;
    }
    if (!mounted) return;
    SnackbarService.showUndo(
      context,
      message: _deletedMessage,
      subtitle: DocsCopy.deleteUndoHint,
      duration: AuroraMotion.undoDelete,
      onUndo: () => _undo(container, item),
    );
  }

  Future<void> _undo(ProviderContainer container, DocsTabItem item) async {
    if (mounted) {
      setState(() {
        _hidden.remove(item.id);
        _slidOut.remove(item.id);
        _flashId = item.id;
      });
    }
    try {
      await restoreDocument(container, item.id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _hidden.add(item.id));
      SnackbarService.showError(context, _restoreFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final visible = [
      for (final item in widget.items)
        if (!_hidden.contains(item.id)) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(DocsCopy.recentHeader, style: AuroraType.label),
            ),
            AuroraPressable(
              onTap: widget.onSeeAll,
              semanticLabel: DocsCopy.seeAll(widget.totalCount),
              enforceTouchTarget: true,
              child: Align(
                alignment: Alignment.centerRight,
                widthFactor: 1,
                child: Text(
                  DocsCopy.seeAll(widget.totalCount),
                  style: AuroraDocsAType.link.copyWith(
                    color: AuroraColors.coral,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space1)),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: ClipRRect(
            borderRadius: AuroraRadius.xl,
            child: AuroraAnimatedRows<DocsTabItem>(
              items: visible,
              keyOf: (item) => item.id,
              flashKey: _flashId ?? widget.arrivedId,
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
                child: Peekable(
                  documentId: item.id,
                  title: item.name,
                  child: DocumentRow(
                    name: item.name,
                    meta: DocsCopy.rowMeta(item.categoryName, item.createdAt),
                    expirationDate: item.expirationDate,
                    onTap: () => widget.onOpen(item),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
