import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../cache/emergency_connectivity.dart';
import '../cache/offline_write_exception.dart';
import '../insurance_copy.dart';
import '../models/insurance_policy.dart';
import '../providers/insurance_provider.dart';
import '../services/insurance_form_controller.dart';
import '../services/insurance_scan_service.dart';
import '../widgets/document_link_picker.dart';
import '../widgets/insurance/insurance_actions.dart';
import '../widgets/insurance/insurance_form_body.dart';
import '../widgets/insurance/insurance_form_header.dart';

/// AddInsurance (kit 2.37), also Edit when [existingPolicy] is set. Drawn as
/// the kit's sheet header (Cancel | title | Save). Saving needs a connection.
///
/// "Add a flood policy" pushes this route with `extra: 'flood'` to preselect
/// the kind.
class InsuranceFormScreen extends ConsumerStatefulWidget {
  const InsuranceFormScreen({super.key, this.existingPolicy, this.initialKind});

  final InsurancePolicy? existingPolicy;

  /// Kind preselected on a new policy (`policy_type` value).
  final String? initialKind;

  @override
  ConsumerState<InsuranceFormScreen> createState() =>
      _InsuranceFormScreenState();
}

class _InsuranceFormScreenState extends ConsumerState<InsuranceFormScreen> {
  late final InsuranceFormController _form;
  bool _saving = false;
  SaveStatus _status = SaveStatus.idle;
  bool _presetRead = false;
  final _formKey = GlobalKey<FormState>();
  final _refs = InsuranceFieldRefs();

  /// Once Save has been tapped, fields re-check as they are edited.
  bool _tried = false;

  bool get _editing => widget.existingPolicy != null;

  @override
  void initState() {
    super.initState();
    _form = InsuranceFormController(existing: widget.existingPolicy);
    final kind = widget.initialKind;
    if (!_editing && kind != null) _form.setKind(kind);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_presetRead) return;
    _presetRead = true;
    if (_editing || widget.initialKind != null) return;
    // The list passes the kind as the route's `extra` (the router builds this
    // screen without arguments).
    final extra = GoRouter.maybeOf(context) == null
        ? null
        : GoRouterState.of(context).extra;
    if (extra is String && InsuranceCopy.kinds.any((k) => k.value == extra)) {
      _form.setKind(extra);
    }
  }

  @override
  void dispose() {
    _refs.dispose();
    _form.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  /// A6: outline and help on each bad field; the first shakes (a no-op in
  /// Emergency) and scrolls into view. Nothing is saved.
  void _showInvalid(InsuranceField? first) {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    if (first == null) return;
    _refs.shake(first);
    final field = _refs.contextOf(first);
    if (field == null) return;
    Scrollable.ensureVisible(
      field,
      curve: AuroraMotion.out,
      duration: AuroraMotion.of(context).jump(AuroraMotion.fade),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final bad = InsuranceFieldRefs.firstInvalid(_form);
    if (bad != null || !_form.isReady) {
      _showInvalid(bad);
      return;
    }
    if (!InsuranceActions.canWrite(context, ref)) return;
    final notifier = ref.read(insurancePoliciesProvider.notifier);
    final data = _form.toColumns();
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) {
            setState(() {
              _status = s;
              _saving = s == SaveStatus.saving;
            });
          }
        },
        save: () async {
          final policy = widget.existingPolicy;
          if (policy == null) {
            await notifier.addPolicy(data);
          } else {
            await notifier.savePolicy(policy.id, data);
          }
          return SaveOutcome.saved;
        },
        onDone: _close,
      );
    } on OfflineWriteException {
      if (mounted) InsuranceActions.showNeedsConnection(context);
    } catch (_) {
      if (mounted) {
        SnackbarService.showError(context, InsuranceCopy.saveFailed);
      }
    }
  }

  Future<void> _scan() async {
    try {
      // note: apply the returned fields to the form once the scan exists.
      await InsuranceScanService.scanDeclarations();
    } on UnimplementedError {
      if (mounted) SnackbarService.showInfo(context, InsuranceCopy.scanFailed);
    }
  }

  Future<void> _pickPdf() async {
    final doc = await showDocumentLinkPicker(context);
    if (doc != null) _form.setDocument(doc.id, doc.name);
  }

  Future<void> _delete() async {
    final policy = widget.existingPolicy;
    if (policy == null || _saving) return;
    final deleted = await InsuranceActions.deleteWithUndo(context, ref, policy);
    if (deleted && mounted) _close();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    // Watched so the provider lives (and has read connectivity) before a write
    // handler reads it; a bare read would always see the optimistic default.
    ref.watch(emergencyOnlineProvider);
    final premium = ref.watch(isPremiumProvider);
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
            child: Column(
              children: [
                ListenableBuilder(
                  listenable: _form,
                  builder: (context, _) => InsuranceFormHeader(
                    title: _editing
                        ? InsuranceCopy.editTitle
                        : InsuranceCopy.addTitle,
                    onCancel: _close,
                    onSave: _saving ? null : _save,
                    status: _status,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.space7),
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.space10) +
                          MediaQuery.viewInsetsOf(context).bottom,
                    ),
                    child: InsuranceFormBody(
                      controller: _form,
                      formKey: _formKey,
                      autovalidate: _tried,
                      refs: _refs,
                      showScan: premium && !_editing,
                      onScan: _scan,
                      onPickPdf: _pickPdf,
                      footer: _editing
                          ? GhostButton(
                              label: InsuranceCopy.deleteButton,
                              onPressed: _delete,
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
