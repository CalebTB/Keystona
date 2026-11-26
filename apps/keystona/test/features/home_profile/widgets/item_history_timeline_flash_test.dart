import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_row_transition.dart';
import 'package:keystona/features/home_profile/widgets/shared/item_history_timeline.dart';
import 'package:keystona/features/home_profile/widgets/shared/item_timeline_row.dart';

const _bought = ItemTimelineRow(
  dateLabel: 'DEC 2023',
  title: 'Bought',
  hollow: true,
);
const _old = ItemTimelineRow(dateLabel: 'JUN 2025', title: 'Old', entryId: 'a');
const _fresh = ItemTimelineRow(
  dateLabel: 'OCT 2025',
  title: 'Fresh',
  entryId: 'b',
);

Widget _host(List<ItemTimelineRow> rows, {bool loaded = true}) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: ItemHistoryTimeline(rows: rows, loaded: loaded),
    ),
  ),
);

bool _active(WidgetTester t, String title) => t
    .widget<AuroraRowEnterOnce>(
      find.ancestor(
        of: find.text(title),
        matching: find.byType(AuroraRowEnterOnce),
      ),
    )
    .active;

void main() {
  testWidgets('rows present on load do not flash', (t) async {
    await t.pumpWidget(_host(const [_old, _bought]));
    await t.pumpAndSettle();
    expect(_active(t, 'Old'), isFalse);
    expect(_active(t, 'Bought'), isFalse);
  });

  testWidgets('a service logged while open leads and flashes once', (t) async {
    await t.pumpWidget(_host(const [_old, _bought]));
    await t.pumpAndSettle();
    await t.pumpWidget(_host(const [_fresh, _old, _bought]));
    expect(_active(t, 'Fresh'), isTrue);
    expect(_active(t, 'Old'), isFalse);
    await t.pumpAndSettle();
    // A later rebuild keeps the flag on the same row, never on others.
    await t.pumpWidget(_host(const [_fresh, _old, _bought]));
    expect(_active(t, 'Old'), isFalse);
  });

  testWidgets('entries arriving with the log load are the baseline', (t) async {
    await t.pumpWidget(_host(const [_bought], loaded: false));
    await t.pumpAndSettle();
    await t.pumpWidget(_host(const [_old, _bought]));
    await t.pumpAndSettle();
    expect(_active(t, 'Old'), isFalse);
    await t.pumpWidget(_host(const [_fresh, _old, _bought]));
    expect(_active(t, 'Fresh'), isTrue);
  });
}
