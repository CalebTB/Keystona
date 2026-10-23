import 'package:flutter/material.dart';

import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';

/// A plain text action: "Edit" in the top bar, or the red "Remove contact".
class ContactTextAction extends StatelessWidget {
  const ContactTextAction({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
  });

  final String label;
  final VoidCallback onTap;

  /// Defaults to cobalt.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AuroraContactType.barAction.copyWith(color: color),
      ),
    );
  }
}
