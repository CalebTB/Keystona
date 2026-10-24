import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../contractors_copy.dart';
import '../../models/project.dart';
import '../../presenters/contractor_presenter.dart';
import '../../project_people_routes.dart';
import '../../providers/project_contractors_provider.dart';
import '../projdoc_more_row.dart';
import '../projdoc_more_skeleton.dart';

/// Contractors row of ProjectDetail's More list: the count and who is on the
/// job. Opens the contractors screen. Drawn without a border: Project detail
/// puts the three More rows in one card.
class ContractorsPanel extends ConsumerWidget {
  const ContractorsPanel({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectContractorsProvider(project.id));
    final data = async.value;
    if (data == null && !async.hasError) return const ProjdocMoreSkeleton();
    final summary = data == null
        ? ContractorsCopy.panelError
        : (ContractorPresenter.panelSummary(data.contractors) ??
            ContractorsCopy.panelEmpty);
    return ProjdocMoreRow(
      icon: Icons.groups_outlined,
      title: ContractorsCopy.title,
      summary: summary,
      onTap: () => context.push(ProjectPeopleRoutes.contractors(project.id)),
    );
  }
}
