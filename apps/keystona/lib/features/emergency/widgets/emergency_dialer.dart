import 'package:flutter/widgets.dart';

import '../../../core/widgets/snackbar_service.dart';
import '../hub_copy.dart';
import '../services/call_launcher.dart';
import '../shutoff_copy.dart';

/// Opens the phone from the Emergency screens and says so when it cannot.
/// `tel:` works offline; Call 911 never depends on data.
abstract final class EmergencyDialer {
  static Future<void> dial(BuildContext context, String phone) async {
    final opened = await CallLauncher.dial(phone);
    if (!opened && context.mounted) {
      SnackbarService.showError(context, ShutoffCopy.callFailed);
    }
  }

  static Future<void> call911(BuildContext context) async {
    final opened = await CallLauncher.call911();
    if (!opened && context.mounted) {
      SnackbarService.showError(context, HubCopy.call911Failed);
    }
  }
}
