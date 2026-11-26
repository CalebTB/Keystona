import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/features/report/report_share_copy.dart';
import 'package:keystona/features/report/widgets/preview/report_preview_pages.dart';

void main() {
  testWidgets(
    'the preview pages pull with the arch and onRefresh fires',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReportPreviewPages(
              images: const <Uint8List>[],
              onRefresh: () async => calls++,
            ),
          ),
        ),
      );
      expect(
        find.byType(AuroraArchRefresh, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(RefreshIndicator), findsNothing);
      await tester.fling(
        find.text(ReportShareCopy.previewEnd),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(calls, 1);
      await tester.pumpAndSettle();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
