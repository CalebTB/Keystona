import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../tasks_copy.dart';

/// The Tasks tab for a property that has never had a task: the shared empty
/// state with the dotted arch (A10), Add task as the primary action and the
/// systems screen as the way to get a plan built from the home's systems.
class TasksEmptySection extends StatelessWidget {
  const TasksEmptySection({
    super.key,
    required this.onAddTask,
    required this.onAddSystem,
  });

  final VoidCallback onAddTask;
  final VoidCallback onAddSystem;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.handyman_outlined,
      title: TasksCopy.emptyTitle,
      subtitle: TasksCopy.emptyBody,
      actionLabel: TasksCopy.emptyAction,
      onAction: onAddTask,
      secondaryLabel: TasksCopy.emptySecondary,
      onSecondary: onAddSystem,
    );
  }
}
