import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/subscription/services/upgrade_throttle.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  var now = DateTime(2026, 10, 5);
  late UpgradeThrottle throttle;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    now = DateTime(2026, 10, 5);
    throttle = UpgradeThrottle(prefs, clock: () => now);
  });

  test('the limits are 3 dismissals and 7 days', () {
    expect(UpgradeThrottle.maxDismissals, 3);
    expect(UpgradeThrottle.window, const Duration(days: 7));
  });

  test('two dismissals still allow the sheet', () async {
    await throttle.recordDismissal('doc_limit');
    await throttle.recordDismissal('doc_limit');
    expect(throttle.allows('doc_limit'), isTrue);
  });

  test('three dismissals silence that gate for a week, not others', () async {
    for (var i = 0; i < 3; i++) {
      await throttle.recordDismissal('doc_limit');
    }
    expect(throttle.allows('doc_limit'), isFalse);
    expect(throttle.allows('project_limit'), isTrue);

    now = now.add(const Duration(days: 6));
    expect(throttle.allows('doc_limit'), isFalse);
    now = now.add(const Duration(days: 1));
    expect(throttle.allows('doc_limit'), isTrue);
  });

  test('after the quiet week the count starts over', () async {
    for (var i = 0; i < 3; i++) {
      await throttle.recordDismissal('doc_limit');
    }
    now = now.add(const Duration(days: 8));
    await throttle.recordDismissal('doc_limit');
    expect(throttle.allows('doc_limit'), isTrue);
  });

  test('reset forgets the history', () async {
    for (var i = 0; i < 3; i++) {
      await throttle.recordDismissal('doc_limit');
    }
    await throttle.reset('doc_limit');
    expect(throttle.allows('doc_limit'), isTrue);
  });
}
