import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_settings_c.dart';
import 'delete_account_dialog.dart';

/// Opens the "Delete your account?" dialog over the Hub (kit SettingsDelete).
///
/// Typing DELETE enables the button; confirming schedules the deletion in 30
/// days, signs out everywhere and lands on the welcome screen. Pops with its
/// own context, so it is safe from any route.
Future<void> showDeleteAccountDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: AuroraSettingsCColors.barrier,
    builder: (_) => const DeleteAccountDialog(),
  );
}
