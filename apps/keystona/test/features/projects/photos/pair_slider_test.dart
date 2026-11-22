import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/haptics.dart';
import 'package:keystona/features/projects/widgets/photos/pair_slider.dart';

import 'photos_test_support.dart';

class _Haptics implements HapticDriver {
  final moments = <HapticMoment>[];
  @override
  void play(HapticMoment moment) => moments.add(moment);
}

void main() {
  late _Haptics haptics;
  setUp(() {
    haptics = _Haptics();
    AuroraHaptics.debugDriver = haptics;
    AuroraHaptics.debugReset();
  });
  tearDown(() => AuroraHaptics.debugDriver = null);

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 300, height: 200, child: _Host())),
      ),
    ),
  );

  testWidgets('light tick once on reaching an end, then stays where released', (
    tester,
  ) async {
    await pump(tester);
    final box = tester.getRect(find.byType(PairSlider));
    await tester.dragFrom(box.center, Offset(box.width, 0));
    await tester.pump();
    expect(haptics.moments.where((m) => m == HapticMoment.light), hasLength(1));
    expect(find.text('p=1.00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('p=1.00'), findsOneWidget);
  });

  testWidgets('double-tap glides the divider back to the middle', (
    tester,
  ) async {
    await pump(tester);
    final box = tester.getRect(find.byType(PairSlider));
    await tester.dragFrom(box.center, Offset(box.width, 0));
    await tester.pump();
    final at = Offset(box.left + 20, box.center.dy);
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(find.text('p=0.50'), findsOneWidget);
  });
}

class _Host extends StatefulWidget {
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  double p = 0.5;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('p=${p.toStringAsFixed(2)}'),
      Expanded(
        child: PairSlider(
          before: kPhoto('b', DateTime(2026, 1, 1)),
          after: kPhoto('a', DateTime(2026, 2, 1)),
          position: p,
          onPosition: (v) => setState(() => p = v),
          beforeLabel: 'Before',
          afterLabel: 'After',
        ),
      ),
    ],
  );
}
