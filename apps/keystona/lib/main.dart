import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'core/config.dart';
import 'core/motion/launch/launch_gate.dart';
import 'core/motion/motion_scope.dart';
import 'core/observability/sentry_init.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/aurora/aurora_skeleton_scope.dart';
import 'features/auth/auth_copy.dart';
import 'features/settings/widgets/delete/pending_deletion_restored_listener.dart';
import 'features/subscription/providers/session_hooks_provider.dart';
import 'core/providers/provider_retry.dart';

Future<void> main() async {
  // Everything else starts inside SentryInit.run's appRunner. Sentry only
  // observes errors thrown within that callback, and Supabase/RevenueCat
  // initialization is exactly where startup crashes happen — so they have to
  // be inside it, not before it.
  //
  // No-ops safely when there is no DSN or the build is development, so this
  // is identical to the previous behaviour until a DSN is configured.
  await SentryInit.run(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );

    // Verbose only outside production — the RevenueCat SDK logs purchase
    // payloads at debug level.
    // Skipped while this platform has no key (store setup is pending): the
    // identity and subscription code check `AppConfig.revenuecatConfigured`.
    if (AppConfig.revenuecatConfigured) {
      await Purchases.setLogLevel(
        AppConfig.isProduction ? LogLevel.error : LogLevel.debug,
      );
      await Purchases.configure(
        PurchasesConfiguration(AppConfig.revenuecatKey),
      );
    }

    // SentryWidget is required for user-interaction tracing. It is inside
    // ProviderScope so Riverpod remains the outermost scope.
    runApp(
      // Not const: SentryWidget has no const constructor.
      ProviderScope(
        // Surface failures at once (error view + "Try again") instead of
        // holding the skeleton through Riverpod's automatic backoff retries.
        retry: noAutomaticRetry,
        child: SentryWidget(child: const KeystonaApp()),
      ),
    );
  });
}

/// Root application widget.
///
/// Uses [ConsumerWidget] so it can watch [routerProvider] and rebuild when
/// authentication state transitions cause a new [GoRouter] to be produced.
class KeystonaApp extends ConsumerWidget {
  const KeystonaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Keeps RevenueCat identity and the pending-deletion restore in step with
    // the signed-in user for the whole app session.
    ref.watch(sessionHooksProvider);

    return MaterialApp.router(
      title: 'Keystona',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      // Shows "your account is restored" when signing in cancelled a deletion.
      // MotionScope is above the router so every screen shares one answer to
      // "may I animate" (Reduce Motion, Low Power Mode, kill-switch flags).
      //
      // LaunchGate (A1 first launch / A2 every open) is a cover above the
      // router: Home builds from frame 0 behind it and session restore is
      // never awaited. Emergency starts get no cover (R6).
      builder: (context, child) => MotionScope(
        child: AuroraSkeletonScope(
          child: LaunchGate(
            wordmark: AuthCopy.appName,
            tagline: AuthCopy.tagline,
            skip: _startsInEmergency(router),
            child: PendingDeletionRestoredListener(child: child!),
          ),
        ),
      ),
    );
  }
}

/// True when the app was opened straight into an Emergency screen.
bool _startsInEmergency(GoRouter router) {
  final route = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
  final uri = router.routeInformationProvider.value.uri.path;
  return route.startsWith(AppRoutes.emergency) ||
      uri.startsWith(AppRoutes.emergency);
}
