import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/emergency_motion_scope.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/button_arch.dart';

import '../../../support/motion_harness.dart';

void main() {
  testWidgets('a failed save hands the button back so the user can retry',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      motionApp(
        SaveButton(
          label: 'Save',
          onPressed: () => taps++,
          status: SaveStatus.failed,
        ),
      ),
    );
    await tester.tap(find.byType(SaveButton));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('saving and saved block a second tap', (tester) async {
    for (final s in [
      SaveStatus.saving,
      SaveStatus.saved,
      SaveStatus.savedQueued,
    ]) {
      var taps = 0;
      await tester.pumpWidget(
        motionApp(
          SaveButton(label: 'Save', onPressed: () => taps++, status: s),
        ),
      );
      await tester.tap(find.byType(SaveButton), warnIfMissed: false);
      await tester.pump(const Duration(seconds: 2));
      expect(taps, 0, reason: '$s');
    }
  });

  testWidgets('R6: inside Emergency the button never animates or shows the '
      'arch, and hard-cuts to "Saved"', (tester) async {
    final status = ValueNotifier(SaveStatus.saving);
    await tester.pumpWidget(
      motionApp(
        EmergencyMotionScope(
          child: ValueListenableBuilder<SaveStatus>(
            valueListenable: status,
            builder: (_, s, _) =>
                SaveButton(label: 'Save', onPressed: () {}, status: s),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PillContent), findsNothing);
    expect(find.text('Save'), findsOneWidget);

    status.value = SaveStatus.saved;
    await tester.pump();
    expect(find.byType(PillContent), findsNothing);
    expect(find.text('Saved'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
  testWidgets('large is as tall as a large PrimaryButton, also while saving',
      (tester) async {
    Future<double> heightOf(Widget w) async {
      await tester.pumpWidget(motionApp(SizedBox(width: 300, child: w)));
      await tester.pump(const Duration(milliseconds: 100));
      return tester.getSize(find.byWidget(w)).height;
    }

    final primary = await heightOf(
      PrimaryButton(label: 'Link', onPressed: () {}, expand: true, large: true),
    );
    final normal = await heightOf(
      SaveButton(label: 'Link', onPressed: () {}, expand: true),
    );
    final idle = await heightOf(
      SaveButton(label: 'Link', onPressed: () {}, expand: true, large: true),
    );
    final saving = await heightOf(
      SaveButton(
        label: 'Link',
        onPressed: () {},
        expand: true,
        large: true,
        status: SaveStatus.saving,
      ),
    );
    expect(idle, primary);
    expect(saving, primary);
    expect(idle, greaterThan(normal));
  });
}
