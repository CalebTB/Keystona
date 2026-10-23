import 'package:flutter/material.dart';

/// Glyphs for the Emergency screens.
abstract final class EmergencyIcons {
  static IconData forType(String utilityType) => switch (utilityType) {
        'water' => Icons.water_drop_outlined,
        'gas' => Icons.local_fire_department_outlined,
        _ => Icons.bolt_outlined,
      };

  static const phone = Icons.phone_outlined;
  static const contacts = Icons.people_outline;
  static const insurance = Icons.shield_outlined;
  static const camera = Icons.photo_camera_outlined;
  static const warning = Icons.warning_amber_outlined;
  static const offline = Icons.wifi_off_rounded;
  static const check = Icons.check;
  static const chevron = Icons.chevron_right;
  static const add = Icons.add;
}
