import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_loop.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/projects/widgets/budget/receipt_fly/budget_receipt_fly.dart';
import 'package:keystona/features/projects/widgets/budget/receipt_fly/budget_receipt_fly_host.dart';

import '../../../support/motion_harness.dart';

const String _project = 'project-1';
const double _fraction = 0.5;
const Rect _thumb = Rect.fromLTWH(20, 400, 40, 40);

final GlobalKey _track = GlobalKey();

/// A page with a 200 x 10 bar track; [holdLog] records what the host showed.
class _Page extends StatelessWidget {
  const _Page(this.holdLog);

  final List<bool> holdLog;

  @override
  Widget build(BuildContext context) => BudgetReceiptFlyHost(
    projectId: _project,
    trackKey: _track,
    targetFraction: () => _fraction,
    builder: (context, holding) {
      holdLog.add(holding);
      return Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 50, top: 100),
          child: SizedBox(key: _track, width: 200, height: 10),
        ),
      );
    },
  );
}

BudgetReceiptFlight _flight() => BudgetReceiptFlight(
  projectId: _project,
  file: File('missing-receipt.jpg'),
  from: _thumb,
);

Future<BudgetReceiptFly> _pump(
  WidgetTester tester,
  List<bool> log, {
  bool reduceMotion = false,
}) async {
  debugMotionLoopsEnabled = false;
  logPlatformHaptics();
  await tester.pumpWidget(
    motionApp(_Page(log), reduceMotion: reduceMotion),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(BudgetReceiptFlyHost)),
  );
  return container.read(budgetReceiptFlyProvider);
}

void main() {
  testWidgets('a saved receipt flies from its thumbnail to the bar end', (
    tester,
  ) async {
    final log = <bool>[];
    final fly = await _pump(tester, log);
    expect(fly.hold(_project), isTrue);
    await tester.pump();
    expect(log.last, isTrue, reason: 'the bar waits while the receipt flies');

    fly.launch(_flight());
    await tester.pump();
    await tester.pump(); // post-frame: the flight is inserted

    final flying = find.byKey(BudgetReceiptFlyHost.flightKey);
    expect(flying, findsOneWidget);
    final image = find.descendant(
      of: flying,
      matching: find.byType(Image),
    );
    expect(tester.getRect(image), _thumb);

    await tester.pump(AuroraMotionBudgetFly.duration);
    await tester.pump(const Duration(milliseconds: 50));
    expect(flying, findsNothing, reason: 'the receipt is gone once landed');
    expect(log.last, isFalse, reason: 'the bar grows once it landed');
  });

  testWidgets('the receipt lands as a bar-high square at the fill end', (
    tester,
  ) async {
    final fly = await _pump(tester, <bool>[]);
    fly.hold(_project);
    fly.launch(_flight());
    await tester.pump();
    await tester.pump();
    // Just before it lands: the end of the fill (track left + 50% of its
    // width), as a square as tall as the bar.
    await tester.pump(
      AuroraMotionBudgetFly.duration - const Duration(milliseconds: 1),
    );
    final image = find.descendant(
      of: find.byKey(BudgetReceiptFlyHost.flightKey),
      matching: find.byType(Image),
    );
    final rect = tester.getRect(image);
    expect(rect.right, closeTo(50 + 200 * _fraction, 2));
    expect(rect.top, closeTo(100, 2));
    expect(rect.width, closeTo(10, 2));
    await tester.pumpAndSettle();
  });

  testWidgets('no receipt, or a failed save: no flight and the hold ends', (
    tester,
  ) async {
    final log = <bool>[];
    final fly = await _pump(tester, log);
    // A save without a receipt never holds.
    await tester.pump();
    expect(find.byKey(BudgetReceiptFlyHost.flightKey), findsNothing);
    expect(log.last, isFalse);

    // A failed save (or a receipt that failed to upload) only releases.
    expect(fly.hold(_project), isTrue);
    await tester.pump();
    expect(log.last, isTrue);
    fly.release();
    await tester.pump();
    expect(find.byKey(BudgetReceiptFlyHost.flightKey), findsNothing);
    expect(log.last, isFalse);
  });

  testWidgets('Reduce Motion: no flight, the bar is released at once', (
    tester,
  ) async {
    final log = <bool>[];
    final fly = await _pump(tester, log, reduceMotion: true);
    fly.hold(_project);
    fly.launch(_flight());
    await tester.pump();
    await tester.pump();
    expect(find.byKey(BudgetReceiptFlyHost.flightKey), findsNothing);
    expect(log.last, isFalse);
  });

  testWidgets('without a budget overview showing there is nothing to hold', (
    tester,
  ) async {
    final fly = BudgetReceiptFly();
    addTearDown(fly.dispose);
    expect(fly.hold(_project), isFalse);
    fly.launch(_flight());
    expect(fly.takeFlight(), isNull);
  });
}
