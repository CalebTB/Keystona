import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';
import '../contacts_copy.dart';

/// No contacts yet. Copy is invented (the kit draws no empty list).
class ContactsEmptyState extends StatelessWidget {
  const ContactsEmptyState({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.phone_outlined,
      title: ContactsCopy.emptyTitle,
      subtitle: ContactsCopy.emptyBody,
      actionLabel: ContactsCopy.emptyAction,
      onAction: onAdd,
    );
  }
}
