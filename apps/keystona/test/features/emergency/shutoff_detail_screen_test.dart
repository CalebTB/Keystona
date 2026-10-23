import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_chip.dart';
import 'package:keystona/features/emergency/screens/shutoff_detail_screen.dart';
import 'package:keystona/features/emergency/shutoff_copy.dart';
import 'package:keystona/features/emergency/widgets/emergency_offline_note.dart';
import 'package:keystona/features/emergency/widgets/shutoff/breaker_cell.dart';
import 'package:keystona/features/emergency/widgets/shutoff/gas_alert_card.dart';
import 'package:keystona/features/emergency/widgets/shutoff/shutoff_call_card.dart';
import 'package:keystona/features/emergency/widgets/shutoff_detail_skeleton.dart';

import '../../support/fake_emergency_repository.dart';
import '../../support/responsive_harness.dart';
import 'emergency_test_data.dart';

Widget Function() _screen(String type) =>
    () => ShutoffDetailScreen(utilityType: type);

/// Checks every shutoff page has: Edit at the right, the back link at the
/// left, the offline footer and call cards spanning the content.
Future<void> _commonPositions(
  WidgetTester tester,
  TestViewport viewport, {
  required int calls,
}) async {
  final width = viewport.size.width;
  expect(
    tester.getTopRight(find.text(ShutoffCopy.edit)).dx,
    greaterThan(width / 2),
  );
  expect(
    tester.getTopLeft(find.text(ShutoffCopy.backLabel)).dx,
    lessThan(width / 2),
  );
  expect(find.byType(EmergencyOfflineNote), findsOneWidget);
  expect(find.byType(ShutoffCallCard), findsNWidgets(calls));
  for (var i = 0; i < calls; i++) {
    final card = tester.getRect(find.byType(ShutoffCallCard).at(i));
    expect(card.width, greaterThan(contentWidth(viewport) * 0.8));
  }
  // The footer comes last.
  expect(
    tester.getTopLeft(find.byType(EmergencyOfflineNote)).dy,
    greaterThan(tester.getBottomLeft(find.byType(ShutoffCallCard).last).dy),
  );
}

