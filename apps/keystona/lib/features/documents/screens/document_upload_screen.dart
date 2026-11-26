import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dev/dev_switches.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/shell/docs_fly_controller.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_shake.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../core/widgets/upgrade_sheet.dart';
import '../docs_copy.dart';
import '../models/document_category.dart';
import '../models/document_upload_state.dart';
import '../models/renewal_source.dart';
import '../providers/document_categories_provider.dart';
import '../providers/document_flow.dart';
import '../providers/document_renewal_provider.dart';
import '../providers/document_upload_provider.dart';
import '../widgets/upload/upload_failed_row.dart';
import '../widgets/upload/upload_form_body.dart';
import '../widgets/upload/upload_form_skeleton.dart';
import '../widgets/upload/upload_header.dart';
import '../widgets/upload/upload_invalid_fields.dart';
import '../widgets/upload/upload_progress_bar.dart';
import '../../../core/widgets/aurora/save_flow.dart';

/// New document (kit: AddDocument): the file, its details, and Save with
/// upload progress.
///
/// Opened once a file has been picked from the add-from sheet; opened with no
/// file (e.g. from the onboarding checklist) it shows Scan, Photos and Files.
///
/// With [renewDocumentId] it renews that document in place: the form starts
/// from it, and saving puts the new file and end date on the same document.
class DocumentUploadScreen extends ConsumerStatefulWidget {
  const DocumentUploadScreen({super.key, this.renewDocumentId});

  /// The document being renewed; null for an ordinary new document.
  final String? renewDocumentId;

