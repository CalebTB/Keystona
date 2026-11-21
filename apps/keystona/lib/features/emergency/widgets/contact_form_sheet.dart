import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/emergency_motion_scope.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/widgets/aurora/aurora_shake.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../../subscription/models/free_limits.dart';
import '../contacts_copy.dart';
import '../models/emergency_contact.dart';
import '../presenters/contact_actions.dart';
import '../presenters/contact_form_values.dart';
import '../presenters/contact_limits.dart';
import '../providers/contacts_list_provider.dart';
import '../providers/online_status_provider.dart';
import '../providers/phone_contact_picker_provider.dart';
import '../services/phone_contact_picker.dart';
import 'contact_category_picker.dart';
import 'contact_form_header.dart';
import 'contact_pick_button.dart';
import '../../../core/widgets/aurora/save_flow.dart';

/// Opens the Add / Edit contact sheet. Returns the id of the contact that was
/// created or saved, or null when the sheet was cancelled.
///
/// Projects can call this to add a contractor without leaving its screen.
Future<String?> showAddContactSheet(
  BuildContext context, {
  EmergencyContact? existing,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    // R6: an Emergency screen's sheets hard cut too.
    sheetAnimationStyle: EmergencyMotionScope.sheetAnimationStyle(context),
    backgroundColor: AuroraColors.paper,
    barrierColor: AuroraColors.scrim,
    shape: RoundedRectangleBorder(borderRadius: AuroraSheet.topRadius(context)),
    builder: (sheetContext) => SizedBox(
      height: AuroraSheetHeight.full.resolve(sheetContext),
      child: ContactFormSheet(
        existing: existing,
        asSheet: true,
        // The sheet's own context pops the sheet.
        onClose: (id) => Navigator.of(sheetContext).pop(id),
      ),
    ),
  );
}

/// The Add / Edit contact form, as a sheet ([asSheet]) or a full page.
class ContactFormSheet extends ConsumerStatefulWidget {
  const ContactFormSheet({
    super.key,
    required this.onClose,
    required this.asSheet,
    this.existing,
  });

  /// Null adds a contact; a contact edits it.
  final EmergencyContact? existing;
  final bool asSheet;

  /// Called with the saved contact's id, or null on Cancel.
  final ValueChanged<String?> onClose;

  @override
  ConsumerState<ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends ConsumerState<ContactFormSheet> {
  late final TextEditingController _name;
  late final TextEditingController _person;
  late final TextEditingController _phone;
  late final TextEditingController _afterHours;
  late final TextEditingController _email;
  late final TextEditingController _hours;
  late final TextEditingController _notes;
  late String _category;
  late bool _is24x7;
  late bool _pin;
  late bool _showAfterHours;
  SaveStatus _status = SaveStatus.idle;
  final _formKey = GlobalKey<FormState>();
  final _nameShake = AuroraShakeController();
  final _phoneShake = AuroraShakeController();
  final _nameKey = GlobalKey();
  final _phoneKey = GlobalKey();

  /// Once Save has been tapped, fields re-check as the person edits them.
  bool _tried = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    final v = c == null
        ? const ContactFormValues(category: 'electrician', pin: false)
        : ContactFormValues.from(c);
    _name = TextEditingController(text: v.name);
    _person = TextEditingController(text: v.person);
    _phone = TextEditingController(text: v.phone);
    _afterHours = TextEditingController(text: v.afterHours);
    _email = TextEditingController(text: v.email);
    _hours = TextEditingController(text: v.hours);
    _notes = TextEditingController(text: v.notes);
    _category = v.category;
    _is24x7 = v.is24x7;
    _pin = v.pin;
    _showAfterHours = v.afterHours.isNotEmpty;
  }

