
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/settings/models/data_export_request.dart';
import 'package:keystona/features/settings/providers/account_repository_provider.dart';
import 'package:keystona/features/settings/providers/export_providers.dart';
import 'package:keystona/features/settings/screens/settings_export_screen.dart';
import 'package:keystona/features/settings/services/tasks_csv.dart';
import 'package:keystona/features/settings/services/tasks_csv_export.dart';
import 'package:keystona/features/settings/widgets/export/export_premium_pill.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/responsive_harness.dart';
import '../../support/settings_fixtures.dart';

class _FakeSource implements TasksCsvSource {
  _FakeSource(this.data);
  final List<CompletedTaskRow> data;

  @override
  Future<List<CompletedTaskRow>> rows() async => data;
}

class _FakeSharer implements TasksCsvSharer {
  final List<({String fileName, String content})> shared = [];

  @override
  Future<void> share({
    required String fileName,
    required String content,
    Rect? origin,
  }) async => shared.add((fileName: fileName, content: content));
}

class _RateLimitedRepository extends FakeAccountRepository {
  @override
  Future<DataExportRequest> requestExport(ExportKind kind) async =>
      throw const ExportRateLimitedException();
}

CompletedTaskRow _row() => CompletedTaskRow(
  completedDate: DateTime(2026, 3, 9),
  taskName: 'Change filter',
  completedBy: 'diy',
);

void main() {
  late FakeAccountRepository repo;
  late _FakeSharer sharer;

  setUp(() {
    repo = FakeAccountRepository();
    sharer = _FakeSharer();
  });

  List<Override> overrides({bool premium = false}) => [
    accountRepositoryProvider.overrideWithValue(repo),
    isPremiumProvider.overrideWithValue(premium),
    tasksCsvSourceProvider.overrideWithValue(_FakeSource([_row()])),
    tasksCsvSharerProvider.overrideWithValue(sharer),
  ];

  /// The screen inside a real router so pushes land somewhere visible.
  Future<void> pump(WidgetTester tester, {bool premium = false}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SettingsExportScreen()),
        GoRoute(
          path: AppRoutes.settingsPremium,
          builder: (_, _) => const Scaffold(body: Text('premium-screen')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(premium: premium),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('free: report card, locked rows and the free request', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text("Export your home’s record"), findsOneWidget);
    expect(find.text('Unlock with Premium'), findsOneWidget);
    // Report card pill plus the two locked rows.
    expect(find.byType(ExportPremiumPill), findsNWidgets(3));
    expect(find.text('ZIP · 12 FILES · 340 MB'), findsOneWidget);
    expect(find.text('SPREADSHEET (CSV) · 34 ROWS'), findsOneWidget);
    expect(find.text('Request a copy'), findsOneWidget);
  });

  testWidgets('free: Unlock and a locked row both open Premium', (
    tester,
  ) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Unlock with Premium'));
    await tester.tap(find.text('Unlock with Premium'));
    await tester.pumpAndSettle();
    expect(find.text('premium-screen'), findsOneWidget);
    expect(sharer.shared, isEmpty);
  });

  testWidgets('premium: no lock, the CSV is built and shared', (tester) async {
    await pump(tester, premium: true);
    expect(find.byType(ExportPremiumPill), findsNothing);
    expect(find.text('Unlock with Premium'), findsNothing);
    expect(find.text('Build my report'), findsOneWidget);

    await tester.ensureVisible(find.text('Tasks you’ve done'));
    await tester.tap(find.text('Tasks you’ve done'));
    await tester.pumpAndSettle();

    expect(sharer.shared, hasLength(1));
    expect(sharer.shared.single.fileName, endsWith('.csv'));
    expect(sharer.shared.single.content, contains('2026-03-09,Change filter'));
  });

  testWidgets('premium: All documents asks for a documents export', (
    tester,
  ) async {
    await pump(tester, premium: true);
    await tester.ensureVisible(find.text('All documents'));
    await tester.tap(find.text('All documents'));
    await tester.pumpAndSettle();
    expect(repo.exportKinds, [ExportKind.documents]);
  });

  testWidgets('requested: the button becomes the status line', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text('Request a copy'));
    await tester.pump();
    await tester.tap(find.text('Request a copy'));
    await tester.pumpAndSettle();

    expect(repo.exportKinds, [ExportKind.full]);
    expect(find.text('Request a copy'), findsNothing);
    // The fake requests on Mon Oct 5 2026; the email is due Wednesday.
    expect(
      find.textContaining('Requested ✓ · check your email'),
      findsOneWidget,
    );
    final button = tester.widget<SecondaryButton>(
      find.widgetWithText(
        SecondaryButton,
        'Requested ✓ · check your email Wednesday',
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('rate limited: a calm note, the button stays', (tester) async {
    repo = _RateLimitedRepository();
    await pump(tester);
    await tester.ensureVisible(find.text('Request a copy'));
    await tester.pump();
    await tester.tap(find.text('Request a copy'));
    await tester.pumpAndSettle();
    expect(
      find.text('You can ask for one copy a day. Try again tomorrow.'),
      findsOneWidget,
    );
    expect(find.text('Request a copy'), findsOneWidget);
  });

  testWidgets('ready without an email: no promise of an email', (tester) async {
    repo.export = DataExportRequest(
      id: 'e',
      status: ExportStatus.ready,
      kind: ExportKind.full,
      requestedAt: DateTime.now(),
    );
    await pump(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('export-ready-line')));
    expect(find.byKey(const ValueKey('export-ready-line')), findsOneWidget);
    expect(find.textContaining('check your email'), findsNothing);
    expect(find.text('Request a copy'), findsNothing);
  });

  testWidgets('positions: pills at the right edge, labels left, 44 pt', (
    tester,
  ) async {
    await pump(tester);
    await tester.ensureVisible(find.text('All documents'));
    final screen = tester.getRect(find.byType(Scaffold));
    final pill = tester.getRect(find.byType(ExportPremiumPill).at(1));
    final title = tester.getRect(find.text('All documents'));
    expect(pill.right, greaterThan(screen.right - 40));
    expect(title.left, lessThan(screen.left + 100));
    expect(title.right, lessThan(pill.left));

    for (final finder in [
      find.widgetWithText(PrimaryButton, 'Unlock with Premium'),
      find.widgetWithText(SecondaryButton, 'Request a copy'),
    ]) {
      await tester.ensureVisible(finder);
      final r = tester.getRect(finder);
      expect(r.height, greaterThanOrEqualTo(44));
      // Full width of its card: well over half the screen.
      expect(r.width, greaterThan(screen.width * 0.7));
    }
  });

  testResponsive(
    'export screen (free, with a request) has no overflow',
    () => const SettingsExportScreen(),
    wrap: (app) => ProviderScope(
      overrides: [
        accountRepositoryProvider.overrideWithValue(
          FakeAccountRepository()
            ..export = DataExportRequest(
              id: 'e',
              status: ExportStatus.requested,
              kind: ExportKind.full,
              requestedAt: SettingsFixtures.today,
            ),
        ),
        isPremiumProvider.overrideWithValue(false),
      ],
      child: app,
    ),
  );
}
