import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/snackbar_service.dart';
import '../../emergency/providers/online_status_provider.dart';

/// Projects is online-first: writes need a connection. Call [ensure] before a
/// write or a form; offline it says so and returns false.
abstract final class ProjdocOnline {
  static bool ensure(
    BuildContext context,
    WidgetRef ref,
    String message,
  ) {
    final online = ref.read(onlineStatusProvider);
    if (!online) SnackbarService.showInfo(context, message);
    return online;
  }
}
