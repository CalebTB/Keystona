import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:keystona/core/motion/motion_scope.dart';
import 'package:keystona/core/motion/sheets/sheet_depth.dart';
import 'package:keystona/core/widgets/aurora/aurora_sheet.dart';
import 'package:keystona/core/widgets/confirm_dialog.dart';

import 'motion_scenario.dart';

/// P1 Track B: sheet open, drag-close, stacked sheets and the confirm dialog,
/// with the page sinking behind them (profile mode, a real device).
///
///   make motion-perf DEVICE=ID                  (profile mode)
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sheets: open, stack, drag closed, dialog', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => MotionScope(child: child!),
          home: SheetDepthScaler(
            child: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    // Fills what's left so the buttons stay on screen.
                    Expanded(
                      child: ListView.builder(
                        itemCount: 30,
                        itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
                      ),
                    ),
                    TextButton(
                      key: const Key('open-sheet'),
                      onPressed: () => unawaited(
                        AuroraSheet.show<void>(
                          context,
                          title: 'Sheet',
                          child: Builder(
                            builder: (sheetContext) => TextButton(
                              key: const Key('open-second'),
                              onPressed: () => unawaited(
                                AuroraSheet.showAuto<void>(
                                  sheetContext,
                                  title: 'Second',
                                  child: const SizedBox(height: 120),
                                ),
                              ),
                              child: const Text('Another'),
                            ),
                          ),
                        ),
                      ),
                      child: const Text('Open sheet'),
                    ),
                    TextButton(
                      key: const Key('open-dialog'),
                      onPressed: () => unawaited(
                        ConfirmDialog.show(
                          context,
                          title: 'Delete',
                          message: 'Sure?',
                          confirmLabel: 'Delete',
                          onConfirm: () {},
                        ),
                      ),
                      child: const Text('Dialog'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await runMotionScenario(binding, 'sheets_open_stack_drag_dialog', () async {
      await tester.tap(find.byKey(const Key('open-sheet')));
      await tester.pumpAndSettle();
      expect(SheetDepth.progress.value, closeTo(1, 0.001));

      await tester.tap(find.byKey(const Key('open-second')));
      await tester.pumpAndSettle();
      await tester.fling(find.text('Second'), const Offset(0, 500), 2500);
      await tester.pumpAndSettle();
      expect(SheetDepth.progress.value, closeTo(1, 0.001)); // first still open

      await tester.fling(find.text('Sheet'), const Offset(0, 500), 2500);
      await tester.pumpAndSettle();
      expect(SheetDepth.progress.value, 0);

      await tester.tap(find.byKey(const Key('open-dialog')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
    });
  });
}
