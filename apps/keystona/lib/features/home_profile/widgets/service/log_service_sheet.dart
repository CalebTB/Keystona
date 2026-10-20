import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../models/item_ref.dart';
import '../../models/item_service_entry.dart';
import '../../providers/item_service_log_provider.dart';
import '../../home_followup_copy.dart';
import '../../systems_copy.dart';
import 'log_service_body.dart';
import 'log_service_outcome.dart';

/// The kit's "Log a repair or service" sheet, for systems and appliances.
///
/// Saves through `itemServiceLogProvider(item)` (add, or edit when [editing]
/// is given), says so in a snackbar and returns true. Cancelling returns
/// false. In edit mode the sheet also offers "Remove this entry": it removes
/// the entry, offers Undo for `AuroraDurations.undoDelete` and returns false.
/// The sheet closes with its own context.
abstract final class LogServiceSheet {
  static Future<bool> show(
    BuildContext context,
    WidgetRef ref,
    ItemRef item, {
    ItemServiceEntry? editing,
  }) async {
    // The family is auto-disposed: hold it open for as long as the sheet is.
    final hold = ref.listenManual(itemServiceLogProvider(item), (_, _) {});
    final notifier = ref.read(itemServiceLogProvider(item).notifier);
    // Undo outlives the sheet and maybe the screen: it goes through the app
    // container, never through this widget's ref.
    final container = ProviderScope.containerOf(context);
    try {
      final outcome = await AuroraSheet.show<LogServiceOutcome>(
        context,
        height: AuroraSheetHeight.extra,
        title: editing == null
            ? SystemsCopy.logTitle
            : SystemsCopy.logEditTitle,
        child: LogServiceBody(
          editing: editing,
          onSave: (draft) => editing == null
              ? notifier.add(draft)
              : notifier.edit(editing, draft),
          onRemove: editing == null ? null : () => notifier.remove(editing),
        ),
      );
      if (outcome == null || !context.mounted) {
        return outcome == LogServiceOutcome.saved;
      }
      switch (outcome) {
        case LogServiceOutcome.saved:
          SnackbarService.showSuccess(
            context,
            editing == null ? SystemsCopy.logSaved : SystemsCopy.logUpdated,
          );
          return true;
        case LogServiceOutcome.removed:
          SnackbarService.showUndo(
            context,
            message: HomeFollowupCopy.logRemoved,
            duration: AuroraDurations.undoDelete,
            onUndo: () => _restore(container, item, editing!),
          );
          return false;
      }
    } finally {
      hold.close();
    }
  }

  /// Puts a removed entry back. The log provider may have been disposed with
  /// the screen, so it is held open and loaded before it is written to.
  static Future<void> _restore(
    ProviderContainer container,
    ItemRef item,
    ItemServiceEntry entry,
  ) async {
    final hold = container.listen(itemServiceLogProvider(item), (_, _) {});
    try {
      await container.read(itemServiceLogProvider(item).future);
      await container
          .read(itemServiceLogProvider(item).notifier)
          .restore(entry);
    } catch (_) {
      // The entry stays removed; nothing on screen to report on.
    } finally {
      hold.close();
    }
  }
}
