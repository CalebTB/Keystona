import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dev/dev_switches.dart';
import '../../motion/emergency_motion_scope.dart';
import '../../theme/aurora_motion.dart';

/// What a [SaveButton] shows (A4, A5, B8, spec S1).
enum SaveStatus {
  /// The label.
  idle,

  /// Waiting on the write: the in-button arch builds after
  /// [AuroraMotion.buttonSpinnerDelay].
  saving,

  /// The server acknowledged the write: keystone locks, lime wash, "Saved".
  saved,

  /// A durable local write is queued for sync: "Done · will sync" (S1).
  savedQueued,

  /// The write failed: the arch stops, warning haptic, back to the label.
  failed,
}

/// How a save finished. A save that fails throws instead.
enum SaveOutcome {
  /// Server ack.
  saved,

  /// Written to the durable offline queue, not yet on the server.
  queued,
}

/// Runs one save for a [SaveButton] (B8): reports [SaveStatus] through
/// [onStatus], fires the debug "fail next save" switch before the write, and
/// calls [onDone] (usually a pop) only after "Saved" has played.
///
/// On failure it reports [SaveStatus.failed] and rethrows, so the caller's
/// existing `catch` still shows its snackbar. Validation runs before this:
/// an invalid form shakes (A6) and never calls [runSave].
///
/// ```dart
/// SaveStatus _status = SaveStatus.idle;
///
/// Future<void> _save() async {
///   if (!_validate()) return _shake.shake();
///   try {
///     await runSave(
///       context,
///       onStatus: (s) => setState(() => _status = s),
///       save: () async {
///         await repo.save(draft);
///         return SaveOutcome.saved;
///       },
///       onDone: () => context.pop(),
///     );
///   } catch (e) {
///     if (mounted) showErrorSnackbar(context, ...);
///   }
/// }
/// ```
Future<SaveOutcome> runSave(
  BuildContext context, {
  required Future<SaveOutcome> Function() save,
  required ValueSetter<SaveStatus> onStatus,
  VoidCallback? onDone,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  // Reduce Motion and Emergency (R6, no animation) skip the "Saved" hold.
  final reduceMotion = AuroraMotion.of(context).reduceMotion ||
      EmergencyMotionScope.isInside(context);
  onStatus(SaveStatus.saving);
  try {
    if (container
        .read(devSwitchesProvider.notifier)
        .consumeFailure(DevFailure.save)) {
      throw const DevInducedFailure();
    }
    final outcome = await save();
    if (!context.mounted) return outcome;
    onStatus(
      outcome == SaveOutcome.saved ? SaveStatus.saved : SaveStatus.savedQueued,
    );
    await Future<void>.delayed(
      reduceMotion ? AuroraMotion.fade : AuroraMotion.saveHold,
    );
    if (context.mounted) onDone?.call();
    return outcome;
  } catch (_) {
    if (context.mounted) onStatus(SaveStatus.failed);
    rethrow;
  }
}
