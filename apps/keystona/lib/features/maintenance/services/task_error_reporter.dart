import 'package:sentry_flutter/sentry_flutter.dart';

/// Reports an error the user does not need to see (a toast or a cache
/// refresh that failed after the write already succeeded). Only [where] is
/// attached as a tag: no task names, no message text, no PII.
abstract final class TaskErrorReporter {
  /// Test hook: replaces the Sentry call.
  static void Function(Object error, StackTrace stack, String where)? override;

  static void report(Object error, StackTrace stack, {required String where}) {
    final hook = override;
    if (hook != null) {
      hook(error, stack, where);
      return;
    }
    Sentry.captureException(
      error,
      stackTrace: stack,
      withScope: (scope) => scope.setTag('task_action_stage', where),
    );
  }
}