void main() {
  group('Water', () {
    testLoaded(
      'page',
      _screen('water'),
      populatedRepo,
      check: (tester, viewport) async {
        await _commonPositions(tester, viewport, calls: 1);
        expect(find.text('Turn off the water'), findsOneWidget);
        expect(find.text('WATER SHUTOFF'), findsOneWidget);
        expect(find.text('READY'), findsOneWidget);
        expect(find.text('Call J&R Plumbing'), findsOneWidget);

        // WHERE is above HOW, which is above DETAILS and the locals.
        final where = tester.getTopLeft(find.text('WHERE')).dy;
        final how = tester.getTopLeft(find.text('HOW')).dy;
        final details = tester.getTopLeft(find.text('DETAILS')).dy;
        final locals = tester
            .getTopLeft(find.text('SHUT OFF JUST ONE AREA · 2'))
            .dy;
        expect(where, lessThan(how));
        expect(how, lessThan(details));
        expect(details, lessThan(locals));

        // Steps are numbered at the left, their text to the right.
        expect(
          tester.getTopLeft(find.text('1')).dx,
          lessThan(
            tester.getTopLeft(find.textContaining('Find the ball valve')).dx,
          ),
        );
        expect(find.text('Clockwise · ¼ turn'), findsOneWidget);
        expect(find.text('None needed'), findsOneWidget);

        // Local rows and the dashed add button centred under them.
        expect(find.text('Upstairs bathroom'), findsOneWidget);
        expect(find.text('OVAL HANDLE · TURN CLOCKWISE'), findsNWidgets(2));
        final add = tester.getCenter(find.text(ShutoffCopy.addLocal));
        expect(
          add.dx,
          closeTo(viewport.size.width / 2, viewport.size.width * 0.1),
        );
      },
    );

    testLoaded(
      'with no pinned plumber the call card is hidden',
      _screen('water'),
      () => FakeEmergencyRepository(shutoffs: [shutoff('water')]),
      check: (tester, viewport) async {
        expect(find.byType(ShutoffCallCard), findsNothing);
        expect(find.text('Turn off the water'), findsOneWidget);
        expect(find.text('SHUT OFF JUST ONE AREA · 0'), findsOneWidget);
      },
    );
  });

  group('Gas', () {
    FakeEmergencyRepository repo() => FakeEmergencyRepository(
      shutoffs: [
        shutoff(
          'gas',
          extra: {
            'company_name': 'Valley Natural Gas',
            'company_phone': '(256) 555-0144',
            'tools_required': ['12-inch wrench'],
            'special_instructions': 'Hangs on the garage pegboard.',
          },
        ),
      ],
    );

    testLoaded(
      'page',
      _screen('gas'),
      repo,
      check: (tester, viewport) async {
        await _commonPositions(tester, viewport, calls: 1);
        expect(find.text('Turn off the gas'), findsOneWidget);
        expect(find.text(ShutoffCopy.gasAlertTitle), findsOneWidget);
        expect(find.text('Call Valley Natural Gas'), findsOneWidget);
        expect(find.text('Hangs on the garage pegboard.'), findsOneWidget);
        expect(find.text('LAST CHECKED'), findsNothing);

        // The alert is above WHERE; its Call 911 button spans the card.
        final alert = tester.getRect(find.byType(GasAlertCard));
        expect(alert.top, lessThan(tester.getTopLeft(find.text('WHERE')).dy));
        expect(
          tester.getRect(find.text(ShutoffCopy.gasAlertButton)).center.dx,
          closeTo(alert.center.dx, alert.width * 0.1),
        );
        // The keep-it-off notice sits between HOW and DETAILS.
        final keepOff = tester
            .getTopLeft(find.text(ShutoffCopy.gasKeepOffTitle))
            .dy;
        expect(keepOff, greaterThan(tester.getTopLeft(find.text('HOW')).dy));
        expect(keepOff, lessThan(tester.getTopLeft(find.text('DETAILS')).dy));
      },
    );
  });

  group('Electrical', () {
    testLoaded(
      'page',
      _screen('electrical'),
      populatedRepo,
      check: (tester, viewport) async {
        await _commonPositions(tester, viewport, calls: 2);
        expect(find.text('Turn off the power'), findsOneWidget);
        expect(find.text(ShutoffCopy.howElectric), findsOneWidget);
        expect(find.textContaining('MAIN 200'), findsWidgets);
        expect(find.text('Call Ridgeline Electric'), findsOneWidget);
        expect(find.text('Call the power company'), findsOneWidget);
        expect(find.text('18 BREAKERS'), findsOneWidget);

        // Breakers run in two columns: 1 left of 2, 3 below 1.
        final cells = find.byType(BreakerCell);
        expect(cells, findsNWidgets(18));
        final first = tester.getTopLeft(cells.at(0));
        final second = tester.getTopLeft(cells.at(1));
        final third = tester.getTopLeft(cells.at(2));
        expect(second.dx, greaterThan(first.dx));
        expect(second.dy, first.dy);
        expect(third.dy, greaterThan(first.dy));
        expect(third.dx, first.dx);
        // The warning is above the map, the call cards below it.
        expect(
          tester
              .getTopLeft(find.textContaining(ShutoffCopy.waterWarningTitle))
              .dy,
          lessThan(first.dy),
        );
      },
    );

    testWidgets('choosing an area counts its breakers', (tester) async {
      await pumpScreen(
        tester,
        _screen('electrical'),
        viewport: kViewports[1],
        wrap: scoped(emergencyOverrides(populatedRepo())),
      );
      await tester.pump();
      await tester.pump();
      final kitchen = find.widgetWithText(FilterPill, 'Kitchen');
      await tester.ensureVisible(kitchen);
      await tester.pump();
      await tester.tap(kitchen);
      await tester.pump();
      expect(find.text('6 BREAKERS'), findsOneWidget);
      final all = find.widgetWithText(FilterPill, 'All');
      await tester.ensureVisible(all);
      await tester.pump();
      await tester.tap(all);
      await tester.pump();
      expect(find.text('18 BREAKERS'), findsOneWidget);
    });

    testLoaded(
      'with no breakers mapped it says so',
      _screen('electrical'),
      () => FakeEmergencyRepository(shutoffs: [shutoff('electrical')]),
      check: (tester, viewport) async {
        expect(find.text(ShutoffCopy.noBreakers), findsOneWidget);
        expect(find.byType(BreakerCell), findsNothing);
      },
    );
  });

  group('States', () {
    testLoaded(
      'not set up',
      _screen('gas'),
      FakeEmergencyRepository.new,
      check: (tester, viewport) async {
        expect(find.text(ShutoffCopy.notSetUpTitle), findsOneWidget);
        expect(find.text(ShutoffCopy.edit), findsNothing);
        expect(find.text(ShutoffCopy.setUpAction), findsOneWidget);
      },
    );

    testLoaded(
      'error offers a retry',
      _screen('water'),
      () => FakeEmergencyRepository()..failWith = Exception('boom'),
      check: (tester, viewport) async {
        expect(find.text(ShutoffCopy.errorMessage), findsOneWidget);
        expect(find.text('Try again'), findsOneWidget);
      },
    );

    testWidgets('loading shows the skeleton', (tester) async {
      await pumpScreen(
        tester,
        _screen('water'),
        viewport: kViewports[1],
        wrap: scoped(emergencyOverrides(HangingRepository())),
      );
      expect(find.byType(ShutoffDetailSkeleton), findsOneWidget);
    });

    testWidgets('Edit opens the Setup sheet with the saved location', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _screen('water'),
        viewport: kViewports[1],
        wrap: scoped(emergencyOverrides(populatedRepo())),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text(ShutoffCopy.edit));
      await tester.pumpAndSettle();
      expect(find.text('Edit water shutoff.'), findsOneWidget);
      expect(
        find.text('Basement, on the pipe left of the water heater'),
        findsWidgets,
      );
    });
  });
}
