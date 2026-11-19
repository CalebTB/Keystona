import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_sizes.dart';
import 'package:keystona/features/settings/help_content.dart';
import 'package:keystona/features/settings/screens/settings_help_screen.dart';
import 'package:keystona/features/settings/widgets/help/help_topic_tile.dart';
import 'package:keystona/features/subscription/models/free_limits.dart';

import '../../support/responsive_harness.dart';
import '../../support/settings_screen_harness.dart';

Future<SettingsHarness> pumpHelp(WidgetTester tester) async {
  final h = SettingsHarness();
  await pumpScreen(
    tester,
    () => const SettingsHelpScreen(),
    viewport: kViewports[1],
    wrap: h.wrap,
  );
  return h;
}

void main() {
  testResponsive(
    'help lays out',
    () => const SettingsHelpScreen(),
    wrap: SettingsHarness().wrap,
  );

  test('six FAQs, document limit read from FreeLimits', () {
    expect(HelpContent.faqs, hasLength(6));
    expect(
      HelpContent.faqs[2].answer,
      startsWith('${FreeLimits.documents} on the Free plan.'),
    );
  });

  testWidgets('first answer is open, the others are closed', (tester) async {
    await pumpHelp(tester);
    expect(find.textContaining('Add your systems first'), findsOneWidget);
    expect(find.textContaining('Most appliance and furnace'), findsNothing);
    await tester.tap(find.text('Does Scan work on any label?'));
    await tester.pump();
    expect(find.textContaining('Most appliance and furnace'), findsOneWidget);
    await tester.tap(find.text('Where do I start with a house I just bought?'));
    await tester.pump();
    expect(find.textContaining('Add your systems first'), findsNothing);
  });

  testWidgets('topic tiles sit 2 x 2 and filter on tap', (tester) async {
    await pumpHelp(tester);
    expect(find.text('2 ARTICLES'), findsNWidgets(2));
    expect(find.text('1 ARTICLE'), findsNWidgets(2));
    final tiles = find.byType(HelpTopicTile);
    final first = tester.getRect(tiles.at(0));
    final second = tester.getRect(tiles.at(1));
    final third = tester.getRect(tiles.at(2));
    expect(second.left, greaterThan(first.right - 1));
    expect(second.top, first.top);
    expect(third.top, greaterThan(first.bottom - 1));
    expect(third.left, first.left);
    expect(first.height, greaterThanOrEqualTo(AuroraSizes.minTouch));

    await tester.tap(find.text('Emergency'));
    await tester.pump();
    expect(find.text('EMERGENCY'), findsOneWidget);
    expect(find.text('Does Emergency work without internet?'), findsOneWidget);
    expect(find.text('Is my stuff private?'), findsNothing);
    await tester.tap(find.text('Emergency'));
    await tester.pump();
    expect(find.text('COMMON QUESTIONS'), findsOneWidget);
  });

  testWidgets('search filters question and answer; no match line', (
    tester,
  ) async {
    await pumpHelp(tester);
    await tester.enterText(find.byType(TextField), 'encrypted');
    await tester.pump();
    expect(find.text('RESULTS'), findsOneWidget);
    expect(find.text('Is my stuff private?'), findsOneWidget);
    expect(find.text('Does Scan work on any label?'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('Nothing matches — ask us below.'), findsOneWidget);
  });

  testWidgets('email card opens the mail app; links are present', (
    tester,
  ) async {
    final h = await pumpHelp(tester);
    await tester.ensureVisible(find.text('Still stuck? Email us'));
    await tester.pump();
    await tester.tap(find.text('Still stuck? Email us'));
    await tester.pump();
    expect(h.mailOpened, 1);
    for (final label in ['Terms', 'Privacy', "What's new"]) {
      await tester.ensureVisible(find.text(label));
      await tester.pump();
      expect(find.text(label), findsOneWidget);
      expect(
        tester.getSize(find.text(label)).height,
        greaterThan(0),
      );
    }
  });
}
