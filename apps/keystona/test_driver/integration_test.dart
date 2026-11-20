import 'package:integration_test/integration_test_driver.dart';

/// Host side of `flutter drive` for the integration tests (`make motion-perf`).
/// It writes the performance summaries to `build/integration_response_data.json`.
Future<void> main() => integrationDriver();
