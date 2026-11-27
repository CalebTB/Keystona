import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/widgets/confirm_dialog.dart';

Widget _app({required bool destructive}) => MaterialApp(
  home: Scaffold(
    body: ConfirmDialog(
      title: 'Delete washer?',
      message: 'It leaves your home.',
      confirmLabel: 'Delete washer',
      isDestructive: destructive,
      onConfirm: () {},
    ),
  ),
);

/// The fill behind the confirm label.
Color? _fill(WidgetTester tester) {
  final box = find.ancestor(
    of: find.text('Delete washer'),
    matching: find.byWidgetPredicate(
      (w) =>
          (w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color != null) ||
          (w is Ink) ||
          (w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color != null),
    ),
  );
  final w = tester.widget(box.first);
  final d = w is DecoratedBox ? w.decoration : (w as Container).decoration;
  return (d! as BoxDecoration).color;
}

void main() {
  testWidgets('destructive confirm is coral', (tester) async {
    await tester.pumpWidget(_app(destructive: true));
    expect(_fill(tester), AuroraColors.coral);
  });

  testWidgets('non-destructive confirm is cobalt', (tester) async {
    await tester.pumpWidget(_app(destructive: false));
    expect(_fill(tester), AuroraColors.cobalt);
  });
}
