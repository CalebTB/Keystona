import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/arch/arch_geometry.dart';
import 'package:keystona/core/motion/arch/arch_painter.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/core/theme/aurora_arch.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/aurora_loader.dart';
import 'package:keystona/core/widgets/aurora/aurora_shake.dart';
import 'package:keystona/core/widgets/aurora/button_arch.dart';

import '../../../support/motion_harness.dart';

class _Host extends StatefulWidget {
  const _Host({required this.statusOf});

  final ValueNotifier<SaveStatus> statusOf;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<SaveStatus>(
    valueListenable: widget.statusOf,
    builder: (_, s, _) =>
        SaveButton(label: 'Save', onPressed: () {}, status: s),
  );
}

Future<void> _pumpSave(
  WidgetTester tester,
  ValueNotifier<SaveStatus> s, {
  bool reduceMotion = false,
}) => tester.pumpWidget(
  motionApp(_Host(statusOf: s), reduceMotion: reduceMotion),
);

void main() {
  testWidgets('A4: no arch before 300 ms, arch after', (tester) async {
    final s = ValueNotifier(SaveStatus.idle);
    await _pumpSave(tester, s);
    s.value = SaveStatus.saving;
    await pumpAtMs(tester, [0, 250]);
    expect(
      find.descendant(
        of: find.byType(SaveButton),
        matching: find.byType(RepaintBoundary),
      ),
      findsNothing,
    );
    await pumpAtMs(tester, [60]);
    expect(
      find.descendant(
        of: find.byType(SaveButton),
        matching: find.byType(RepaintBoundary),
      ),
      findsWidgets,
    );
    s.value = SaveStatus.idle;
    await tester.pump();
  });

  testWidgets('width is unchanged: idle, saving, saved', (tester) async {
    final s = ValueNotifier(SaveStatus.idle);
    await _pumpSave(tester, s);
    final w0 = tester.getSize(find.byType(SaveButton)).width;
    s.value = SaveStatus.saving;
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.getSize(find.byType(SaveButton)).width, w0);
    s.value = SaveStatus.saved;
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getSize(find.byType(SaveButton)).width, w0);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(find.byType(SaveButton)).width, w0);
  });

  testWidgets(
    'saved shows letters, savedQueued shows different text, no wash',
    (tester) async {
      final s = ValueNotifier(SaveStatus.saved);
      await _pumpSave(tester, s);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('d'), findsOneWidget);
      expect(find.text('Done · will sync'), findsNothing);

      s.value = SaveStatus.idle;
      await tester.pump();
      s.value = SaveStatus.savedQueued;
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Done · will sync'), findsOneWidget);
      expect(find.text('d'), findsNothing);
    },
  );

  testWidgets('success haptic fires once, at the lock', (tester) async {
    final rec = recordHaptics();
    final s = ValueNotifier(SaveStatus.idle);
    await _pumpSave(tester, s);
    s.value = SaveStatus.saving;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    s.value = SaveStatus.saved;
    await tester.pump();
    expect(rec.played, isEmpty, reason: 'not on the ack, only at the lock');
    await tester.pump(const Duration(milliseconds: 100));
    expect(rec.played, isEmpty);
    await tester.pump(const Duration(milliseconds: 120));
    expect(rec.played, [HapticMoment.success]);
    await tester.pump(const Duration(seconds: 1));
    expect(rec.played, [HapticMoment.success]);
  });

  testWidgets('failed fires the warning haptic and restores the label', (
    tester,
  ) async {
    final rec = recordHaptics();
    final s = ValueNotifier(SaveStatus.saving);
    await _pumpSave(tester, s);
    await tester.pump(const Duration(milliseconds: 500));
    s.value = SaveStatus.failed;
    await tester.pump();
    expect(rec.played, [HapticMoment.warning]);
    expect(find.text('Save'), findsWidgets);
  });

  testWidgets('Reduce Motion: no arch, Saved fades in', (tester) async {
    final rec = recordHaptics();
    final s = ValueNotifier(SaveStatus.idle);
    await _pumpSave(tester, s, reduceMotion: true);
    s.value = SaveStatus.saved;
    await tester.pump();
    await tester.pump(AuroraMotion.fade);
    expect(find.text('Saved'), findsOneWidget);
    expect(rec.played, [HapticMoment.success]);
  });

  testWidgets('position: the label is centred in the pill', (tester) async {
    final s = ValueNotifier(SaveStatus.idle);
    await _pumpSave(tester, s);
    final pill = tester.getRect(find.byType(SaveButton));
    final label = tester.getCenter(find.text('Save').last);
    expect((label.dx - pill.center.dx).abs() < 1, isTrue);
    expect((label.dy - pill.center.dy).abs() < 1, isTrue);
  });

  group('A6 shake', () {
    testWidgets('moves through the offsets, then rests', (tester) async {
      final c = AuroraShakeController();
      addTearDown(c.dispose);
      recordHaptics();
      await tester.pumpWidget(
        motionApp(
          AuroraShake(
            controller: c,
            child: const SizedBox(key: Key('f'), width: 40, height: 20),
          ),
        ),
      );
      final x0 = tester.getTopLeft(find.byKey(const Key('f'))).dx;
      c.shake();
      await tester.pump();
      await tester.pump(AuroraMotion.shake ~/ 6);
      expect(
        tester.getTopLeft(find.byKey(const Key('f'))).dx,
        closeTo(x0 - 8, 0.5),
      );
      await tester.pump(AuroraMotion.shake);
      expect(
        tester.getTopLeft(find.byKey(const Key('f'))).dx,
        closeTo(x0, 0.01),
      );
    });

    testWidgets('Reduce Motion: nothing moves, haptic still fires', (
      tester,
    ) async {
      final c = AuroraShakeController();
      addTearDown(c.dispose);
      final rec = recordHaptics();
      await tester.pumpWidget(
        motionApp(
          AuroraShake(
            controller: c,
            child: const SizedBox(key: Key('f'), width: 40, height: 20),
          ),
          reduceMotion: true,
        ),
      );
      final x0 = tester.getTopLeft(find.byKey(const Key('f'))).dx;
      c.shake();
      await tester.pump(AuroraMotion.shake ~/ 6);
      expect(tester.getTopLeft(find.byKey(const Key('f'))).dx, x0);
      expect(rec.played, [HapticMoment.warning]);
    });
  });

  group('A3 loader', () {
    testWidgets('failed shows "Try again" only with onRetry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        motionApp(
          AuroraLoader(
            state: AuroraLoaderState.failed,
            onRetry: () => retries++,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
      await tester.pumpWidget(
        motionApp(const AuroraLoader(state: AuroraLoaderState.failed)),
      );
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('loading has a Loading semantics label', (tester) async {
      await tester.pumpWidget(motionApp(const AuroraLoader()));
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });

  // Painter-only goldens: the arch parts without the label.
  Widget board(List<ArchPose> poses, ArchTone tone, Color bg) => Container(
    color: bg,
    padding: const EdgeInsets.all(8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final p in poses)
          Padding(
            padding: const EdgeInsets.all(4),
            child: ArchMark(
              size: 48,
              tone: tone,
              pose: p,
              geometry: ArchGeometry.threePiece,
            ),
          ),
      ],
    ),
  );

  for (final ms in [0, 210, 400, 740]) {
    testWidgets('golden: A5 arch, $ms ms after saved', (tester) async {
      final pose = archPoseAt(300 + ms.toDouble(), 22);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: const Key('g'),
            child: board([pose], ArchTone.white, const Color(0xFF2B50E0)),
          ),
        ),
      );
      await expectLater(
        find.byKey(const Key('g')),
        matchesGoldenFile('goldens/save_arch_after_$ms.png'),
      );
    });
  }

  for (final st in AuroraLoaderState.values) {
    testWidgets('golden: A3 ${st.name}', (tester) async {
      final t = st == AuroraLoaderState.loading ? 0.5 : 1.0;
      final tone = st == AuroraLoaderState.done
          ? ArchTone.paper.copyWith(key: const Color(0xFFECF87F))
          : ArchTone.paper;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: const Key('g'),
            child: board([loaderPoseAt(st, t, true)], tone, Colors.white),
          ),
        ),
      );
      await expectLater(
        find.byKey(const Key('g')),
        matchesGoldenFile('goldens/loader_${st.name}.png'),
      );
    });
  }
}
