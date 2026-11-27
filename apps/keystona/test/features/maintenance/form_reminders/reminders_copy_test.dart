import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/maintenance/reminders_copy.dart';

void main() {
  test('"Added" uses the local day, not the UTC one', () {
    // created_at comes back from Supabase in UTC. Added at 8:47 pm on Nov 26
    // in Chicago is 02:47 on Nov 27 UTC, and the row must say Nov 26 there.
    // (On a machine whose local zone is UTC both are the same day.)
    final utc = DateTime.utc(2026, 11, 27, 2, 47);
    expect(
      RemindersCopy.yoursMeta('Every year', utc),
      RemindersCopy.yoursMeta('Every year', utc.toLocal()),
    );
  });
}
