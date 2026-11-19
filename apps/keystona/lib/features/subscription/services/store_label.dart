import 'package:flutter/foundation.dart';

/// Which store the user's money goes through, as the screens name it.
abstract final class StoreLabel {
  static const String appStore = 'App Store';
  static const String playStore = 'Google Play';

  static String forPlatform(TargetPlatform platform) =>
      platform == TargetPlatform.android ? playStore : appStore;

  /// The store of the device the app runs on.
  static String get current => forPlatform(defaultTargetPlatform);
}
