import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';

/// Side padding for a block of a contacts screen. Blocks that scroll
/// sideways (the filter chips) skip it and pad themselves.
class ContactGutter extends StatelessWidget {
  const ContactGutter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.aurora.of(AuroraSpacing.screenPadH),
      ),
      child: child,
    );
  }
}
