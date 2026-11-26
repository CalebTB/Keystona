import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/features/settings/providers/account_repository_provider.dart';
import 'package:keystona/features/settings/screens/settings_export_screen.dart';
import 'package:keystona/features/settings/screens/settings_notifications_screen.dart';

import '../../support/fake_settings_repositories.dart';

void main() {
  testWidgets('Notifications pulls with the arch', (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(home: SettingsNotificationsScreen()),
    );
    expect(find.byType(AuroraArchRefresh, skipOffstage: false), findsOneWidget);
    expect(
      find.byType(CupertinoSliverRefreshControl, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('Export pulls with the arch, not a RefreshIndicator', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SettingsExportScreen()),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          accountRepositoryProvider.overrideWithValue(FakeAccountRepository()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AuroraArchRefresh, skipOffstage: false), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsNothing);
  });
}
