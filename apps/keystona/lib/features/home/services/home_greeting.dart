import 'home_state_service.dart';

/// Greeting line of the Home header.
abstract final class HomeGreeting {
  static const int morningFrom = 5;
  static const int afternoonFrom = 12;
  static const int eveningFrom = 17;

  /// "Good morning, Caleb." Day one says "Welcome, Caleb." and a returning
  /// user "Welcome back, Caleb." (kit: HomeEmptyPlain, HomeReturning).
  static String line({
    required HomeState state,
    required DateTime now,
    required String name,
  }) {
    return switch (state) {
      HomeState.emptyPlain => 'Welcome, $name.',
      HomeState.returning => 'Welcome back, $name.',
      _ => '${timeOfDay(now)}, $name.',
    };
  }

  /// "Good morning" 5:00-11:59, "Good afternoon" 12:00-16:59, otherwise
  /// "Good evening" (the spec table lists 10 PM-4:59 AM as evening too).
  static String timeOfDay(DateTime now) {
    if (now.hour >= morningFrom && now.hour < afternoonFrom) {
      return 'Good morning';
    }
    if (now.hour >= afternoonFrom && now.hour < eveningFrom) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }
}
