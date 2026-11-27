import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/loading_skeleton_card.dart';
import 'package:keystona/features/documents/widgets/docs_tab/docs_tab_skeleton.dart';

void main() {
  testWidgets('C10: the skeleton has no hero block, only the default layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: DocsTabSkeleton())),
      ),
    );
    final heights = [
      for (final e in tester.widgetList<LoadingSkeletonCard>(
        find.byType(LoadingSkeletonCard),
      ))
        e.height,
    ];
    // Nothing near the old 250 pt expiring card.
    expect(heights.every((h) => h < 100), isTrue, reason: '$heights');
    // Header (2 bars + round button), search, link, 2 label bars, 5 rows.
    expect(heights.length, 2 + 1 + 1 + 1 + 2 + 5);
    expect(tester.takeException(), isNull);
  });
}
