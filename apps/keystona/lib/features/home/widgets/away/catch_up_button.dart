import 'package:flutter/material.dart';

import '../overdue/chevron_pill.dart';

/// The cobalt full-width "Catch up on 3 tasks >" button.
class CatchUpButton extends StatelessWidget {
  const CatchUpButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChevronPill(
    label: label,
    tone: ChevronPillTone.cobalt,
    large: true,
    onTap: onTap,
  );
}