  @override
  ConsumerState<DocumentUploadScreen> createState() =>
      _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends ConsumerState<DocumentUploadScreen> {
  final _invalid = UploadInvalidFields();
  final _failShake = AuroraShakeController();
  SaveStatus _status = SaveStatus.idle;

  /// D10: the save being run is a retry after a failure, so when it lands the
  /// file card flashes lime.
  bool _landed = false;

  @override
  void dispose() {
    _failShake.dispose();
    _invalid.dispose();
    super.dispose();
  }

  /// Save: a form with something missing shakes the first such field and
  /// saves nothing (A6); a ready one uploads. "Saved" holds before the pop
  /// (B8), and a failed upload shows the amber bar with Try again (D10).
  Future<void> _save(DocumentUploadState state) async {
    final first = UploadInvalidFields.firstInvalid(state);
    if (first != null) {
      _invalid.show(context, first);
      return;
    }
    final notifier = ref.read(documentUploadProvider.notifier);
    final retry = state.failure == UploadFailure.generic;
    var savedId = '';
    var wasRenewal = false;
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (!mounted) return;
          setState(() {
            _status = s;
            if (s == SaveStatus.saved && retry) _landed = true;
          });
        },
        save: () async {
          final ok = await notifier.submit();
          if (!ok) throw const _UploadNotSaved();
          final done = ref.read(documentUploadProvider);
          savedId = done.savedDocumentId ?? '';
          wasRenewal = done.isRenewal;
          return SaveOutcome.saved;
        },
        onDone: () => _finish(savedId, wasRenewal),
      );
    } on DevInducedFailure {
      // The debug "fail next save" switch fired before any upload.
      notifier.markFailed();
    } on _UploadNotSaved {
      // The state carries why: the amber bar, or the upgrade sheet.
    } catch (_) {
      notifier.markFailed();
    }
  }

  void _finish(String id, bool renewal) {
    if (!mounted) return;
    SnackbarService.showSuccess(
      context,
      renewal ? DocsCopy.renewalSaved : 'Document saved',
    );
    // C4, only now that the save succeeded: a scanned document flies into the
    // Docs tab (the shell plays it). Read before the flow resets.
    final saved = ref.read(documentUploadProvider);
    final file = saved.file;
    if (!renewal && file != null && ScannedFile.consume(file)) {
      ref.read(shellDocsFlyProvider).scanSaved(saved.previewFile);
    }
    DocumentFlow.reset(ref);
    if (id.isEmpty) {
      context.pop();
      return;
    }
    context.pushReplacement(
      AppRoutes.documentDetail.replaceFirst(':documentId', id),
    );
  }

  @override
  void initState() {
    super.initState();
    // Like the renewal below: apply the default category when the screen
    // starts and when the categories (re)load, never from build().
    ref.listenManual(
      documentCategoriesProvider,
      (_, next) => _useDefaultCategory(next.value),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _useDefaultCategory(ref.read(documentCategoriesProvider).value),
    );
    final renewId = widget.renewDocumentId;
    if (renewId == null) return;
    // Apply the renewal ONCE, when the screen starts (and if the old
    // document's details arrive or reload later). Re-applying on every
    // rebuild wrote the renewal back into the form after it was closed and
    // reset, so the next ordinary "new document" opened as that renewal.
    ref.listenManual(
      renewalSourceProvider(renewId),
      (_, next) => _applyRenewal(next.value),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _applyRenewal(ref.read(renewalSourceProvider(renewId)).value),
    );
  }

  void _useDefaultCategory(List<DocumentCategory>? categories) {
    if (categories == null || !mounted) return;
    ref.read(documentUploadProvider.notifier).useDefaultCategory(categories);
  }

  void _applyRenewal(RenewalSource? source) {
    if (source == null || !mounted) return;
    ref.read(documentUploadProvider.notifier).applyRenewal(source);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<DocumentUploadState>(documentUploadProvider, (prev, next) {
      _onFailed(context, ref, prev, next);
    });

    final state = ref.watch(documentUploadProvider);
    final failed = state.failure == UploadFailure.generic;
    final categories = ref.watch(documentCategoriesProvider);
    final renewId = widget.renewDocumentId;
    final renewal = renewId == null
        ? null
        : ref.watch(renewalSourceProvider(renewId));
    return PopScope(
      canPop: !state.isSaving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) DocumentFlow.reset(ref);
      },
      child: Scaffold(
        backgroundColor: AuroraColors.paper,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.aurora.contentMaxWidth,
              ),
              child: Column(
                children: [
                  UploadHeader(
                    onCancel: state.isSaving ? null : () => context.pop(),
                    onSave: state.isSaving ? null : () => _save(state),
                    status: _status,
                  ),
                  if (state.isSaving)
                    UploadProgressBar(progress: state.progress)
                  else if (failed)
                    AuroraShake(
                      controller: _failShake,
                      child: Column(
                        children: [
                          UploadProgressBar(
                            progress: state.progress,
                            failed: true,
                          ),
                          UploadFailedRow(onRetry: () => _save(state)),
                        ],
                      ),
                    ),
                  Expanded(
                    child: renewal != null && renewal.hasError
                        ? ErrorView(
                            message: DocsCopy.renewalLoadError,
                            onRetry: () =>
                                ref.invalidate(renewalSourceProvider(renewId!)),
                          )
                        : categories.hasError && categories.value == null
                        ? ErrorView(
                            message:
                                'We could not load your categories. '
                                'Check your connection and try again.',
                            onRetry: () =>
                                ref.invalidate(documentCategoriesProvider),
                          )
                        // A renewal waits for the old document's details so
                        // the form opens already filled in.
                        : AuroraSkeletonSwitcher(
                            loading:
                                categories.value == null ||
                                (renewId != null && !state.isRenewal),
                            skeleton: const UploadFormSkeleton(),
                            child: AuroraRevealItem(
                              index: 0,
                              child: UploadFormBody(
                                categories: categories.value ?? const [],
                                invalid: _invalid,
                                landed: _landed,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onFailed(
    BuildContext context,
    WidgetRef ref,
    DocumentUploadState? prev,
    DocumentUploadState next,
  ) {
    final failure = next.failure;
    if (failure == null || failure == prev?.failure) return;
    switch (failure) {
      case UploadFailure.limitReached:
        ref.read(documentUploadProvider.notifier).clearFailure();
        UpgradeSheet.show(context, config: DocsCopy.limitSheet);
      case UploadFailure.generic:
        // D10: one shake; the amber bar and Try again stay until it is tried.
        _failShake.shake();
    }
  }
}

/// A save that did not go through; the upload state says why.
class _UploadNotSaved implements Exception {
  const _UploadNotSaved();
}
