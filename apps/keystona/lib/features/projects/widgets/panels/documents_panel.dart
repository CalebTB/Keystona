import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/aurora/aurora_reveal.dart';
import '../../models/project.dart';
import '../../presenters/projdoc_presenter.dart';
import '../../project_documents_copy.dart';
import '../../project_people_routes.dart';
import '../../providers/project_documents_provider.dart';
import '../projdoc_more_row.dart';
import '../projdoc_more_skeleton.dart';

/// Documents row of ProjectDetail's More list: the count and how many are
/// receipts and permits. Opens the project's documents.
class DocumentsPanel extends ConsumerWidget {
  const DocumentsPanel({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectDocumentsProvider(project.id));
    final links = async.value;
    final loading = links == null && !async.hasError;
    final summary = links == null
        ? ProjectDocumentsCopy.panelError
        : (ProjdocPresenter.panelSummary(links) ??
            ProjectDocumentsCopy.panelEmpty);
    final row = ProjdocMoreRow(
      icon: Icons.description_outlined,
      title: ProjectDocumentsCopy.title,
      summary: summary,
      onTap: () => context.push(ProjectPeopleRoutes.documents(project.id)),
    );
    return AuroraSkeletonSwitcher(
      loading: loading,
      skeleton: const ProjdocMoreSkeleton(),
      child: row,
    );
  }
}
