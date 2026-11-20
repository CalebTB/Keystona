import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_scope.dart';
import 'package:keystona/core/motion/sheets/sheet_depth.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/widgets/aurora/aurora_sheet.dart';

import '../../../support/motion_harness.dart';

/// Text-free frames of the page sinking while a sheet opens (B3). Regenerate:
///   flutter test test/core/motion/sheets/sheet_goldens_test.dart --update-goldens
const _frame = Key('frame');

void main() {
  setUp(SheetDepth.reset);
  tearDown(SheetDepth.reset);

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        builder: (context, child) => ProviderScope(
          child: MotionScope(
            child: RepaintBoundary(key: _frame, child: child!),
          ),
        ),
        home: ColoredBox(
          color: AuroraColors.ink,
          child: SheetDepthScaler(
            child: Builder(
              builder: (context) => GestureDetector(
                key: const Key('page'),
                onTap: () => unawaited(
                  AuroraSheet.show<void>(
                    context,
                    child: const ColoredBox(
                      color: AuroraColors.cobalt,
                      child: SizedBox(height: 120, width: 300),
                    ),
                  ),
                ),
                child: const ColoredBox(
                  color: AuroraColors.paper,
                  child: Center(
                    child: SizedBox(
                      width: 200,
                      height: 200,
                      child: ColoredBox(color: AuroraColors.coral),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('sink at 100 and 210 ms', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byKey(const Key('page')));
    await tester.pump();
    await pumpAtMs(
      tester,
      [0, 100, 210],
      onFrame: (ms) async {
        if (ms == 0) return;
        await expectLater(
          find.byKey(_frame),
          matchesGoldenFile('../../../goldens/motion/sheet_sink_${ms}ms.png'),
        );
      },
    );
  });
}
