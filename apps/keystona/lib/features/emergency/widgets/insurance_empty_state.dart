import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';
import '../insurance_copy.dart';

/// No policies yet (Empty States Catalog, "Insurance quick reference").
class InsuranceEmptyState extends StatelessWidget {
  const InsuranceEmptyState({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.shield_outlined,
      title: InsuranceCopy.emptyTitle,
      subtitle: InsuranceCopy.emptyBody,
      actionLabel: InsuranceCopy.emptyAction,
      onAction: onAdd,
    );
  }
}
