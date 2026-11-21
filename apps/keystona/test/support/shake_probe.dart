import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_shake.dart';

/// The sideways offset of the [index]th [AuroraShake] on screen right now, in
/// logical pixels (0 when it is not moving).
double shakeOffset(WidgetTester tester, {int index = 0}) {
  final shake = find.byType(AuroraShake).at(index);
  final transform = tester.widget<Transform>(
    find.descendant(of: shake, matching: find.byType(Transform)).first,
  );
  return transform.transform.getTranslation().x;
}

/// True when any [AuroraShake] on screen is mid-shake.
bool anyShaking(WidgetTester tester) {
  final count = find.byType(AuroraShake).evaluate().length;
  for (var i = 0; i < count; i++) {
    if (shakeOffset(tester, index: i) != 0) return true;
  }
  return false;
}
