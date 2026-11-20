import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'motion_channel.dart';

part 'low_power.g.dart';

/// Whether iOS Low Power Mode is on. Looping animations pause while it is;
/// one-shots still play (spec §3 item 12).
///
/// Read once at start and again each time the app resumes (the scope calls
/// [refresh]). Low Power Mode is switched from Control Center or Settings,
/// both of which send the app through inactive and back to resumed, so the
/// re-query catches every change without a native push.
@riverpod
class LowPower extends _$LowPower {
  @override
  bool build() {
    refresh();
    return false;
  }

  Future<void> refresh() async {
    try {
      final on = await MotionChannel.isLowPowerMode();
      if (ref.mounted && state != on) state = on;
    } on PlatformException {
      // No native side (Android, tests): stay as is.
    } on MissingPluginException {
      // Same.
    }
  }
}
