import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../models/shutoff_detail.dart';
import '../../models/shutoff_local.dart';
import '../../models/shutoff_photo.dart';
import '../../presenters/shutoff_local_values.dart';
import '../../presenters/shutoff_photo_draft.dart';
import '../../providers/emergency_hub_provider.dart';
import '../../providers/shutoff_actions.dart';
import '../../providers/shutoff_detail_provider.dart';
import '../../shutoff_copy.dart';
import '../emergency_icons.dart';
import '../emergency_offline_note.dart';
import '../emergency_online_guard.dart';
import '../shutoff/shutoff_notice_card.dart';
import 'emergency_sheet_frame.dart';
import 'shutoff_local_fields.dart';
import 'shutoff_photo_actions.dart';
import 'shutoff_photos_field.dart';
import '../../../../core/widgets/aurora/save_flow.dart';

/// ShutoffLocal (kit 2.11): adds a local shutoff (one fixture's valve) to the
/// water shutoff, or edits and deletes one.
class ShutoffLocalSheet extends ConsumerStatefulWidget {
  const ShutoffLocalSheet({super.key, required this.detail, this.existing});

  /// The water shutoff the local belongs to, with its photos.
  final ShutoffDetail detail;

  /// The local being edited; null when adding.
  final ShutoffLocal? existing;

  /// Opens the sheet over the water screen. Offline it only says editing
  /// needs a connection.
  static Future<void> open(
    BuildContext context,
    WidgetRef ref,
    ShutoffDetail detail, {
    ShutoffLocal? existing,
  }) async {
    if (!EmergencyOnlineGuard.ensure(context, ref)) return;
    await EmergencySheetFrame.present<void>(
      context,
      (_) => ShutoffLocalSheet(detail: detail, existing: existing),
    );
  }

  @override
  ConsumerState<ShutoffLocalSheet> createState() => _ShutoffLocalSheetState();
}

class _ShutoffLocalSheetState extends ConsumerState<ShutoffLocalSheet> {
  late final ShutoffLocalValues _initial = ShutoffLocalValues.from(
    widget.existing,
  );
  late final _control = TextEditingController(text: _initial.label);
  late final _where = TextEditingController(text: _initial.where);
  late final _notes = TextEditingController(text: _initial.notes);
  late String? _handle = _initial.handle;
  late String? _turn = _initial.turn;
  late List<ShutoffPhotoDraft> _photos = [
    for (final type in _slotTypes)
      ShutoffPhotoDraft.of(type, _existingPhotos, widget.detail.photoUrls),
  ];
  bool _saving = false;
  final _formKey = GlobalKey<FormState>();

  /// Once Save has been tapped, fields re-check as they are edited.
  bool _tried = false;
  SaveStatus _status = SaveStatus.idle;

  static const _slotTypes = [ShutoffPhotoTypes.wide, ShutoffPhotoTypes.closeup];
  static const _slotLabels = [
    ShutoffCopy.slotLocalWhere,
    ShutoffCopy.slotCloseup,
  ];

  bool get _editing => widget.existing != null;

  List<ShutoffPhoto> get _existingPhotos => widget.existing == null
      ? const []
      : widget.detail.photosForLocal(widget.existing!.id);

  ShutoffLocalValues get _values => ShutoffLocalValues(
    label: _control.text,
    where: _where.text,
    handle: _handle,
    turn: _turn,
    notes: _notes.text,
  );

  @override
  void dispose() {
    _control.dispose();
    _where.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    if (_tried) _formKey.currentState?.validate();
  }

  void _refresh() {
    ref
      ..invalidate(emergencyHubProvider)
      ..invalidate(shutoffDetailProvider(widget.detail.shutoff.utilityType));
  }

  Future<void> _pickPhoto(int index) async {
    final next = await ShutoffPhotoActions.change(context, ref, _photos[index]);
    if (next == null || !mounted) return;
    setState(() => _photos = [..._photos]..[index] = next);
  }

