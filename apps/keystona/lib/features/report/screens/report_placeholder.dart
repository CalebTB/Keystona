import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_typography.dart';

/// Empty page used by the two report routes until their tracks land.
class ReportPlaceholder extends StatelessWidget {
  const ReportPlaceholder({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AuroraColors.paper,
    body: SafeArea(
      child: Center(child: Text(title, style: AuroraType.h2)),
    ),
  );
}
