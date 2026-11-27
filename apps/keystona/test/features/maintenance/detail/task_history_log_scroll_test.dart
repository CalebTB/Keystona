import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/models/task_history.dart';
import 'package:keystona/features/maintenance/services/task_timing.dart';
import 'package:keystona/features/maintenance/widgets/history/task_history_log_card.dart';

import 'task_detail_test_support.dart';

CompletionLogItem _item(String id, DateTime created) => CompletionLogItem(
  TaskHistoryEntry(
    completion: fixtureCompletion(
      id,
      DateTime(2026, 11, 26),
      createdAt: created,
      notes: 'note $id',
    ),
    timing: TaskTiming.unknown,
  ),
);

void main() {
  testWidgets('a newly logged top entry is scrolled into view', (t) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    List<TaskLogItem> items(bool withNew) => [
      if (withNew) _item('new', DateTime(2026, 11, 26, 12)),
      for (var i = 0; i < 12; i++) _item('c$i', DateTime(2026, 11, 26, 10, i)),
    ];

    Widget host(List<TaskLogItem> list) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          controller: scroll,
          child: TaskHistoryLogCard(items: list),
        ),
      ),
    );

    await t.pumpWidget(host(items(false)));
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await t.pump();

    await t.pumpWidget(host(items(true)));
    await t.pumpAndSettle();

    final top = t.getRect(find.text('note new'));
    final view = t.view.physicalSize / t.view.devicePixelRatio;
    expect(top.top, greaterThanOrEqualTo(0));
    expect(top.bottom, lessThanOrEqualTo(view.height));
  });
}
