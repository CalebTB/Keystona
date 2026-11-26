import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/arch/arch_painter.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/theme/aurora_arch.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';

class _Recorder implements HapticDriver {
  final List<HapticMoment> played = [];
  @override
  void play(HapticMoment moment) => played.add(moment);
}

void main() {
  group('pull poses', () {
    test(
      'stones appear one by one in board order, keystone at the trigger',
      () {
        double op(ArchPose p, int i) => p.stone(i).opacity;
        final none = AuroraArchRefresh.pullPose(0.05);
        for (var i = 0; i < 5; i++) {
          expect(op(none, i), 0, reason: 'stone $i hidden at the start');
        }
        final first = AuroraArchRefresh.pullPose(0.30);
        expect(op(first, 0), 1);
        expect(op(first, 4), 0);
        final third = AuroraArchRefresh.pullPose(0.70);
        expect(
          [op(third, 0), op(third, 4), op(third, 1), op(third, 3)],
          [1, 1, 1, 0],
        );
        final all = AuroraArchRefresh.pullPose(0.90);
        expect(op(all, 3), 1);
        expect(op(all, 2), 0, reason: 'keystone not before the threshold');
        final armed = AuroraArchRefresh.pullPose(1);
        expect(op(armed, 2), 1);
        expect(armed.stone(2).offset.dy, -16);
      },
    );

    test('stones landed counts the spans passed', () {
      expect(AuroraArchRefresh.stonesLanded(0.0), 0);
      expect(AuroraArchRefresh.stonesLanded(0.5), 2);
      expect(AuroraArchRefresh.stonesLanded(1), 4);
    });
  });

  group('lock', () {
    test('succeeded locks lime with an olive edge, failed stays coral', () {
      final ok = AuroraArchRefresh.lockKeystone(1, succeeded: true);
      final bad = AuroraArchRefresh.lockKeystone(1, succeeded: false);
      expect(ok.$1, 0);
      expect(ok.$2, AuroraColors.lime);
      expect(ok.$3, AuroraColors.olive);
      expect(bad.$2, AuroraColors.coral);
      expect(bad.$3, AuroraColors.coral);
      expect(AuroraArchRefresh.lockKeystone(0, succeeded: true).$1, -16);
    });

    test('the bob stays between its high and low', () {
      for (var t = 0.0; t <= 1; t += 0.05) {
        final y = AuroraArchRefresh.bobOffset(t);
        expect(y, inInclusiveRange(-17, -12));
      }
    });
  });

  group('widget', () {
    late _Recorder haptics;

    setUp(() {
      haptics = _Recorder();
      AuroraHaptics.debugDriver = haptics;
      var ms = 0;
      AuroraHaptics.debugNow = () => Duration(milliseconds: ms += 100);
    });

    tearDown(AuroraHaptics.debugReset);

    Widget host(Future<void> Function() onRefresh, {bool reduce = false}) =>
        CupertinoApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                AuroraArchRefresh(onRefresh: onRefresh),
                const SliverToBoxAdapter(child: SizedBox(height: 800)),
              ],
            ),
          ),
        );

    testWidgets('a pull past the trigger refreshes, ticks and locks', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(host(() async => calls++));
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(calls, 1);
      expect(
        haptics.played.where((m) => m == HapticMoment.light).length,
        4,
        reason: 'one tick per stone',
      );
      await tester.pumpAndSettle();
      expect(haptics.played, contains(HapticMoment.firm));
    });

    testWidgets(
      'the keystone ends lime with an olive edge; failure stays coral',
      (tester) async {
        Future<List<ArchTone>> tones(Future<void> Function() refresh) async {
          await tester.pumpWidget(host(refresh));
          await tester.fling(
            find.byType(CustomScrollView),
            const Offset(0, 300),
            1000,
          );
          final seen = <ArchTone>[];
          for (var i = 0; i < 40; i++) {
            await tester.pump(const Duration(milliseconds: 50));
            for (final m in tester.widgetList<ArchMark>(
              find.byType(ArchMark),
            )) {
              seen.add(m.tone);
            }
          }
          await tester.pumpAndSettle();
          return seen;
        }

        final ok = await tones(() async {});
        final locked = ok.where((t) => t.key == AuroraColors.lime);
        expect(locked, isNotEmpty);
        expect(locked.first.keyStroke, AuroraColors.olive);
        expect(ok.where((t) => t.key == AuroraColors.olive), isEmpty);

        final bad = await tones(() async => throw StateError('x'));
        expect(bad.where((t) => t.key == AuroraColors.lime), isEmpty);
        expect(bad.last.key, AuroraColors.coral);
      },
    );

    testWidgets('a failed refresh does not fire the lock haptic', (
      tester,
    ) async {
      await tester.pumpWidget(host(() async => throw StateError('x')));
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();
      expect(haptics.played, isNot(contains(HapticMoment.firm)));
    });

    testWidgets('Reduce Motion shows the text and no arch', (tester) async {
      await tester.pumpWidget(host(() async {}, reduce: true));
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(AuroraArchRefresh.updatingLabel), findsOneWidget);
      expect(find.byType(ArchMark), findsNothing);
      await tester.pumpAndSettle();
    });
  });
}
