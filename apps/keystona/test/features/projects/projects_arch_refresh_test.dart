import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/features/projects/screens/project_next_steps_screen.dart';
import 'package:keystona/features/projects/screens/projects_finished_screen.dart';
import 'package:keystona/features/projects/widgets/projdoc_sheet_frame.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/responsive_harness.dart';
import 'projects_shell_harness.dart';

Finder get _arch => find.byType(AuroraArchRefresh, skipOffstage: false);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final entry in <String, Widget Function()>{
    'next steps': () => const ProjectNextStepsScreen(),
    'finished projects': () => const ProjectsFinishedScreen(),
  }.entries) {
    testWidgets('${entry.key} pulls to refresh with the arch', (t) async {
      await pumpScreen(
        t,
        entry.value,
        viewport: kViewports[1],
        wrap: projectsScope(busyRepos()),
      );
      await t.pumpAndSettle();
      expect(_arch, findsOneWidget);
      expect(find.byType(RefreshIndicator), findsNothing);
    });
  }

  group('ProjdocSheetFrame', () {
    Widget frame({Future<void> Function()? onRefresh}) => ProjdocSheetFrame(
      title: 'Link documents',
      cancelLabel: 'Cancel',
      onCancel: () {},
      onRefresh: onRefresh,
      child: const Text('Body'),
    );

    testWidgets('has no arch without onRefresh', (t) async {
      await pumpScreen(t, frame, viewport: kViewports[1]);
      await t.pumpAndSettle();
      expect(_arch, findsNothing);
      expect(find.text('Body'), findsOneWidget);
    });

    testWidgets(
      'pulling the body fires onRefresh',
      (t) async {
        var calls = 0;
        await pumpScreen(
          t,
          () => frame(onRefresh: () async => calls++),
          viewport: kViewports[1],
        );
        await t.pumpAndSettle();
        expect(_arch, findsOneWidget);
        await t.fling(
          find.byType(CustomScrollView),
          const Offset(0, 300),
          1000,
        );
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        await t.pump(const Duration(seconds: 2));
        await t.pump(const Duration(seconds: 2));
        await t.pumpAndSettle();
        expect(calls, 1);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });
}
