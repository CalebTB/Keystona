import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../documents/widgets/upload_source_sheet.dart';
import '../models/project_document_link.dart';
import '../providers/project_documents_provider.dart';

/// "Scan or upload something new": runs the Docs add-document flow (the same
/// sheet and form as the Docs tab) and reports which documents it created, so
/// the caller can link them to the project.
abstract final class ProjdocAddFlow {
  /// Opens the add-from sheet, then the new-document form. Returns the
  /// documents that appeared in the property meanwhile (empty when the user
  /// backed out).
  static Future<List<ProjectDocumentCandidate>> run(
    BuildContext context,
    WidgetRef ref,
    String projectId,
  ) async {
    ref.invalidate(projdocCandidatesProvider(projectId));
    final before = {
      for (final c in await ref.read(projdocCandidatesProvider(projectId).future))
        c.id,
    };
    if (!context.mounted) return const [];
    var picked = false;
    await UploadSourceSheet.show(
      context,
      ref,
      onFilePicked: () => picked = true,
    );
    if (!picked || !context.mounted) return const [];
    await context.push<void>(AppRoutes.documentsUpload);
    ref.invalidate(projdocCandidatesProvider(projectId));
    final after = await ref.read(projdocCandidatesProvider(projectId).future);
    return [
      for (final c in after)
        if (!before.contains(c.id)) c,
    ];
  }
}