  /// Outline and help on each bad field, scrolled into view. Never a shake or
  /// haptic: Emergency does not animate.
  void _showInvalid() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final form = _formKey.currentContext;
      if (mounted && form != null) revealFirstFormError(form);
    });
  }

  Future<void> _save() async {
    final values = _values;
    if (_saving) return;
    if (!values.isValid) {
      _showInvalid();
      return;
    }
    final actions = ref.read(shutoffActionsProvider);
    final sheetNavigator = Navigator.of(context);
    var photoFailures = 0;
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
          final result = await actions.saveLocal(
            shutoffId: widget.detail.shutoff.id,
            existing: widget.existing,
            values: values,
            photos: _photos,
          );
          photoFailures = result.photoFailures;
          return SaveOutcome.saved;
        },
        onDone: () {
          if (!mounted) return;
          _refresh();
          if (photoFailures > 0) {
            SnackbarService.showWarning(context, ShutoffCopy.photoFailed);
          }
          sheetNavigator.pop();
        },
      );
    } catch (_) {
      if (!mounted) return;
      SnackbarService.showError(context, ShutoffCopy.savedFailed);
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null || _saving) return;
    final sheetNavigator = Navigator.of(context);
    final actions = ref.read(shutoffActionsProvider);
    final confirmed = await ConfirmDialog.show(
      context,
      title: ShutoffCopy.deleteTitle,
      message: ShutoffCopy.deleteBody,
      confirmLabel: ShutoffCopy.deleteConfirm,
      onConfirm: () {},
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await actions.deleteLocal(existing.id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      SnackbarService.showError(context, ShutoffCopy.deleteFailed);
      return;
    }
    if (!mounted) return;
    _refresh();
    SnackbarService.showInfo(context, ShutoffCopy.deletedSnack);
    sheetNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return EmergencySheetFrame(
      title: ShutoffCopy.localTitle(editing: _editing),
      actionLabel: ShutoffCopy.save,
      onAction: _saving ? null : _save,
      busy: _saving,
      status: _status,
      child: Form(
        key: _formKey,
        autovalidateMode: _tried
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _ContextNote(),
            gap,
            ShutoffLocalFields(
              control: _control,
              where: _where,
              notes: _notes,
              handle: _handle,
              turn: _turn,
              onHandle: (v) => setState(() => _handle = v),
              onTurn: (v) => setState(() => _turn = v),
              onChanged: _changed,
              controlValidator: (v) =>
                  (v ?? '').trim().isEmpty ? ShutoffCopy.controlMissing : null,
              whereValidator: (v) =>
                  (v ?? '').trim().isEmpty ? ShutoffCopy.whereMissing : null,
            ),
            gap,
            ShutoffPhotosField(
              title: ShutoffCopy.localPhoto,
              drafts: _photos,
              labels: _slotLabels,
              onSlotTap: _pickPhoto,
            ),
            if (_editing) ...[gap, _DeleteLink(onTap: _delete)],
            gap,
            const EmergencyOfflineNote(),
          ],
        ),
      ),
    );
  }
}

class _ContextNote extends StatelessWidget {
  const _ContextNote();

  @override
  Widget build(BuildContext context) {
    final style = AuroraEmergencyType.rowBody;
    return ShutoffNoticeCard(
      icon: EmergencyIcons.forType('water'),
      iconColor: AuroraColors.ink,
      borderColor: AuroraColors.inkBorder,
      borderWidth: AuroraBorders.regular,
      radius: AuroraRadius.md,
      centered: true,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            const TextSpan(text: ShutoffCopy.localNoteLead),
            TextSpan(
              text: ShutoffCopy.localNoteStrong,
              style: style.copyWith(
                fontWeight: FontWeight.w600,
                color: AuroraColors.ink,
              ),
            ),
            const TextSpan(text: ShutoffCopy.localNoteTail),
          ],
        ),
      ),
    );
  }
}

class _DeleteLink extends StatelessWidget {
  const _DeleteLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AuroraPressable(
        onTap: onTap,
        semanticLabel: ShutoffCopy.deleteLocal,
        enforceTouchTarget: true,
        child: Text(
          ShutoffCopy.deleteLocal,
          style: AuroraType.button.copyWith(color: AuroraColors.coralDeep),
        ),
      ),
    );
  }
}
