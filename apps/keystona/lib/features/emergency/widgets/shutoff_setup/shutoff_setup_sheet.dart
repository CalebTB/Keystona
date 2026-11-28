import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../home/providers/home_provider.dart';
import '../../models/breaker_entry.dart';
import '../../models/shutoff_detail.dart';
import '../../models/shutoff_photo.dart';
import '../../presenters/shutoff_form_values.dart';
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
import 'shutoff_basics_fields.dart';
import 'shutoff_company_fields.dart';
import 'shutoff_electric_fields.dart';
import 'shutoff_photo_actions.dart';
import 'shutoff_photos_field.dart';
import '../../../../core/widgets/aurora/save_flow.dart';

/// ShutoffSetup (kit 2.9): the sheet that sets up, or edits, the water, gas or
/// electrical shutoff. Save is grey until WHERE IS IT is filled.
class ShutoffSetupSheet extends ConsumerStatefulWidget {
  const ShutoffSetupSheet({super.key, required this.utilityType, this.detail});

  final String utilityType;

  /// The shutoff being edited, with its photos; null when setting up.
  final ShutoffDetail? detail;

  /// Opens the sheet over the current screen. Offline it only says editing
  /// needs a connection.
  static Future<void> open(
    BuildContext context,
    WidgetRef ref,
    String utilityType,
  ) async {
    if (!EmergencyOnlineGuard.ensure(context, ref)) return;
    ShutoffDetail? detail;
    try {
      detail = await ref.read(shutoffDetailProvider(utilityType).future);
    } catch (_) {
      // Editing still works without the photos.
    }
    if (!context.mounted) return;
    await EmergencySheetFrame.present<void>(
      context,
      (_) => ShutoffSetupSheet(utilityType: utilityType, detail: detail),
    );
  }

  @override
  ConsumerState<ShutoffSetupSheet> createState() => _ShutoffSetupSheetState();
}

class _ShutoffSetupSheetState extends ConsumerState<ShutoffSetupSheet> {
  late final ShutoffFormValues _initial = ShutoffFormValues.from(
    widget.utilityType,
    widget.detail?.shutoff,
  );
  late final _where = TextEditingController(text: _initial.where);
  late final _tools = TextEditingController(text: _initial.tools);
  late final _notes = TextEditingController(text: _initial.notes);
  late final _company = TextEditingController(text: _initial.companyName);
  late final _phone = TextEditingController(text: _initial.companyPhone);
  late final _amps = TextEditingController(text: _initial.mainAmps);
  late final _mainWhere = TextEditingController(text: _initial.mainWhere);
  late String? _valve = _initial.valve;
  late String? _turn = _initial.turn;
  late List<BreakerEntry> _breakers = _initial.breakers;
  late List<ShutoffPhotoDraft> _photos = _slotTypes
      .map(
        (type) => ShutoffPhotoDraft.of(
          type,
          widget.detail?.mainPhotos ?? const <ShutoffPhoto>[],
          widget.detail?.photoUrls ?? const {},
        ),
      )
      .toList();
  bool _saving = false;
  final _formKey = GlobalKey<FormState>();

  /// Once Save has been tapped, fields re-check as they are edited.
  bool _tried = false;
  SaveStatus _status = SaveStatus.idle;

  bool get _electrical => widget.utilityType == 'electrical';
  bool get _editing => widget.detail?.shutoff.isComplete ?? false;

  List<String> get _slotTypes => [
    ShutoffPhotoTypes.wide,
    _electrical ? ShutoffPhotoTypes.panel : ShutoffPhotoTypes.closeup,
  ];

  List<String> get _slotLabels => [
    ShutoffCopy.slotWide,
    _electrical ? ShutoffCopy.slotPanel : ShutoffCopy.slotCloseup,
  ];

  ShutoffFormValues get _values => ShutoffFormValues(
    type: widget.utilityType,
    where: _where.text,
    valve: _valve,
    turn: _turn,
    tools: _tools.text,
    notes: _notes.text,
    companyName: _company.text,
    companyPhone: _phone.text,
    mainAmps: _amps.text,
    mainWhere: _mainWhere.text,
    breakers: _breakers,
  );

  @override
  void dispose() {
    for (final c in [
      _where,
      _tools,
      _notes,
      _company,
      _phone,
      _amps,
      _mainWhere,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() {
    setState(() {});
    if (_tried) _formKey.currentState?.validate();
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
          final result = await actions.saveSetup(
            values: values,
            photos: _photos,
          );
          photoFailures = result.photoFailures;
          return SaveOutcome.saved;
        },
        onDone: () {
          if (!mounted) return;
          ref
            ..invalidate(emergencyHubProvider)
            ..invalidate(shutoffDetailProvider(widget.utilityType))
            // Home's setup guide counts finished shutoffs.
            ..invalidate(homeProvider);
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

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return EmergencySheetFrame(
      title: ShutoffCopy.setupTitle(widget.utilityType, editing: _editing),
      actionLabel: _editing ? ShutoffCopy.save : ShutoffCopy.markReady,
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
            if (widget.utilityType == 'gas') ...[const _GasNote(), gap],
            ShutoffBasicsFields(
              utilityType: widget.utilityType,
              where: _where,
              tools: _tools,
              notes: _notes,
              valve: _valve,
              turn: _turn,
              onValve: (v) => setState(() => _valve = v),
              onTurn: (v) => setState(() => _turn = v),
              onChanged: _changed,
              whereValidator: (v) =>
                  (v ?? '').trim().isEmpty ? ShutoffCopy.whereMissing : null,
              afterWhere: _electrical
                  ? ShutoffElectricFields(
                      amps: _amps,
                      mainWhere: _mainWhere,
                      breakers: _breakers,
                      onChanged: _changed,
                      ampsValidator: (_) =>
                          _values.ampsOk ? null : ShutoffCopy.ampsBad,
                      onBreakers: (list) => setState(() => _breakers = list),
                    )
                  : null,
            ),
            if (widget.utilityType != 'water') ...[
              gap,
              ShutoffCompanyFields(
                utilityType: widget.utilityType,
                name: _company,
                phone: _phone,
                onChanged: _changed,
                phoneValidator: (_) =>
                    _values.phoneOk ? null : ShutoffCopy.phoneBad,
              ),
            ],
            gap,
            ShutoffPhotosField(
              title: ShutoffCopy.photos,
              drafts: _photos,
              labels: _slotLabels,
              onSlotTap: _pickPhoto,
              helper: ShutoffCopy.photosHelp,
            ),
            gap,
            const EmergencyOfflineNote(),
          ],
        ),
      ),
    );
  }
}

/// "Smell gas? Leave the house and call 911 from outside..." in a coral
/// outline: the safe thing comes first on the gas form.
class _GasNote extends StatelessWidget {
  const _GasNote();

  @override
  Widget build(BuildContext context) {
    final style = AuroraEmergencyType.noticeBody.copyWith(
      color: AuroraColors.ink,
    );
    return ShutoffNoticeCard(
      icon: EmergencyIcons.warning,
      iconColor: AuroraColors.coral,
      borderColor: AuroraColors.coral,
      radius: AuroraRadius.lg,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(
              text: ShutoffCopy.gasNoteLead,
              style: style.copyWith(fontWeight: FontWeight.w700),
            ),
            const TextSpan(text: ShutoffCopy.gasNoteBody),
          ],
        ),
      ),
    );
  }
}
