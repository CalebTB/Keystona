import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_sizes.dart';

/// The lime dot with an olive ring that marks something new. [size] is
/// already scaled by the caller.
class NewDot extends StatelessWidget {
  const NewDot({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AuroraColors.lime,
        border: Border.all(
          color: AuroraColors.limeDeep,
          width: AuroraBorders.emphasis,
        ),
      ),
    );
  }
}
