import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/widgets/year/year_month_pager.dart';

/// The pager on its own with plain pages, so it is checked apart from the
/// task rows inside it.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  int selected = 0;
  final picks = <int>[];

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            onPressed: () => setState(() => selected = 5),
            child: const Text('jump 5'),
          ),
          TextButton(
            onPressed: () => setState(() => selected = 1),
            child: const Text('jump 1'),
          ),
          YearMonthPager(
            count: 12,
            selected: selected,
            onSelect: (i) => setState(() {
              picks.add(i);
              selected = i;
            }),
            pageBuilder: (_, i) =>
                SizedBox(height: 100, child: Text('page $i')),
          ),
        ],
      ),
    ),
  );
}

void main() {
  Future<void> pumpHost(WidgetTester t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const _Host());
  }

  testWidgets('a long jump slides from the right in 360 ms, one page at rest', (
    t,
  ) async {
    await pumpHost(t);
    await t.tap(find.text('jump 5'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('page 0'), findsOneWidget);
    expect(find.text('page 5'), findsOneWidget);
    expect(find.text('page 3'), findsNothing); // no pages in between
    expect(
      t.getTopLeft(find.text('page 5')).dx,
      greaterThan(t.getTopLeft(find.text('page 0')).dx),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('page 0'), findsNothing);
    expect(t.getTopLeft(find.text('page 5')).dx, 0);
  });

  testWidgets('an earlier month comes from the left', (t) async {
    await pumpHost(t);
    await t.tap(find.text('jump 5'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('jump 1'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(t.getTopLeft(find.text('page 1')).dx, lessThan(0));
    expect(t.getTopLeft(find.text('page 5')).dx, greaterThan(0));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('page 1'), findsOneWidget);
    expect(find.text('page 5'), findsNothing);
  });

  testWidgets('dragging follows the finger 1:1 and snaps back when short', (
    t,
  ) async {
    await pumpHost(t);
    final g = await t.startGesture(t.getCenter(find.text('page 0')));
    await g.moveBy(const Offset(-20, 0)); // past the touch slop
    await g.moveBy(const Offset(-100, 0));
    await t.pump();
    final moved = t.getTopLeft(find.text('page 0')).dx;
    expect(moved, lessThan(-90)); // follows the finger
    // The next page is exactly one width to the right of the current one.
    expect(t.getTopLeft(find.text('page 1')).dx - moved, closeTo(400, 0.5));
    await t.pump(const Duration(milliseconds: 300));
    await g.up();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('page 1'), findsNothing);
    expect(t.getTopLeft(find.text('page 0')).dx, closeTo(0, 0.5));
  });

  testWidgets('a long drag commits, tells the chart, and lands on the page', (
    t,
  ) async {
    await pumpHost(t);
    final g = await t.startGesture(t.getCenter(find.text('page 0')));
    await g.moveBy(const Offset(-20, 0));
    await g.moveBy(const Offset(-250, 0));
    await t.pump(const Duration(milliseconds: 300));
    await g.up();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(t.state<_HostState>(find.byType(_Host)).picks, [1]);
    expect(find.text('page 1'), findsOneWidget);
    expect(find.text('page 0'), findsNothing);
  });

  testWidgets('the first month resists a drag to the right', (t) async {
    await pumpHost(t);
    final g = await t.startGesture(t.getCenter(find.text('page 0')));
    await g.moveBy(const Offset(20, 0));
    await g.moveBy(const Offset(200, 0));
    await t.pump();
    final dx = t.getTopLeft(find.text('page 0')).dx;
    expect(dx, greaterThan(0));
    expect(dx, lessThan(100)); // rubber-banded, not 1:1
    expect(find.textContaining('page -'), findsNothing);
    await g.up();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(t.getTopLeft(find.text('page 0')).dx, closeTo(0, 0.5));
  });
}
