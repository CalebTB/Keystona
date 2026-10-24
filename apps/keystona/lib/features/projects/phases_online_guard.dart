import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/snackbar_service.dart';
import '../../services/providers/service_providers.dart';
import 'phases_copy.dart';

/// Phase edits need a connection (Projects is online-first). Call [ensure]
/// before a write: offline it says so and returns false.
abstract final class PhasesOnlineGuard {
  static bool ensure(BuildContext context, WidgetRef ref) {
    final online = ref.read(isOnlineProvider).value ?? true;
    if (!online) SnackbarService.showInfo(context, PhasesCopy.needsConnection);
    return online;
  }
}