  @override
  void dispose() {
    _nameShake.dispose();
    _phoneShake.dispose();
    for (final c in [
      _name,
      _person,
      _phone,
      _afterHours,
      _email,
      _hours,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  ContactFormValues get _values => ContactFormValues(
    name: _name.text,
    person: _person.text,
    phone: _phone.text,
    afterHours: _showAfterHours ? _afterHours.text : '',
    email: _email.text,
    hours: _hours.text,
    notes: _notes.text,
    category: _category,
    is24x7: _is24x7,
    pin: _pin,
  );

  List<EmergencyContact> get _all =>
      ref.read(contactsListProvider).value ?? const <EmergencyContact>[];

  Future<void> _setPin(bool value) async {
    if (value && !(widget.existing?.isFavorite ?? false)) {
      final used = _all.where((c) => c.isFavorite).length;
      final premium = ref.read(isPremiumProvider);
      if (!ContactLimits.canPin(pinned: used, premium: premium)) {
        await ContactActions.showPinLimit(context);
        return;
      }
    }
    setState(() => _pin = value);
  }

  Future<void> _pickFromPhone() async {
    final result = await ref.read(phoneContactPickerProvider).pick();
    if (!mounted) return;
    switch (result) {
      case PhonePickDenied():
        SnackbarService.showWarning(context, ContactsCopy.permissionDenied);
      case PhonePickCancelled():
        break;
      case PhonePicked():
        setState(() {
          final company = result.company?.trim() ?? '';
          if (company.isNotEmpty) {
            _name.text = company;
            _person.text = result.displayName;
          } else {
            _name.text = result.displayName;
            _person.clear();
          }
          if (result.phone != null) _phone.text = result.phone!;
          if (result.email != null) _email.text = result.email!;
        });
    }
  }

  /// A6: outline and help on each bad field; the first shakes (a no-op in
  /// Emergency) and scrolls into view. Nothing is saved.
  void _showInvalid() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    final nameBad = _name.text.trim().isEmpty;
    (nameBad ? _nameShake : _phoneShake).shake();
    final field = (nameBad ? _nameKey : _phoneKey).currentContext;
    if (field == null) return;
    Scrollable.ensureVisible(
      field,
      curve: AuroraMotion.out,
      duration: AuroraMotion.of(context).jump(AuroraMotion.fade),
    );
  }

  Future<void> _save() async {
    if (!_values.canSave) {
      _showInvalid();
      return;
    }
    final online = ref.read(onlineStatusProvider);
    if (!ContactActions.requireOnline(context, online: online)) return;
    final premium = ref.read(isPremiumProvider);
    if (!_editing &&
        !ContactLimits.canAdd(count: _all.length, premium: premium)) {
      await ContactActions.showContactLimit(context);
      return;
    }
    final notifier = ref.read(contactsListProvider.notifier);
    final data = _values.toData();
    String? savedId;
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          final saved = _editing
              ? await notifier.updateContact(widget.existing!.id, data)
              : await notifier.addContact(data);
          savedId = saved.id;
          return SaveOutcome.saved;
        },
        onDone: () => widget.onClose(savedId!),
      );
    } on ContactLimitReachedException {
      // The server's cap (KL001) fired: same sheet as the client check.
      if (!mounted) return;
      await ContactActions.showContactLimit(context);
    } catch (_) {
      if (!mounted) return;
      SnackbarService.showError(context, ContactsCopy.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final values = _values;
    // Watched so the provider lives (and has read connectivity) before a write
    // handler reads it; a bare read would always see the optimistic default.
    ref.watch(onlineStatusProvider);
    final premium = ref.watch(isPremiumProvider);
    final all =
        ref.watch(contactsListProvider).value ?? const <EmergencyContact>[];
    final digits = values.phoneDigits;
    final phoneHelp = digits == 0
        ? null
        : (values.phoneValid
              ? ContactsCopy.phoneGood
              : ContactsCopy.phoneNeeds(digits));
    final used = all
        .where((c) => c.isFavorite && c.id != widget.existing?.id)
        .length;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final tight = SizedBox(height: a.of(AuroraSpacing.space3));
    return Material(
      color: AuroraColors.paper,
      child: Column(
        children: [
          ContactFormHeader(
            title: _editing ? ContactsCopy.editTitle : ContactsCopy.addTitle,
            showGrabber: widget.asSheet,
            status: _status,
            onCancel: () => widget.onClose(null),
            onSave: _status != SaveStatus.saving ? _save : null,
          ),
          Expanded(
            child: Form(
              key: _formKey,
              autovalidateMode: _tried
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  a.of(AuroraSpacing.screenPadH),
                  a.of(AuroraSpacing.space7),
                  a.of(AuroraSpacing.screenPadH),
                  a.of(AuroraContactSizes.bottomPad) +
                      MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ContactPickButton(onTap: _pickFromPhone),
                        gap,
                        AuroraShake(
                          key: _nameKey,
                          controller: _nameShake,
                          child: AuroraTextField(
                            label: ContactsCopy.nameLabel,
                            required: true,
                            controller: _name,
                            hintText: ContactsCopy.nameHint,
                            validator: (v) => (v ?? '').trim().isEmpty
                                ? ContactsCopy.nameMissing
                                : null,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        gap,
                        AuroraTextField(
                          label: ContactsCopy.personLabel,
                          controller: _person,
                          hintText: ContactsCopy.optional,
                          onChanged: (_) => setState(() {}),
                        ),
                        gap,
                        ContactCategoryPicker(
                          category: _category,
                          onChanged: (v) => setState(() => _category = v),
                        ),
                        gap,
                        AuroraShake(
                          key: _phoneKey,
                          controller: _phoneShake,
                          child: AuroraTextField(
                            label: ContactsCopy.phoneLabel,
                            required: true,
                            controller: _phone,
                            hintText: ContactsCopy.phoneHint,
                            helperText: phoneHelp,
                            keyboardType: TextInputType.phone,
                            validator: (_) => _values.phoneValid
                                ? null
                                : (_values.phoneDigits == 0
                                      ? ContactsCopy.phoneMissing
                                      : ContactsCopy.phoneNeeds(
                                          _values.phoneDigits,
                                        )),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        tight,
                        if (_showAfterHours)
                          AuroraTextField(
                            label: ContactsCopy.afterHoursLabel,
                            controller: _afterHours,
                            hintText: ContactsCopy.optional,
                            keyboardType: TextInputType.phone,
                            onChanged: (_) => setState(() {}),
                          )
                        else
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _AddAfterHours(
                              onTap: () =>
                                  setState(() => _showAfterHours = true),
                            ),
                          ),
                        gap,
                        AuroraTextField(
                          label: ContactsCopy.emailLabel,
                          controller: _email,
                          hintText: ContactsCopy.optional,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setState(() {}),
                        ),
                        gap,
                        AuroraTextField(
                          label: ContactsCopy.hoursLabel,
                          controller: _hours,
                          hintText: ContactsCopy.hoursHint,
                          onChanged: (_) => setState(() {}),
                        ),
                        gap,
                        AuroraToggleRow(
                          label: ContactsCopy.answers247,
                          helperText: ContactsCopy.answers247Helper,
                          value: _is24x7,
                          onChanged: (v) => setState(() => _is24x7 = v),
                        ),
                        tight,
                        AuroraToggleRow(
                          label: ContactsCopy.pinToggle,
                          helperText: premium
                              ? ContactsCopy.pinHelperPremium
                              : ContactsCopy.pinHelper(
                                  used,
                                  ContactLimits.freePins,
                                ),
                          value: _pin,
                          onChanged: _setPin,
                        ),
                        gap,
                        AuroraTextField(
                          label: ContactsCopy.notesLabel,
                          controller: _notes,
                          hintText: ContactsCopy.notesHint,
                          helperText: ContactsCopy.notesHelper,
                          maxLines: AuroraTextField.textareaOpenLines,
                          onChanged: (_) => setState(() {}),
                        ),
                        if (!premium) ...[
                          gap,
                          Text(
                            ContactsCopy.footerCount(
                              all.length,
                              ContactLimits.freeContacts,
                            ),
                            textAlign: TextAlign.center,
                            style: AuroraType.helper,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddAfterHours extends StatelessWidget {
  const _AddAfterHours({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: ContactsCopy.addAfterHours,
      enforceTouchTarget: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add,
            size: a.of(AuroraIconSizes.sm),
            color: AuroraColors.cobalt,
          ),
          SizedBox(width: a.of(AuroraSpacing.space2)),
          Flexible(
            child: Text(
              ContactsCopy.addAfterHours,
              style: AuroraType.buttonSm.copyWith(color: AuroraColors.cobalt),
            ),
          ),
        ],
      ),
    );
  }
}
