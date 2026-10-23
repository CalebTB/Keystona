import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/hub_copy.dart';
import 'package:keystona/features/emergency/repositories/emergency_repository.dart';
import 'package:keystona/features/emergency/screens/emergency_hub_screen.dart';
import 'package:keystona/features/emergency/widgets/emergency_hub_skeleton.dart';
import 'package:keystona/features/emergency/widgets/hub/call_911_card.dart';
import 'package:keystona/features/emergency/widgets/hub/hub_call_button.dart';
import 'package:keystona/features/emergency/widgets/hub/hub_status_pill.dart';

import '../../support/fake_emergency_repository.dart';
import '../../support/responsive_harness.dart';
import 'emergency_test_data.dart';

Widget _screen() => const EmergencyHubScreen();

/// Scrolls the page to its end: on a small phone at large text the error sits
/// below Call 911 and the page scrolls to it.
Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
  await tester.pump();
}

void main() {
  group('Hub, everything set up', () {
    testLoaded(
      'populated',
      _screen,
      populatedRepo,
      check: (tester, viewport) async {
        final width = viewport.size.width;
        final content = contentWidth(viewport);

        // Call 911 spans the content width.
        final call = tester.getRect(find.byType(Call911Card));
        expect(call.width, greaterThan(content * 0.8));
        expect(call.left, greaterThanOrEqualTo((width - content) / 2));

        // Header: eyebrow, then the title, left aligned.
        expect(find.text('WORKS OFFLINE · SYNCED 4 MIN AGO'), findsOneWidget);
        expect(find.text('1428 Elm Hollow · 4 of 5 ready'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Emergency')).dx,
          lessThan(width * 0.3),
        );

        // Shutoffs: water, electrical, then the not-set-up gas row.
        final water = tester.getTopLeft(find.text('Water')).dy;
        final electrical = tester.getTopLeft(find.text('Electrical panel')).dy;
        final gas = tester.getTopLeft(find.text('Gas')).dy;
        expect(water, lessThan(electrical));
        expect(electrical, lessThan(gas));
        expect(find.text('SHUTOFFS · 2 OF 3 READY'), findsOneWidget);
        expect(
          find.text('BALL VALVE · TURN CLOCKWISE · +2 LOCAL'),
          findsOneWidget,
        );
        expect(find.text(HubCopy.setItUp), findsOneWidget);

        // Status pills sit at the right end of their rows.
        final pill = tester.getTopRight(find.byType(HubStatusPill).first);
        expect(pill.dx, greaterThan(width / 2));
        expect(pill.dx, greaterThan(tester.getTopRight(find.text('Water')).dx));

        // Call buttons are at the right edge, titles at the left.
        final buttons = find.byType(HubCallButton);
        expect(buttons, findsNWidgets(3));
        for (var i = 0; i < 3; i++) {
          expect(tester.getTopRight(buttons.at(i)).dx, greaterThan(width / 2));
        }
        expect(
          tester.getTopLeft(find.text('J&R Plumbing')).dx,
          lessThan(tester.getTopLeft(buttons.first).dx),
        );
        expect(find.text('24/7'), findsOneWidget);
        expect(find.text('WHO TO CALL · 2 PINNED'), findsOneWidget);
        expect(find.text('All 2'), findsOneWidget);
        expect(find.text('Homeowners · Statewide Mutual'), findsOneWidget);
      },
    );
  });

  group('Empty', () {
    testLoaded(
      'nothing set up',
      _screen,
      FakeEmergencyRepository.new,
      check: (tester, viewport) async {
        expect(find.text('NOTHING SET UP YET'), findsOneWidget);
        expect(find.text('Be ready before you need it'), findsOneWidget);
        expect(find.text('0 OF 5 READY'), findsOneWidget);
        expect(find.byType(Call911Card), findsOneWidget);

        // The checklist runs in kit order and the CTA sits below it.
        final ys = [
          for (final t in [
            'Water shutoff',
            'Gas shutoff',
            'Electrical panel',
            'Who to call',
            'Insurance',
          ])
            tester.getTopLeft(find.text(t)).dy,
        ];
        expect([...ys]..sort(), ys);
        final cta = tester.getRect(find.text('Set up the water shutoff'));
        expect(cta.top, greaterThan(ys.last));
        // The CTA is centred in the content column.
        expect(
          cta.center.dx,
          closeTo(viewport.size.width / 2, viewport.size.width * 0.05),
        );
      },
    );
  });

  group('States', () {
    testWidgets('loading shows the skeleton', (tester) async {
      await pumpScreen(
        tester,
        _screen,
        viewport: kViewports[1],
        wrap: scoped(emergencyOverrides(HangingRepository())),
      );
      await tester.pump();
      expect(find.byType(EmergencyHubSkeleton), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testLoaded(
      'error keeps Call 911 and offers a retry',
      _screen,
      () => FakeEmergencyRepository()..failWith = Exception('boom'),
      check: (tester, viewport) async {
        expect(find.byType(Call911Card), findsOneWidget);
        await _scrollToEnd(tester);
        expect(find.text(HubCopy.errorMessage), findsOneWidget);
        expect(find.text('Try again'), findsOneWidget);
      },
    );

    testLoaded(
      'no property says to add the home',
      _screen,
      () => FakeEmergencyRepository(hasProperty: false),
      check: (tester, viewport) async {
        expect(find.byType(Call911Card), findsOneWidget);
        await _scrollToEnd(tester);
        expect(find.text(HubCopy.noPropertyMessage), findsOneWidget);
      },
    );

    testWidgets('a retry loads the Hub', (tester) async {
      final repo = FakeEmergencyRepository()..failWith = Exception('boom');
      await pumpScreen(
        tester,
        _screen,
        viewport: kViewports[1],
        wrap: scoped(emergencyOverrides(repo)),
      );
      await tester.pump();
      await tester.pump();
      repo.failWith = null;
      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump();
      expect(find.text('NOTHING SET UP YET'), findsOneWidget);
    });
  });

  group('Opening a shutoff to set up', () {
    testWidgets('tapping the gas row opens the Setup sheet', (tester) async {
      await pumpScreen(
        tester,
        _screen,
        viewport: kViewports[1],
        wrap: scoped(emergencyOverrides(populatedRepo())),
      );
      await tester.pump();
      await tester.pump();
      await tester.ensureVisible(find.text(HubCopy.setItUp));
      await tester.tap(find.text(HubCopy.setItUp));
      await tester.pumpAndSettle();
      expect(find.text('Set up gas shutoff.'), findsOneWidget);
      expect(find.text('Mark as ready'), findsOneWidget);
    });

    testWidgets('offline, it says editing needs a connection', (tester) async {
      await pumpScreen(
        tester,
        _screen,
        viewport: kViewports[1],
        wrap: scoped(emergencyOverrides(populatedRepo(), online: false)),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();
      await tester.ensureVisible(find.text(HubCopy.setItUp));
      await tester.tap(find.text(HubCopy.setItUp));
      await tester.pump();
      await tester.pump();
      expect(find.text(HubCopy.needsConnection), findsOneWidget);
      expect(find.text('Mark as ready'), findsNothing);
    });
  });

  test('the Hub depends on the repository interface only', () {
    expect(FakeEmergencyRepository(), isA<EmergencyRepository>());
  });
}
