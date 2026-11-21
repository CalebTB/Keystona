import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/emergency_motion_scope.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/emergency/insurance_copy.dart';
import 'package:keystona/features/emergency/cache/emergency_connectivity.dart';
import 'package:keystona/features/emergency/providers/emergency_repository_provider.dart';
import 'package:keystona/features/emergency/providers/insurance_provider.dart';
import 'package:keystona/features/emergency/screens/insurance_form_screen.dart';
import 'package:keystona/features/emergency/screens/insurance_list_screen.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../../support/fake_emergency_repository.dart';
import '../../../support/responsive_harness.dart';
import '../../../support/shake_probe.dart';
import '../support/insurance_fixtures.dart';

Widget Function(Widget) scope(
  FakeEmergencyRepository repo, {
  bool online = true,
  bool premium = false,
}) =>
    (app) => ProviderScope(
          overrides: [
            emergencyRepositoryProvider.overrideWithValue(repo),
            insuranceAddressProvider.overrideWith((_) async => '1428 Elm Hollow'),
            emergencyOnlineProvider.overrideWith((_) => Stream.value(online)),
            isPremiumProvider.overrideWithValue(premium),
          ],
          child: app,
        );

FakeEmergencyRepository threePolicies() {
  final now = DateTime.now();
  return FakeEmergencyRepository(policies: [
    policy(base: now, daysFromNow: 8),
    policy(
      id: 'u',
      type: 'umbrella',
      number: 'UM-2207-115',
      coverage: 1000000,
      premium: 310,
      daysFromNow: 150,
      base: now,
    ),
    policy(
      id: 'w',
      type: 'home_warranty',
      carrier: 'Oakline Home Warranty',
      number: 'OHW-88120',
      premium: 54,
      frequency: 'monthly',
      daysFromNow: 300,
      base: now,
      linkedDocumentId: 'doc-1',
    ),
  ]);
}

Future<void> pump(
  WidgetTester tester,
  Widget screen,
  Widget Function(Widget) wrap, {
  TestViewport? viewport,
  double scale = 1.0,
}) async {
  await pumpScreen(
    tester,
    () => screen,
    viewport: viewport ?? kViewports[1],
    textScale: scale,
    wrap: wrap,
  );
  await tester.pumpAndSettle();
}

/// Opens [screen] on top of a blank page, as the router does, so a finished
/// Save can pop it (a lone root route cannot pop and keeps its busy state).
class _OnTopOfAPage extends StatelessWidget {
  const _OnTopOfAPage(this.screen);
  final Widget screen;

  @override
  Widget build(BuildContext context) => Navigator(
        onGenerateInitialRoutes: (_, _) => [
          MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
          MaterialPageRoute<void>(builder: (_) => screen),
        ],
      );
}

