import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../edit/home_edit_form.dart';
import '../../home_edit_copy.dart';
import '../../home_profile_format.dart';
import '../../models/home_profile_overview.dart';
import '../../models/property_edits.dart';
import '../../models/property_kind.dart';
import '../shared/mono_section_label.dart';
import 'address_section.dart';
import 'climate_card.dart';
import 'edit_photo_row.dart';
import 'edit_top_bar.dart';
import 'home_edit_fields.dart';
import 'kind_of_home_grid.dart';
import 'month_year_sheet.dart';
import 'purchase_section.dart';
import 'size_age_section.dart';
import '../../../../core/widgets/aurora/save_flow.dart';

/// Picks a cover photo; null when the person cancels.
typedef CoverPhotoPicker = Future<File?> Function(BuildContext context);

/// Writes the edits; throws when the save fails.
typedef SaveEdits = Future<void> Function(PropertyEdits edits);

/// The HomeEdit form for a loaded property. It owns the [HomeEditForm]: later
/// refreshes of the overview do not touch what the person has typed.
class HomeEditBody extends StatefulWidget {
  const HomeEditBody({
    super.key,
    required this.overview,
    required this.pickPhoto,
    required this.onSave,
    required this.onCancel,
    required this.onSaved,
    required this.onSaveFailed,
  });

  final HomeProfileOverview overview;
  final CoverPhotoPicker pickPhoto;
  final SaveEdits onSave;
  final VoidCallback onCancel;
  final VoidCallback onSaved;
  final VoidCallback onSaveFailed;

  @override
  State<HomeEditBody> createState() => _HomeEditBodyState();
}

class _HomeEditBodyState extends State<HomeEditBody> {
  late final HomeEditForm _form = HomeEditForm(widget.overview.property);
  final _fields = HomeEditFields();
  final _formKey = GlobalKey<FormState>();
  SaveStatus _status = SaveStatus.idle;

  /// Once Save has been tapped, fields re-check as the person edits them.
  bool _tried = false;

  @override
  void dispose() {
    _fields.dispose();
    _form.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_status == SaveStatus.saving) return;
    final bad = _form.firstInvalid;
    if (bad != null) {
      _showInvalid(bad);
      return;
    }
    if (!_form.dirty) return;
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          await widget.onSave(_form.toEdits());
          return SaveOutcome.saved;
        },
        onDone: widget.onSaved,
      );
    } catch (_) {
      if (!mounted) return;
      widget.onSaveFailed();
    }
  }

  /// A6: red outline and help on every bad field, the first one shakes and
  /// scrolls into view. Nothing is saved.
  void _showInvalid(HomeEditField first) {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    _fields.shake(first);
    final field = _fields.contextOf(first);
    if (field == null) return;
    Scrollable.ensureVisible(
      field,
      curve: AuroraMotion.out,
      duration: AuroraMotion.of(context).jump(AuroraMotion.fade),
    );
  }

  Future<void> _pickPhoto() async {
    final file = await widget.pickPhoto(context);
    if (file != null && mounted) _form.setPhoto(file);
  }

  Future<void> _pickGarage() async {
    final kinds = HomeEditCopy.garageKinds;
    final choice = await AuroraSheet.actionSheet(
      context,
      title: HomeEditCopy.garageSheet,
      actions: [
        for (final k in kinds) AuroraSheetAction(label: k.label),
        const AuroraSheetAction(label: HomeEditCopy.garageNone),
      ],
    );
    if (choice == null || !mounted) return;
    _form.setGarage(choice < kinds.length ? kinds[choice].value : null);
  }

  Future<void> _pickDate() async {
    final choice = await MonthYearSheet.show(
      context,
      initial: _form.purchaseDate,
      now: DateTime.now(),
    );
    if (choice != null && mounted) _form.setPurchaseDate(choice.date);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: Column(
          children: [
            ListenableBuilder(
              listenable: _form,
              builder: (context, _) => EditTopBar(
                onCancel: widget.onCancel,
                onSave: _form.dirty && _status != SaveStatus.saving
                    ? _save
                    : null,
                status: _status,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        a.of(AuroraSpacing.screenPadH),
                        a.of(AuroraSpacing.space8),
                        a.of(AuroraSpacing.screenPadH),
                        a.of(AuroraSpacing.space10),
                      ),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: _tried
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: a.of(AuroraSpacing.space9),
                          children: [
                            _Photo(
                              form: _form,
                              photoUrl: widget.overview.exteriorPhotoSignedUrl,
                              cacheKey:
                                  widget.overview.property.exteriorPhotoPath,
                              onPick: _pickPhoto,
                            ),
                            AddressSection(form: _form, fields: _fields),
                            _KindOfHome(form: _form),
                            SizeAgeSection(
                              form: _form,
                              onPickGarage: _pickGarage,
                              fields: _fields,
                            ),
                            PurchaseSection(
                              form: _form,
                              onPickDate: _pickDate,
                              fields: _fields,
                            ),
                            _Climate(form: _form),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.form,
    required this.photoUrl,
    required this.cacheKey,
    required this.onPick,
  });

  final HomeEditForm form;
  final String? photoUrl;
  final String? cacheKey;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space3),
      children: [
        const MonoSectionLabel(HomeEditCopy.photo),
        ListenableBuilder(
          listenable: form,
          builder: (context, _) => EditPhotoRow(
            photoUrl: photoUrl,
            cacheKey: cacheKey,
            localPhoto: form.photo,
            onPick: onPick,
          ),
        ),
      ],
    );
  }
}

class _KindOfHome extends StatelessWidget {
  const _KindOfHome({required this.form});

  final HomeEditForm form;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space5),
      children: [
        const MonoSectionLabel(HomeEditCopy.kindOfHome),
        ListenableBuilder(
          listenable: form,
          builder: (context, _) => KindOfHomeGrid(
            choices: PropertyKinds.choices,
            selected: form.kind,
            onChanged: form.setKind,
          ),
        ),
      ],
    );
  }
}

class _Climate extends StatelessWidget {
  const _Climate({required this.form});

  final HomeEditForm form;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space3),
      children: [
        const MonoSectionLabel(HomeEditCopy.climate),
        ListenableBuilder(
          listenable: form,
          builder: (context, _) => ClimateCard(
            title:
                HomeFormat.climateLabel(form.initial) ??
                HomeEditCopy.climateUnset,
            note: form.zipHelp,
          ),
        ),
      ],
    );
  }
}
