import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:keystona/features/home/services/setup_steps_service.dart';
import 'package:keystona/features/home/widgets/healthy/home_healthy_body.dart';
import 'package:keystona/features/home/widgets/home_body.dart';
import 'package:keystona/features/home/widgets/setup/home_empty_plain_body.dart';
import 'package:keystona/features/home/widgets/setup/setup_checklist_card.dart';
import 'package:keystona/features/home/widgets/setup/setup_copy.dart';
import 'package:keystona/features/home/widgets/setup/setup_one_liner.dart';
import 'package:keystona/features/home/widgets/shared/home_tab_activity.dart';

import '../../support/home_fixtures.dart';

class _Haptics implements HapticDriver {
  final List<HapticMoment> played = [];

  @override
  void play(HapticMoment moment) => played.add(moment);
}

/// 3 steps left: the four-step card.
HomeSnapshot _card() => _at(systems: 2);

/// 2 steps left: the one-liner.
HomeSnapshot _oneLiner() => _at(systems: 2, reviewed: true);

/// 1 step left: still the one-liner.
HomeSnapshot _lastLeft() => _at(
  systems: 2,
  reviewed: true,
  shutoffs: const ['water', 'gas', 'electrical'],
);

/// Every step done: the normal Home.
HomeSnapshot _all() => _at(
  systems: 2,
  reviewed: true,
  shutoffs: const ['water', 'gas', 'electrical'],
  documents: 1,
);

HomeSnapshot _at({
  int systems = 2,
  bool reviewed = false,
  List<String> shutoffs = const [],
  int documents = 0,
}) {
  final counts = HomeCounts(
    systems: systems,
    shutoffsComplete: shutoffs,
    documents: documents,
    remindersSuggested: 24,
    systemNames: const ['Furnace'],
  );
  return HomeFixtures.sparse().copyWith(
    counts: counts,
    setupSteps: SetupStepsService.build(counts, remindersReviewed: reviewed),
  );
}

Widget _host(HomeSnapshot snapshot, {bool reduce = false}) => ProviderScope(
  overrides: [homeUserIdProvider.overrideWith((ref) => 'user-a')],
  child: MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
      child: child!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(child: HomeBody(snapshot: snapshot)),
    ),
  ),
);

double _ring(WidgetTester tester) {
  final paints = tester.widgetList<CustomPaint>(
    find.descendant(
      of: find.byType(SetupOneLiner),
      matching: find.byType(CustomPaint),
    ),
  );
  // The ring is the only painter of the circle with a `progress`.
  for (final p in paints) {
    try {
      return (p.painter as dynamic).progress as double;
    } catch (_) {}
  }
  throw StateError('no ring painter');
}

void main() {
  late _Haptics haptics;

  setUp(() {
    haptics = _Haptics();
    AuroraHaptics.debugDriver = haptics;
    AuroraHaptics.debugReset();
    // A fake clock 1 s apart per haptic: the 50 ms throttle (real time) must
    // not hide a second fire, which made this test pass or fail by machine speed.
    var clock = Duration.zero;
    AuroraHaptics.debugNow = () => clock += const Duration(seconds: 1);
    HomeTabActivity.debugActive = true;
  });

  tearDown(() {
    AuroraHaptics.debugDriver = null;
    HomeTabActivity.debugActive = null;
  });

  Future<void> sized(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('card to one-liner crossfades, and the height glides', (
    tester,
  ) async {
    await sized(tester);
    await tester.pumpWidget(_host(_card()));
    final start = tester.getSize(find.byType(HomeBody)).height;
    expect(find.byType(SetupChecklistCard), findsOneWidget);

    await tester.pumpWidget(_host(_oneLiner()));
    await tester.pump(const Duration(milliseconds: 100));
    // Mid swap: both layouts are mounted, not a hard cut.
    expect(find.byType(SetupChecklistCard), findsOneWidget);
    expect(find.byType(SetupOneLiner), findsOneWidget);
    final mid = tester.getSize(find.byType(HomeBody)).height;

    await tester.pumpAndSettle();
    expect(find.byType(SetupChecklistCard), findsNothing);
    final end = tester.getSize(find.byType(HomeBody)).height;
    expect(start, isNot(end));
    expect(mid, isNot(start));
    expect(mid, isNot(end));
  });

  testWidgets('day one to the card swaps with a crossfade too', (tester) async {
    await sized(tester);
    await tester.pumpWidget(_host(HomeFixtures.emptyPlain()));
    expect(find.byType(HomeEmptyPlainBody), findsOneWidget);
    await tester.pumpWidget(_host(_card()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(HomeEmptyPlainBody), findsOneWidget);
    expect(find.byType(SetupChecklistCard), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(HomeEmptyPlainBody), findsNothing);
  });

  testWidgets('the one-liner ring fills from the old fraction to the new', (
    tester,
  ) async {
    await sized(tester);
    await tester.pumpWidget(_host(_card()));
    await tester.pumpWidget(_host(_oneLiner()));
    await tester.pump(const Duration(milliseconds: 60));
    final mid = _ring(tester);
    expect(mid, greaterThan(0.25));
    expect(mid, lessThan(0.5));
    await tester.pumpAndSettle();
    expect(_ring(tester), 0.5);
  });

  testWidgets('first load shows the end state with nothing running', (
    tester,
  ) async {
    await sized(tester);
    await tester.pumpWidget(_host(_oneLiner()));
    expect(_ring(tester), 0.5);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a change while another tab is active shows the end state', (
    tester,
  ) async {
    await sized(tester);
    await tester.pumpWidget(_host(_card()));
    HomeTabActivity.debugActive = false;
    await tester.pumpWidget(_host(_oneLiner()));
    await tester.pump();
    expect(find.byType(SetupChecklistCard), findsNothing);
    expect(_ring(tester), 0.5);
    // One frame later nothing is left running (no crossfade, no ring).
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the last step shows "Your home is set up.", then moves on', (
    tester,
  ) async {
    await sized(tester);
    await tester.pumpWidget(_host(_lastLeft()));
    await tester.pumpWidget(_host(_all()));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text(SetupCopy.allDoneTitle), findsOneWidget);
    expect(find.byType(HomeHealthyBody), findsNothing);
    expect(haptics.played, [HapticMoment.success]);

    await tester.pumpAndSettle();
    expect(find.text(SetupCopy.allDoneTitle), findsNothing);
    expect(find.byType(HomeHealthyBody), findsOneWidget);
  });

  testWidgets('a step plays once per session', (tester) async {
    await sized(tester);
    await tester.pumpWidget(_host(_lastLeft()));
    await tester.pumpWidget(_host(_all()));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host(_lastLeft()));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_host(_all()));
    await tester.pump();
    expect(find.text(SetupCopy.allDoneTitle), findsNothing);
    expect(find.byType(HomeHealthyBody), findsOneWidget);
    expect(haptics.played, hasLength(1));
  });

  testWidgets('Reduce Motion: the end state at once, no haptic', (
    tester,
  ) async {
    await sized(tester);
    await tester.pumpWidget(_host(_lastLeft(), reduce: true));
    await tester.pumpWidget(_host(_all(), reduce: true));
    await tester.pump();
    expect(find.text(SetupCopy.allDoneTitle), findsNothing);
    expect(find.byType(HomeHealthyBody), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.hasRunningAnimations, isFalse);
    expect(haptics.played, isEmpty);
  });
}
