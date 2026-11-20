import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/core/motion/launch/launch_frame.dart';
import 'package:keystona/core/motion/launch/launch_gate.dart';
import 'package:keystona/core/motion/launch/launch_view.dart';
import 'package:keystona/core/motion/motion_flags.dart';
import 'package:keystona/core/motion/motion_prefs.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/motion_harness.dart';

Widget _app({bool skip = false, bool reduce = false, Set<MotionGroup> off = const {}}) =>
    motionApp(
      SizedBox.expand(
        child: LaunchGate(
          wordmark: 'Keystona',
          tagline: 'THE FULL RECORD OF YOUR HOME',
          skip: skip,
          child: const ColoredBox(color: Colors.white, child: Text('home')),
        ),
      ),
      reduceMotion: reduce,
      flagsOff: off,
    );

/// Lets the SharedPreferences read land (real async), builds the cover, then
/// runs the smooth frames the start gate waits for, so the animation clock
/// starts at 0 when this returns.
Future<void> _start(WidgetTester t, Widget app) async {
  await _load(t, app);
  for (var i = 0; i <= AuroraMotionLaunch.settleFrames; i++) {
    await t.pump(_frame);
  }
}

Future<void> _load(WidgetTester t, Widget app) async {
  await t.pumpWidget(app);
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await t.pump();
}

const _frame = Duration(milliseconds: 16);

