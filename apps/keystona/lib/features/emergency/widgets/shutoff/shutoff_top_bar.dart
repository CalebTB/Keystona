import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../home_profile/widgets/home_common/home_back_link.dart';
import '../../shutoff_copy.dart';

/// "‹ Emergency" at the left and "Edit" at the right, both 44 pt targets.
class ShutoffTopBar extends StatelessWidget {
  const ShutoffTopBar({super.key, required this.onBack, this.onEdit});

  final VoidCallback onBack;

  /// Null hides Edit (the shutoff is not set up yet).
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: HomeBackLink(label: ShutoffCopy.backLabel, onTap: onBack),
          ),
        ),
        if (onEdit != null)
          AuroraPressable(
            onTap: onEdit,
            semanticLabel: ShutoffCopy.edit,
            enforceTouchTarget: true,
            child: Text(ShutoffCopy.edit, style: AuroraType.button),
          ),
      ],
    );
  }
}
