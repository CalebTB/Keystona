import 'package:flutter/services.dart';

/// The `keystona/motion` platform channel (iOS: AppDelegate.swift).
///
/// Methods: `notificationSuccess` and `notificationWarning` (haptic
/// notification generators) and `isLowPowerMode`. Nothing here is sensitive.
abstract final class MotionChannel {
  static const String name = 'keystona/motion';
  static const MethodChannel channel = MethodChannel(name);

  static Future<bool> isLowPowerMode() async =>
      await channel.invokeMethod<bool>('isLowPowerMode') ?? false;

  static Future<void> notification({required bool success}) =>
      channel.invokeMethod<void>(
        success ? 'notificationSuccess' : 'notificationWarning',
      );
}
