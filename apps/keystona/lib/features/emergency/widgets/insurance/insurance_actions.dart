import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../cache/emergency_connectivity.dart';
import '../../cache/offline_write_exception.dart';
import '../../insurance_copy.dart';
import '../../models/insurance_policy.dart';
import '../../providers/emergency_hub_provider.dart';
import '../../providers/emergency_repository_provider.dart';
import '../../providers/insurance_provider.dart';

/// Write actions shared by the list and the form. Emergency data is read-only
/// offline, so every write first checks the connection.
abstract final class InsuranceActions {
  /// True when a write may run. Offline it shows "needs a connection" instead.
  static bool canWrite(BuildContext context, WidgetRef ref) {
    final online = ref.read(emergencyOnlineProvider).value ?? true;
    if (!online) showNeedsConnection(context);
    return online;
  }

  static void showNeedsConnection(BuildContext context) =>
      SnackbarService.showInfo(
        context,
        InsuranceCopy.needsConnection,
        subtitle: InsuranceCopy.needsConnectionSub,
      );

  /// Soft deletes [policy] and offers Undo. The Undo restores through the
  /// repository and refreshes the lists; it does not depend on the screen that
  /// started the delete still being open. Returns true when the row was
  /// deleted.
  static Future<bool> deleteWithUndo(
    BuildContext context,
    WidgetRef ref,
    InsurancePolicy policy,
  ) async {
    if (!canWrite(context, ref)) return false;
    final container = ProviderScope.containerOf(context);
    final notifier = ref.read(insurancePoliciesProvider.notifier);
    try {
      await notifier.deletePolicy(policy.id);
    } on OfflineWriteException {
      if (context.mounted) showNeedsConnection(context);
      return false;
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, InsuranceCopy.deleteFailed);
      }
      return false;
    }
    if (!context.mounted) return true;
    SnackbarService.showUndo(
      context,
      message: InsuranceCopy.deleted,
      duration: AuroraDurations.undoDelete,
      onUndo: () => _restore(container, policy.id),
    );
    return true;
  }

  static Future<void> _restore(ProviderContainer container, String id) async {
    try {
      await container.read(emergencyRepositoryProvider).restoreInsurance(id);
    } catch (_) {
      // note: the row stays deleted; the list is refetched below either way.
    }
    container.invalidate(insurancePoliciesProvider);
    container.invalidate(emergencyHubProvider);
  }
}