void main() {
  group('InsuranceListScreen', () {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('no overflow @ ${viewport.name}, text x$scale', (t) async {
          await pump(
            t,
            const InsuranceListScreen(),
            scope(threePolicies()),
            viewport: viewport,
            scale: scale,
          );
          expect(t.takeException(), isNull);
          expect(find.text('Insurance'), findsOneWidget);
        });
      }
    }

    testWidgets('header: back at the left, + Add at the right edge', (t) async {
      await pump(t, const InsuranceListScreen(), scope(threePolicies()));
      final width = t.view.physicalSize.width;
      expect(t.getTopLeft(find.text('Emergency')).dx, lessThan(width / 4));
      expect(t.getTopRight(find.text('+ Add')).dx, greaterThan(width * 0.75));
      expect(find.textContaining('1428 ELM HOLLOW'), findsOneWidget);
      expect(find.textContaining('3 POLICIES'), findsOneWidget);
    });

    testWidgets('stat tiles sit side by side, value above caption', (t) async {
      await pump(t, const InsuranceListScreen(), scope(threePolicies()));
      expect(find.text('\$2,638'), findsOneWidget);
      expect(find.text('A YEAR, ALL 3'), findsOneWidget);
      expect(find.text('8 days'), findsOneWidget);
      final year = t.getTopLeft(find.text('\$2,638'));
      final next = t.getTopLeft(find.text('8 days'));
      expect(next.dx, greaterThan(year.dx));
      expect((next.dy - year.dy).abs(), lessThan(1));
      expect(
        t.getTopLeft(find.text('A YEAR, ALL 3')).dy,
        greaterThan(year.dy),
      );
    });

    testWidgets('renewal nudge and amber pill say the days in words', (t) async {
      await pump(t, const InsuranceListScreen(), scope(threePolicies()));
      expect(find.text('Homeowners renews in 8 days'), findsOneWidget);
      expect(find.textContaining('IN 8 DAYS'), findsOneWidget);
      expect(find.textContaining('went up'), findsNothing);
    });

    testWidgets('premium shows per frequency', (t) async {
      await pump(t, const InsuranceListScreen(), scope(threePolicies()));
      expect(find.text('\$1,680 / yr'), findsOneWidget);
      expect(find.text('\$54 / mo'), findsOneWidget);
    });

    testWidgets('card values sit at the right edge, labels at the left', (t) async {
      await pump(t, const InsuranceListScreen(), scope(threePolicies()));
      final label = t.getTopLeft(find.text('DWELLING'));
      final value = t.getTopRight(find.text('\$385,000'));
      expect(value.dx, greaterThan(t.view.physicalSize.width * 0.75));
      expect(label.dx, lessThan(t.view.physicalSize.width / 4));
    });

    testWidgets('Claims line and Policy PDF share a row; PDF only when linked',
        (t) async {
      await pump(t, const InsuranceListScreen(), scope(threePolicies()));
      expect(find.text('Claims line'), findsNWidgets(3));
      expect(find.text('Policy PDF'), findsOneWidget);
      final claims = t.getCenter(find.text('Claims line').last);
      final pdf = t.getCenter(find.text('Policy PDF'));
      expect(pdf.dx, greaterThan(claims.dx));
      expect((pdf.dy - claims.dy).abs(), lessThan(1));
    });

    testWidgets('Flood gap card shows without a flood claim about the ZIP',
        (t) async {
      await pump(t, const InsuranceListScreen(), scope(threePolicies()));
      await t.scrollUntilVisible(find.text('Add a flood policy'), 200);
      expect(find.text('NOT COVERED'), findsOneWidget);
      expect(find.textContaining('ZIP'), findsNothing);
    });

    testWidgets('no policies shows the catalog empty state', (t) async {
      await pump(
        t,
        const InsuranceListScreen(),
        scope(FakeEmergencyRepository()),
      );
      expect(find.text('No insurance info yet'), findsOneWidget);
    });

    testWidgets('a failing load shows the retry state', (t) async {
      final repo = FakeEmergencyRepository()..failWith = Exception('x');
      await pump(t, const InsuranceListScreen(), scope(repo));
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('InsuranceFormScreen', () {
    Finder field(int i) => find.byType(TextField).at(i);

    bool saveEnabled(WidgetTester t) =>
        t.widget<SaveButton>(find.byType(SaveButton)).onPressed != null;

    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('no overflow @ ${viewport.name}, text x$scale', (t) async {
          await pump(
            t,
            const InsuranceFormScreen(),
            scope(FakeEmergencyRepository(), premium: true),
            viewport: viewport,
            scale: scale,
          );
          expect(t.takeException(), isNull);
        });
      }
    }

    testWidgets('header: Cancel left, title centered, Save right', (t) async {
      await pump(
        t,
        const InsuranceFormScreen(),
        scope(FakeEmergencyRepository()),
      );
      final width = t.view.physicalSize.width;
      expect(t.getTopLeft(find.text('Cancel')).dx, lessThan(width / 4));
      expect(t.getTopRight(find.text('Save')).dx, greaterThan(width * 0.75));
      expect(t.getCenter(find.text('Add a policy')).dx, closeTo(width / 2, 4));
    });

    testWidgets('Save with company, number or date missing saves nothing and '
        'shows help; inside Emergency nothing moves', (t) async {
      final repo = FakeEmergencyRepository();
      await pump(
        t,
        const EmergencyMotionScope(child: InsuranceFormScreen()),
        scope(repo),
      );
      expect(saveEnabled(t), isTrue);
      await t.tap(find.byType(SaveButton));
      await t.pump(const Duration(milliseconds: 50));
      expect(repo.policies, isEmpty);
      expect(find.text(InsuranceCopy.companyMissing.toUpperCase()), findsOneWidget);
      expect(find.text(InsuranceCopy.policyNumberMissing.toUpperCase()), findsOneWidget);
      expect(find.text(InsuranceCopy.renewsMissing.toUpperCase()), findsOneWidget);
      expect(anyShaking(t), isFalse);
      await t.pumpAndSettle();
      await t.enterText(field(0), 'Statewide Mutual');
      await t.enterText(field(1), 'FL-0912-334');
      await t.enterText(field(5), '04 / 18 / 2027');
      await t.pump();
      expect(saveEnabled(t), isTrue);
    });

    testWidgets('there is no Other chip; the kit order is kept', (t) async {
      await pump(
        t,
        const InsuranceFormScreen(),
        scope(FakeEmergencyRepository()),
      );
      expect(find.text('Other'), findsNothing);
      final labels = [
        'Homeowners',
        'Flood',
        'Umbrella',
        'Home warranty',
        'Earthquake',
      ];
      final xs = [for (final l in labels) t.getTopLeft(find.text(l)).dx];
      expect(xs.first, lessThan(xs[1]));
    });

    testWidgets('the scan block is only for Premium', (t) async {
      await pump(
        t,
        const InsuranceFormScreen(),
        scope(FakeEmergencyRepository()),
      );
      expect(find.text('Scan the declarations page'), findsNothing);
      await pump(
        t,
        const InsuranceFormScreen(),
        scope(FakeEmergencyRepository(), premium: true),
      );
      expect(find.text('Scan the declarations page'), findsOneWidget);
      await t.tap(find.text('Scan the declarations page'));
      await t.pump();
      expect(find.text('Scanning isn’t available yet.'), findsOneWidget);
    });

    testWidgets('saving adds the policy with its frequency and reminder',
        (t) async {
      final repo = FakeEmergencyRepository();
      await pump(t, const _OnTopOfAPage(InsuranceFormScreen()), scope(repo));
      await t.enterText(field(0), 'Oakline');
      await t.enterText(field(1), 'OHW-1');
      await t.enterText(field(4), '54');
      await t.enterText(field(5), '06 / 30 / 2027');
      await t.tap(find.text('Home warranty'));
      await t.pump();
      for (final label in ['Monthly', '60 days']) {
        await t.ensureVisible(find.text(label));
        await t.pump();
        await t.tap(find.text(label));
        await t.pump();
      }
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(find.byType(InsuranceFormScreen), findsNothing);
      final saved = repo.policies.single;
      expect(saved.policyType, 'home_warranty');
      expect(saved.premiumFrequency, 'monthly');
      expect(saved.renewalReminderDays, 60);
      expect(saved.carrier, 'Oakline');
    });

    testWidgets('offline, Save says a connection is needed and writes nothing',
        (t) async {
      final repo = FakeEmergencyRepository();
      await pump(t, const InsuranceFormScreen(), scope(repo, online: false));
      await t.enterText(field(0), 'Oakline');
      await t.enterText(field(1), 'OHW-1');
      await t.enterText(field(5), '06 / 30 / 2027');
      await t.pump();
      await t.tap(find.text('Save'));
      await t.pump();
      expect(
        find.text('You need a connection to change insurance.'),
        findsOneWidget,
      );
      expect(repo.policies, isEmpty);
    });

    testWidgets('editing offers delete and prefills the company', (t) async {
      await pump(
        t,
        InsuranceFormScreen(existingPolicy: policy(base: DateTime.now())),
        scope(FakeEmergencyRepository()),
      );
      expect(find.text('Statewide Mutual'), findsOneWidget);
      expect(find.text('Edit policy'), findsOneWidget);
      await t.scrollUntilVisible(
        find.text('Delete policy'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Delete policy'), findsOneWidget);
    });
  });
}