Future<bool?> _seen(WidgetTester t) async => t.runAsync<bool?>(
      () async => (await SharedPreferences.getInstance())
          .getBool(MotionPrefs.firstLaunchArchSeenKey),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the router child is in the tree at frame 0 under the cover', (t) async {
    await t.pumpWidget(_app());
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(LaunchCover), findsOneWidget);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('home'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets('A1 plays on a fresh install and the flag is set afterwards', (t) async {
    await _start(t, _app());
    expect(await _seen(t), isNull);
    await t.pump(AuroraMotionLaunch.firstLaunch + const Duration(milliseconds: 50));
    await t.pump();
    expect(find.byType(LaunchCover), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(await _seen(t), isTrue);
  });

  testWidgets('a tap skips A1 to its end', (t) async {
    await _start(t, _app());
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(LaunchCover), findsOneWidget);
    await t.tap(find.byType(LaunchCover));
    await t.pump();
    // Only the exit fade is left.
    await t.pump(AuroraMotionLaunch.firstLaunch - Duration(milliseconds: AuroraMotionLaunch.firstLaunchPlayMs.round()) + const Duration(milliseconds: 50));
    await t.pump();
    expect(find.byType(LaunchCover), findsNothing);
    expect(await _seen(t), isTrue);
  });

  testWidgets('the cover holds its still frame while frames are slow, then '
      'starts at the cap', (t) async {
    SharedPreferences.setMockInitialValues({MotionPrefs.firstLaunchArchSeenKey: true});
    final haptics = recordHaptics();
    await _load(t, _app());
    // Janky start-up frames (100 ms apart) never count as smooth.
    for (var i = 0; i < 2; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(haptics.played, isEmpty, reason: 'still holding the launch frame');
    expect(find.byType(LaunchCover), findsOneWidget);
    // Past the cap it starts anyway; the drop locks 400 ms later.
    await t.pump(AuroraMotionLaunch.settleCapEveryDay);
    await t.pump(const Duration(milliseconds: 500));
    expect(haptics.played, contains(HapticMoment.success));
    await t.pumpAndSettle();
  });

  testWidgets('A1 ends on the arch, wordmark and tagline as one centred '
      'group, and holds it', (t) async {
    await _start(t, _app());
    await t.pump(Duration(milliseconds: AuroraMotionLaunch.buildToReal(2400).round()));
    await t.pump();
    final arch = t.getRect(find.byType(RepaintBoundary).last);
    final word = t.getRect(find.text('Keystona'));
    final tag = t.getRect(find.text('THE FULL RECORD OF YOUR HOME'));
    final screen = t.getRect(find.byType(LaunchCover));
    expect(word.top, greaterThan(arch.bottom));
    expect(tag.top, greaterThan(word.bottom));
    expect(word.center.dx, closeTo(screen.center.dx, 1));
    // The group (arch top to tagline bottom) is centred on the screen.
    expect((arch.top + tag.bottom) / 2, closeTo(screen.center.dy, 2));
    // Still there, fully shown, a second later (the hold).
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.byType(LaunchCover), findsOneWidget);
    expect(
      t.widget<Opacity>(find.ancestor(of: find.text('THE FULL RECORD OF YOUR HOME'), matching: find.byType(Opacity)).first).opacity,
      1,
    );
    await t.pumpAndSettle();
  });

  testWidgets('A2 plays when A1 has been seen, within 900 ms, and leaves the flag', (t) async {
    SharedPreferences.setMockInitialValues({MotionPrefs.firstLaunchArchSeenKey: true});
    final haptics = recordHaptics();
    await _start(t, _app());
    await t.pump(const Duration(milliseconds: 500));
    expect(haptics.played, contains(HapticMoment.success));
    expect(find.byType(LaunchCover), findsOneWidget);
    await t.pump(const Duration(milliseconds: 410));
    await t.pump();
    expect(find.byType(LaunchCover), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('Reduce Motion: A2 is a 150 ms fade of the still arch', (t) async {
    SharedPreferences.setMockInitialValues({MotionPrefs.firstLaunchArchSeenKey: true});
    await _start(t, _app(reduce: true));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(LaunchCover), findsOneWidget);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump();
    expect(find.byType(LaunchCover), findsNothing);
  });

  testWidgets('arch group off takes the Reduce Motion path', (t) async {
    SharedPreferences.setMockInitialValues({MotionPrefs.firstLaunchArchSeenKey: true});
    await _start(t, _app(off: {MotionGroup.arch}));
    await t.pump(const Duration(milliseconds: 200));
    await t.pump();
    expect(find.byType(LaunchCover), findsNothing);
  });

  testWidgets('no cover on an Emergency start', (t) async {
    await t.pumpWidget(_app(skip: true));
    expect(find.byType(LaunchCover), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  test('A2 frames: lifted at 0, locked at 480, clear at 900, pointers pass after the zoom starts', () {
    final first = LaunchFrame.at(LaunchKind.everyDay, 0);
    expect(first.pose.stone(2).offset.dy, -AuroraMotionLaunch.keystoneRaise);
    expect(first.coralOpacity, 1);
    expect(first.ignorePointers, isFalse);
    expect(LaunchFrame.at(LaunchKind.everyDay, 480).pose.stone(2).offset.dy, closeTo(0, 0.001));
    expect(LaunchFrame.at(LaunchKind.everyDay, 510).ignorePointers, isTrue);
    final end = LaunchFrame.at(LaunchKind.everyDay, 900);
    expect(end.coralOpacity, 0);
    expect(end.homeScale, 1);
    expect(LaunchFrame.totalFor(LaunchKind.everyDay, reduce: false).inMilliseconds, lessThanOrEqualTo(900));
  });

  test('frame 0 of A1 and A2 draws only coral, like the iOS launch screen '
      '(no logo before the animation)', () {
    final a1 = LaunchFrame.at(LaunchKind.firstLaunch, 0);
    final a2 = LaunchFrame.at(LaunchKind.everyDay, 0);
    for (final f in [a1, a2]) {
      expect(f.coralOpacity, 1);
      expect(f.wordmarkOpacity, 0);
      expect(f.taglineOpacity, 0);
      expect(f.ringOpacity, 0);
    }
    // A1: no piece of the arch is visible yet.
    expect(a1.pose.leftPier.opacity, 0);
    expect(a1.pose.rightPier.opacity, 0);
    for (var i = 0; i < 5; i++) {
      expect(a1.pose.stone(i).opacity, 0, reason: 'stone $i');
    }
    // A2: the arch layer is fully transparent.
    expect(a2.archOpacity, 0);
    // Same for the Reduce Motion paths.
    expect(LaunchFrame.at(LaunchKind.firstLaunch, 0, reduce: true).archOpacity, 0);
    expect(LaunchFrame.at(LaunchKind.everyDay, 0, reduce: true).archOpacity, 0);
  });
}
