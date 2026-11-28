import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/subscription/widgets/premium/premium_unlocked_view.dart';

import 'package:keystona/core/theme/aurora_colors.dart';
import '../../support/motion_harness.dart';
import '../../support/responsive_harness.dart';

Widget _view({VoidCallback? onManage}) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: PremiumUnlockedView(
        expiresAt: DateTime(2027, 10, 23),
        willRenew: true,
        onManage: onManage ?? () {},
        onClose: () {},
      ),
    ),
  ),
);

/// Locks that are still fully visible, and checks that have fully popped.
int _full(WidgetTester t, IconData icon) {
  var n = 0;
  for (final e in t.widgetList<Icon>(find.byIcon(icon)).indexed) {
    final opacity = t
        .widget<Opacity>(
          find
              .ancestor(
                of: find.byIcon(icon).at(e.$1),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    if (opacity > 0.99) n++;
  }
  return n;
}

/// The view in the Motion gallery's host: Cupertino, no Material ancestor.
Widget _cupertinoHost() => MaterialApp(
  home: CupertinoPageScaffold(
    child: SafeArea(
      child: SingleChildScrollView(
        child: PremiumUnlockedView(
          expiresAt: DateTime(2027, 10, 23),
          willRenew: true,
          onManage: () {},
          onClose: () {},
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('no Text falls back to the yellow-underline debug style', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(_cupertinoHost());
    await t.pump(const Duration(seconds: 3));
    for (final text in t.widgetList<Text>(find.byType(Text))) {
      final context = t.element(find.byWidget(text));
      final style = DefaultTextStyle.of(context).style.merge(text.style);
      expect(
        style.decoration,
        isNot(TextDecoration.underline),
        reason: '${text.data}',
      );
    }
  });

  testResponsive(
    'D12 layout matches the board',
    () => PremiumUnlockedView(
      expiresAt: DateTime(2027, 10, 23),
      willRenew: true,
      onManage: () {},
      onClose: () {},
    ),
    wrap: (child) => SingleChildScrollView(child: child),
  );

  testWidgets(
    'D12 board layout: chip right, rows in a card, centered renewal',
    (t) async {
      await t.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(_view());
      await t.pump(const Duration(seconds: 3));
      final title = t.getRect(find.text('Premium'));
      final chip = t.getRect(find.text('PREMIUM IS ON'));
      final view = t.getRect(find.byType(PremiumUnlockedView));
      // Chip sits at the title row's right edge, on the title's line.
      expect(chip.right, greaterThan(view.right - 24));
      expect(chip.left, greaterThan(title.right));
      expect((chip.center.dy - title.center.dy).abs(), lessThan(title.height));
      // Subtitle sits left under the title.
      expect(t.getRect(find.text('Thanks — you’re all set.')).left, title.left);
      // Every row's text is inside one bordered card.
      final card = t.getRect(
        find
            .ancestor(
              of: find.text('Household sharing'),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      for (final n in ['Home History Report', 'Household sharing']) {
        expect(card.contains(t.getRect(find.text(n)).center), isTrue);
      }
      // Renewal line is centered, Manage is cobalt.
      final renew = t.getRect(find.text('Renews Oct 23, 2027 ·'));
      final manage = t.getRect(find.text('Manage'));
      final line = Rect.fromLTRB(
        renew.left,
        renew.top,
        manage.right,
        manage.bottom,
      );
      expect((line.center.dx - view.center.dx).abs(), lessThan(4));
      expect(renew.top, greaterThan(card.bottom));
      expect(
        t.widget<Text>(find.text('Manage')).style?.color,
        AuroraColors.cobalt,
      );
    },
  );

  testWidgets('D12: each lock becomes a lime check, 280 ms apart', (t) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(_view());
    await t.pump();
    expect(_full(t, Icons.lock_outline_rounded), 5);
    expect(_full(t, Icons.check_rounded), 0);

    // Row 0's check is done at 420 ms; row 1's has only just started.
    await pumpAtMs(
      t,
      [500, 780],
      onFrame: (ms) async =>
          expect(_full(t, Icons.check_rounded), ms == 500 ? 1 : 2),
    );

    // Top to bottom: the first row's check is further along than the last.
    final first = t.getTopLeft(find.byIcon(Icons.check_rounded).first).dy;
    final last = t.getTopLeft(find.byIcon(Icons.check_rounded).last).dy;
    expect(first, lessThan(last));

    await t.pump(const Duration(seconds: 3));
    expect(_full(t, Icons.check_rounded), 5);
    expect(_full(t, Icons.lock_outline_rounded), 0);
  });

  testWidgets('D12: the chip and renewal date arrive after the last check', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    var manage = 0;
    await t.pumpWidget(_view(onManage: () => manage++));
    await t.pump();
    expect(find.text('Renews Oct 23, 2027 ·'), findsOneWidget);
    final renewOpacity = find.ancestor(
      of: find.text('Renews Oct 23, 2027 ·'),
      matching: find.byType(FadeTransition),
    );
    double renew() =>
        t.widget<FadeTransition>(renewOpacity.first).opacity.value;
    await pumpAtMs(t, [
      1500,
      2300,
    ], onFrame: (ms) async => expect(renew(), ms == 1500 ? 0 : 1));
    expect(find.text('PREMIUM IS ON'), findsOneWidget);
    expect(find.text('Thanks — you’re all set.'), findsOneWidget);
    await t.tap(find.text('Manage'));
    expect(manage, 1);
  });

  testWidgets('D12: Reduce Motion crossfades at once, no pop or tilt', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(motionApp(_view(), reduceMotion: true));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(_full(t, Icons.check_rounded), 5);
  });
}
