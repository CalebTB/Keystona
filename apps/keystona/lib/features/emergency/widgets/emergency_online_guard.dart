import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../hub_copy.dart';

/// Emergency reads work offline; edits do not (read-only cache). Call
/// [ensure] before opening a form: offline it says so and returns false.
abstract final class EmergencyOnlineGuard {
  static bool ensure(BuildContext context, WidgetRef ref) {
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!online) SnackbarService.showInfo(context, HubCopy.needsConnection);
    return online;
  }
}
