import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/aurora_text_field.dart';
import 'package:keystona/features/emergency/hub_copy.dart';
import 'package:keystona/features/emergency/models/shutoff_detail.dart';
import 'package:keystona/features/emergency/providers/shutoff_photo_source.dart';
import 'package:keystona/features/emergency/shutoff_copy.dart';
import 'package:keystona/features/emergency/widgets/shutoff_setup/shutoff_local_sheet.dart';
import 'package:keystona/features/emergency/widgets/shutoff_setup/shutoff_photo_slot.dart';
import 'package:keystona/features/emergency/widgets/shutoff_setup/shutoff_setup_sheet.dart';

import '../../support/fake_emergency_repository.dart';
import '../../support/responsive_harness.dart';
import '../../support/shake_probe.dart';
import 'emergency_test_data.dart';

/// A page with one button that opens [open].
class _Host extends ConsumerWidget {
  const _Host(this.open);

  final Future<void> Function(BuildContext context, WidgetRef ref) open;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => open(context, ref),
            child: const Text('open'),
          ),
        ),
      );
}

Widget Function() _setupHost(String type) => () => _Host(
      (context, ref) => ShutoffSetupSheet.open(context, ref, type),
    );

Future<void> _openSheet(
  WidgetTester tester,
  Widget Function() host,
  FakeEmergencyRepository repo, {
  TestViewport? viewport,
  double scale = 1.0,
  bool online = true,
  List<Override> extra = const [],
}) async {
  await pumpScreen(
    tester,
    host,
    viewport: viewport ?? kViewports[1],
    textScale: scale,
    wrap: scoped([...emergencyOverrides(repo, online: online), ...extra]),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

bool _saveEnabled(WidgetTester tester) =>
    tester.widget<SaveButton>(find.byType(SaveButton)).onPressed != null;

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  group('Setup sheet', () {
    for (final type in ['water', 'gas', 'electrical']) {
      for (final viewport in activeViewports) {
        for (final scale in scalesFor(viewport)) {
          testWidgets('$type fits @ ${viewport.name}, text x$scale', (
            tester,
          ) async {
            await _openSheet(
              tester,
              _setupHost(type),
              FakeEmergencyRepository(),
              viewport: viewport,
              scale: scale,
            );
            expect(tester.takeException(), isNull);
            expect(find.text('Mark as ready'), findsOneWidget);
          });
        }
      }
    }

    testWidgets('header: Cancel at the left, Save at the right', (tester) async {
      await _openSheet(tester, _setupHost('gas'), FakeEmergencyRepository());
      final width = kViewports[1].size.width;
      expect(find.text('Set up gas shutoff.'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Cancel')).dx, lessThan(width * 0.25));
      expect(
        tester.getTopRight(find.byType(SaveButton)).dx,
        greaterThan(width * 0.75),
      );
      final title = tester.getCenter(find.text('Set up gas shutoff.')).dx;
      expect(title, closeTo(width / 2, width * 0.1));
    });

    testWidgets('the gas form opens with the safety note', (tester) async {
      await _openSheet(tester, _setupHost('gas'), FakeEmergencyRepository());
      expect(find.textContaining('Smell gas?'), findsOneWidget);
    });

    testWidgets('water has no safety note, gas company or breakers', (
      tester,
    ) async {
      await _openSheet(tester, _setupHost('water'), FakeEmergencyRepository());
      expect(find.textContaining('Smell gas?'), findsNothing);
      expect(find.text(ShutoffCopy.gasCompany), findsNothing);
      expect(find.text(ShutoffCopy.addBreaker), findsNothing);
      expect(find.text('Lever'), findsOneWidget);
    });

    testWidgets('Mark as ready with WHERE IS IT empty saves nothing and shows '
        'help, with no shake', (tester) async {
      final repo = FakeEmergencyRepository();
      final before = repo.shutoffs.where((s) => s.isComplete).length;
      await _openSheet(tester, _setupHost('gas'), repo);
      expect(_saveEnabled(tester), isTrue);
      await tester.tap(find.byType(SaveButton));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(ShutoffCopy.whereMissing.toUpperCase()), findsOneWidget);
      expect(repo.shutoffs.where((s) => s.isComplete).length, before);
      expect(anyShaking(tester), isFalse);
      await tester.enterText(find.byType(TextField).first, 'At the meter');
      await tester.pump();
      expect(find.text(ShutoffCopy.whereMissing.toUpperCase()), findsNothing);
    });

    testWidgets('saving sets up the shutoff, marks it ready and closes', (
      tester,
    ) async {
      final repo = FakeEmergencyRepository();
      await _openSheet(tester, _setupHost('gas'), repo);
      await tester.enterText(find.byType(TextField).first, 'At the meter');
      await tester.pump();
      await tester.tap(find.byType(SaveButton));
      await tester.pumpAndSettle();

      final saved = repo.shutoffs.single;
      expect(saved.utilityType, 'gas');
      expect(saved.locationDescription, 'At the meter');
      expect(saved.isComplete, isTrue);
      expect(saved.valveType, 'lever');
      expect(saved.turnDirection, 'clockwise');
      expect(find.text('Mark as ready'), findsNothing);
    });

    testWidgets('a failed save keeps the sheet open and says so', (
      tester,
    ) async {
      final repo = FakeEmergencyRepository();
      await _openSheet(tester, _setupHost('water'), repo);
      await tester.enterText(find.byType(TextField).first, 'Basement');
      await tester.pump();
      repo.failWith = Exception('boom');
      await tester.tap(find.byType(SaveButton));
      await tester.pump();
      await tester.pump();
      expect(find.text(ShutoffCopy.savedFailed), findsOneWidget);
      expect(find.text('Mark as ready'), findsOneWidget);
      expect(_saveEnabled(tester), isTrue);
    });

    testWidgets('editing a ready shutoff reads Save and keeps its values', (
      tester,
    ) async {
      final repo = populatedRepo();
      await _openSheet(tester, _setupHost('water'), repo);
      expect(find.text('Edit water shutoff.'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(_saveEnabled(tester), isTrue);
      await tester.enterText(
        find.byType(TextField).first,
        'Basement, by the heater',
      );
      await tester.pump();
      await tester.tap(find.byType(SaveButton));
      await tester.pumpAndSettle();
      final water = repo.shutoffs.firstWhere((s) => s.utilityType == 'water');
      expect(water.locationDescription, 'Basement, by the heater');
      expect(water.isComplete, isTrue);
    });

    testWidgets('electrical: a breaker is added, typed and saved', (
      tester,
    ) async {
      final repo = FakeEmergencyRepository();
      await _openSheet(tester, _setupHost('electrical'), repo);
      await tester.enterText(find.byType(TextField).first, 'Garage');
      await tester.ensureVisible(find.text(ShutoffCopy.addBreaker));
      await tester.tap(find.text(ShutoffCopy.addBreaker));
      await tester.pump();
      final fields = find.byType(AuroraTextField);
      final before = tester.widgetList(fields).length;
      expect(before, greaterThan(4));
      // The new card's number field is the one right after the main fields.
      final numberField = find.widgetWithText(AuroraTextField, ShutoffCopy.breakerNumber);
      await tester.ensureVisible(numberField);
      await tester.enterText(
        find.descendant(of: numberField, matching: find.byType(TextField)),
        '7',
      );
      await tester.pump();
      await tester.tap(find.byType(SaveButton));
      await tester.pumpAndSettle();
      expect(repo.shutoffs.single.circuitDirectory.single['number'], '7');
    });

    testWidgets('a picked photo is uploaded on save', (tester) async {
      final repo = FakeEmergencyRepository();
      await _openSheet(
        tester,
        _setupHost('water'),
        repo,
        extra: [
          shutoffPhotoSourceProvider.overrideWithValue((_) async => _png),
        ],
      );
      await tester.enterText(find.byType(TextField).first, 'Basement');
      final slot = find.byType(ShutoffPhotoSlot).first;
      await tester.ensureVisible(slot);
      await tester.tap(slot);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byType(SaveButton));
      await tester.pumpAndSettle();
      expect(repo.photos.single.photoType, 'wide');
    });

    testWidgets('offline, it says editing needs a connection', (tester) async {
      await _openSheet(
        tester,
        _setupHost('gas'),
        FakeEmergencyRepository(),
        online: false,
      );
      expect(find.text(HubCopy.needsConnection), findsOneWidget);
      expect(find.text('Mark as ready'), findsNothing);
    });
  });

  group('Local sheet', () {
    Future<void> openLocal(
      WidgetTester tester,
      FakeEmergencyRepository repo, {
      String? editing,
      TestViewport? viewport,
      double scale = 1.0,
    }) async {
      final ShutoffDetail? detail = await repo.fetchShutoffDetail('water');
      await _openSheet(
        tester,
        () => _Host(
          (context, ref) => ShutoffLocalSheet.open(
            context,
            ref,
            detail!,
            existing: editing == null
                ? null
                : detail.locals.firstWhere((l) => l.id == editing),
          ),
        ),
        repo,
        viewport: viewport,
        scale: scale,
      );
    }

    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('fits @ ${viewport.name}, text x$scale', (tester) async {
          await openLocal(
            tester,
            populatedRepo(),
            viewport: viewport,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(find.text('Add a local shutoff.'), findsOneWidget);
        });
      }
    }

    testWidgets('Save needs CONTROL and WHERE; a chip fills CONTROL', (
      tester,
    ) async {
      final repo = populatedRepo();
      await openLocal(tester, repo);
      expect(_saveEnabled(tester), isTrue);
      await tester.tap(find.byType(SaveButton));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(ShutoffCopy.controlMissing.toUpperCase()), findsOneWidget);
      expect(find.text(ShutoffCopy.whereMissing.toUpperCase()), findsOneWidget);
      expect(repo.locals.length, 2);
      expect(anyShaking(tester), isFalse);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Toilet'));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField).at(1),
        'Behind the toilet',
      );
      await tester.pump();
      expect(_saveEnabled(tester), isTrue);
      await tester.tap(find.byType(SaveButton));
      await tester.pumpAndSettle();
      final added = repo.locals.last;
      expect(added.label, 'Toilet');
      expect(added.locationDescription, 'Behind the toilet');
      expect(added.handleType, 'oval');
      expect(repo.locals.length, 3);
    });

    testWidgets('editing prefills the fields and shows Delete', (tester) async {
      final repo = populatedRepo();
      await openLocal(tester, repo, editing: 'l1');
      expect(find.text('Edit local shutoff.'), findsOneWidget);
      expect(find.text('Upstairs bathroom'), findsWidgets);
      await tester.ensureVisible(find.text(ShutoffCopy.deleteLocal));
      expect(find.text(ShutoffCopy.deleteLocal), findsOneWidget);
    });

    testWidgets('deleting asks first, then removes the local', (tester) async {
      final repo = populatedRepo();
      await openLocal(tester, repo, editing: 'l1');
      await tester.ensureVisible(find.text(ShutoffCopy.deleteLocal));
      await tester.tap(find.text(ShutoffCopy.deleteLocal));
      await tester.pumpAndSettle();
      expect(find.text(ShutoffCopy.deleteTitle), findsOneWidget);
      expect(repo.locals.length, 2);
      await tester.tap(find.text(ShutoffCopy.deleteConfirm));
      await tester.pumpAndSettle();
      expect(repo.locals.map((l) => l.id), ['l2']);
      expect(find.text('Edit local shutoff.'), findsNothing);
    });

    testWidgets('cancelling the confirm keeps the local', (tester) async {
      final repo = populatedRepo();
      await openLocal(tester, repo, editing: 'l1');
      await tester.ensureVisible(find.text(ShutoffCopy.deleteLocal));
      await tester.tap(find.text(ShutoffCopy.deleteLocal));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(repo.locals.length, 2);
      expect(find.text('Edit local shutoff.'), findsOneWidget);
    });
  });
}
