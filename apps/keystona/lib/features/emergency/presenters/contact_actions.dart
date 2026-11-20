import 'package:flutter/widgets.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../core/widgets/upgrade_sheet.dart';
import '../contacts_copy.dart';
import '../models/emergency_contact.dart';
import '../providers/contacts_list_provider.dart';
import '../repositories/emergency_repository.dart';
import '../services/call_launcher.dart';
import 'contact_limits.dart';
import 'contact_presenter.dart';

/// What the contacts screens do when a button is tapped. Each action checks
/// connectivity (writes only), the free limits, and shows the failure
/// snackbar, so the screens stay thin.
abstract final class ContactActions {
  /// True when a write may go ahead. Offline, shows the snackbar and returns
  /// false: contacts are read-only without a connection.
  static bool requireOnline(BuildContext context, {required bool online}) {
    if (online) return true;
    SnackbarService.showWarning(context, ContactsCopy.needsConnection);
    return false;
  }

  /// Opens the dialer and counts the call. `tel:` works offline.
  static Future<void> dial(
    BuildContext context,
    EmergencyContact contact,
    ContactsList notifier,
  ) async {
    final ok = await CallLauncher.dial(contact.phonePrimary);
    if (!context.mounted) return;
    if (!ok) {
      SnackbarService.showError(context, ContactsCopy.dialFailed);
      return;
    }
    await notifier.recordCall(contact);
  }

  /// Opens the messages app.
  static Future<void> text(BuildContext context, String phone) async {
    final ok = await CallLauncher.text(phone);
    if (!context.mounted) return;
    if (!ok) SnackbarService.showError(context, ContactsCopy.dialFailed);
  }

  /// Shows the upgrade sheet for the contact limit.
  static Future<void> showContactLimit(BuildContext context) =>
      UpgradeSheet.show(context, config: ContactsCopy.limitSheet);

  /// Shows the upgrade sheet for the pin limit.
  static Future<void> showPinLimit(BuildContext context) =>
      UpgradeSheet.show(context, config: ContactsCopy.pinSheet);

  /// Pins or unpins [contact]. Returns false when it was blocked (offline or
  /// at the free pin limit) or the write failed.
  static Future<bool> togglePin(
    BuildContext context, {
    required EmergencyContact contact,
    required List<EmergencyContact> all,
    required bool online,
    required bool premium,
    required ContactsList notifier,
  }) async {
    if (!requireOnline(context, online: online)) return false;
    final pinning = !contact.isFavorite;
    final pinned = all.where((c) => c.isFavorite).length;
    if (pinning && !ContactLimits.canPin(pinned: pinned, premium: premium)) {
      await showPinLimit(context);
      return false;
    }
    try {
      await notifier.setFavorite(contact.id, pinning);
      return true;
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, ContactsCopy.pinFailed);
      }
      return false;
    }
  }

  /// Asks, then hard-deletes. No Undo (contacts have no `deleted_at`).
  /// Returns true when the contact was removed.
  static Future<bool> confirmRemove(
    BuildContext context, {
    required EmergencyContact contact,
    required bool online,
    required ContactsList notifier,
    VoidCallback? onConfirmed,
  }) async {
    if (!requireOnline(context, online: online)) return false;
    final title = ContactPresenter.title(contact);
    final confirmed = await ConfirmDialog.show(
      context,
      title: ContactsCopy.confirmTitle,
      message: ContactsCopy.confirmBody(title),
      confirmLabel: ContactsCopy.confirmAction,
      onConfirm: () {},
    );
    if (confirmed != true || !context.mounted) return false;
    onConfirmed?.call();
    try {
      await notifier.deleteContact(contact.id);
      if (context.mounted) {
        SnackbarService.showSuccess(context, ContactsCopy.removed(title));
      }
      return true;
    } on ContactInUseException {
      if (context.mounted) {
        SnackbarService.showError(context, ContactsCopy.removeInUse);
      }
      return false;
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, ContactsCopy.removeFailed);
      }
      return false;
    }
  }
}
