import 'package:flutter/material.dart';

import '../../../../core/widgets/error_view.dart';
import '../../home_copy.dart';

/// Home's error state: retry, plus a link to Emergency (it works offline).
class HomeErrorView extends StatelessWidget {
  const HomeErrorView({
    super.key,
    required this.onRetry,
    required this.onEmergency,
  });

  final VoidCallback onRetry;
  final VoidCallback onEmergency;

  @override
  Widget build(BuildContext context) {
    return ErrorView(
      title: HomeCopy.errorTitle,
      message: HomeCopy.errorBody,
      onRetry: onRetry,
      emergencyLinkLabel: HomeCopy.errorEmergency,
      onEmergency: onEmergency,
    );
  }
}
