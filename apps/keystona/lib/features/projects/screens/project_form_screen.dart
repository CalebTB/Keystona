import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/error_view.dart';
import '../models/project.dart';
import '../projects_copy.dart';
import '../providers/project_detail_provider.dart';
import '../widgets/project_detail_skeleton.dart';
import '../widgets/project_form_body.dart';

/// New project (a sheet-style page) or, with [existingProject] or
/// [projectId], Edit project.
///
/// [initialType] starts a new project from a type tile (`project_type`).
/// When only [projectId] is known (a deep link) the project is loaded first.
class ProjectFormScreen extends ConsumerWidget {
  const ProjectFormScreen({
    super.key,
    this.existingProject,
    this.projectId,
    this.initialType,
  });

  final Project? existingProject;
  final String? projectId;
  final String? initialType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final existing = existingProject;
    if (existing != null || projectId == null) {
      return ProjectFormBody(existing: existing, initialType: initialType);
    }
    final async = ref.watch(projectDetailProvider(projectId!));
    final loaded = async.value;
    if (loaded != null) return ProjectFormBody(existing: loaded);
    final a = context.aurora;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: async.hasError
            ? ErrorView(
                message: ProjectsCopy.detailError,
                onRetry: () => ref.invalidate(projectDetailProvider(projectId!)),
              )
            : Padding(
                padding: a.all(AuroraSpacing.screenPadH),
                child: const ProjectDetailSkeleton(),
              ),
      ),
    );
  }
}
