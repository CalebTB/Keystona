import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_flash.dart';

import '../../../support/motion_harness.dart';

Widget _flash(bool active, {Duration delay = Duration.zero}) => motionApp(
  AuroraFlash(
    active: active,
    delay: delay,
    child: const SizedBox(width: 200, height: 50),
  ),
);

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.descendant(
        of: find.byType(AuroraFlash),
        matching: find.byType(FadeTransition),
      ),
    )
    .opacity
    .value;

Color _lime(WidgetTester tester) =>
    (tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(FadeTransition),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration)
        .color!;

void main() {
  testWidgets('lime at 0 ms, eased out by 550 ms, gone at 1100 ms', (
    tester,
  ) async {
    await tester.pumpWidget(_flash(false));
    expect(_opacity(tester), 0);

    await tester.pumpWidget(_flash(true));
    await tester.pump();
    expect(_opacity(tester), 1);
    expect(_lime(tester), AuroraColors.lime);

    await pumpAtMs(
      tester,
      [550],
      onFrame: (_) async {
        expect(
          _opacity(tester),
          closeTo(1 - AuroraMotion.out.transform(0.5), 0.03),
        );
      },
    );
    await tester.pump(const Duration(milliseconds: 550));
    expect(_opacity(tester), 0);
  });

  testWidgets('plays on mount when active', (tester) async {
    await tester.pumpWidget(_flash(true));
    await tester.pump();
    expect(_opacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 1100));
    expect(_opacity(tester), 0);
  });

  testWidgets('plays again each time active turns true', (tester) async {
    await tester.pumpWidget(_flash(true));
    await tester.pump(const Duration(milliseconds: 1200));
    expect(_opacity(tester), 0);
    await tester.pumpWidget(_flash(false));
    await tester.pumpWidget(_flash(true));
    await tester.pump();
    expect(_opacity(tester), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('delay holds the full lime first', (tester) async {
    const delay = Duration(milliseconds: 330);
    await tester.pumpWidget(_flash(true, delay: delay));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(_opacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 1130));
    expect(_opacity(tester), 0);
  });

  testWidgets('Reduce Motion: lime still shows, as a 150 ms fade', (
    tester,
  ) async {
    await tester.pumpWidget(
      motionApp(
        const AuroraFlash(
          active: true,
          child: SizedBox(width: 200, height: 50),
        ),
        reduceMotion: true,
      ),
    );
    await tester.pump();
    expect(_opacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 75));
    expect(_opacity(tester), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 80));
    expect(_opacity(tester), 0);
  });
}
