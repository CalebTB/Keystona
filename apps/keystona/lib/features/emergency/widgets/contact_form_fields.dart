import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_shake.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../contacts_copy.dart';
import '../presenters/contact_form_values.dart';
import '../presenters/contact_limits.dart';
import 'contact_category_picker.dart';
import 'contact_pick_button.dart';

/// The Add / Edit contact form's fields, in kit order. State lives in the
/// sheet; this only lays the fields out and reports edits.
class ContactFormFields extends StatelessWidget {
  const ContactFormFields({
    super.key,
    required this.name,
    required this.person,
    required this.phone,
    required this.afterHours,
    required this.email,
    required this.hours,
    required this.notes,
    required this.nameKey,
    required this.phoneKey,
    required this.nameShake,
    required this.phoneShake,
    required this.values,
    required this.category,
    required this.is24x7,
    required this.pin,
    required this.showAfterHours,
    required this.premium,
    required this.pinsUsed,
    required this.contactCount,
    required this.onPickFromPhone,
    required this.onEdited,
    required this.onCategory,
    required this.onShowAfterHours,
    required this.on24x7,
    required this.onPin,
  });

  final TextEditingController name;
  final TextEditingController person;
  final TextEditingController phone;
  final TextEditingController afterHours;
  final TextEditingController email;
  final TextEditingController hours;
  final TextEditingController notes;
  final GlobalKey nameKey;
  final GlobalKey phoneKey;
  final AuroraShakeController nameShake;
  final AuroraShakeController phoneShake;

  /// The live form values (read at validation time, not build time).
  final ContactFormValues Function() values;
  final String category;
  final bool is24x7;
  final bool pin;
  final bool showAfterHours;
  final bool premium;

  /// Pinned contacts, not counting the one being edited.
  final int pinsUsed;
  final int contactCount;
  final VoidCallback onPickFromPhone;
  final VoidCallback onEdited;
  final ValueChanged<String> onCategory;
  final VoidCallback onShowAfterHours;
  final ValueChanged<bool> on24x7;
  final ValueChanged<bool> onPin;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final now = values();
    final digits = now.phoneDigits;
    final phoneHelp = digits == 0
        ? null
        : (now.phoneValid
              ? ContactsCopy.phoneGood
              : ContactsCopy.phoneNeeds(digits));
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final tight = SizedBox(height: a.of(AuroraSpacing.space3));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContactPickButton(onTap: onPickFromPhone),
        gap,
        AuroraShake(
          key: nameKey,
          controller: nameShake,
          child: AuroraTextField(
            label: ContactsCopy.nameLabel,
            required: true,
            controller: name,
            hintText: ContactsCopy.nameHint,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? ContactsCopy.nameMissing : null,
            onChanged: (_) => onEdited(),
          ),
        ),
        gap,
        AuroraTextField(
          label: ContactsCopy.personLabel,
          controller: person,
          hintText: ContactsCopy.optional,
          onChanged: (_) => onEdited(),
        ),
        gap,
        ContactCategoryPicker(category: category, onChanged: onCategory),
        gap,
        AuroraShake(
          key: phoneKey,
          controller: phoneShake,
          child: AuroraTextField(
            label: ContactsCopy.phoneLabel,
            required: true,
            controller: phone,
            hintText: ContactsCopy.phoneHint,
            helperText: phoneHelp,
            keyboardType: TextInputType.phone,
            validator: (_) => values().phoneValid
                ? null
                : (values().phoneDigits == 0
                      ? ContactsCopy.phoneMissing
                      : ContactsCopy.phoneNeeds(values().phoneDigits)),
            onChanged: (_) => onEdited(),
          ),
        ),
        tight,
        if (showAfterHours)
          AuroraTextField(
            label: ContactsCopy.afterHoursLabel,
            controller: afterHours,
            hintText: ContactsCopy.optional,
            keyboardType: TextInputType.phone,
            onChanged: (_) => onEdited(),
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AddAfterHoursButton(onTap: onShowAfterHours),
          ),
        gap,
        AuroraTextField(
          label: ContactsCopy.emailLabel,
          controller: email,
          hintText: ContactsCopy.optional,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => onEdited(),
        ),
        gap,
        AuroraTextField(
          label: ContactsCopy.hoursLabel,
          controller: hours,
          hintText: ContactsCopy.hoursHint,
          onChanged: (_) => onEdited(),
        ),
        gap,
        AuroraToggleRow(
          label: ContactsCopy.answers247,
          helperText: ContactsCopy.answers247Helper,
          value: is24x7,
          onChanged: on24x7,
        ),
        tight,
        AuroraToggleRow(
          label: ContactsCopy.pinToggle,
          helperText: premium
              ? ContactsCopy.pinHelperPremium
              : ContactsCopy.pinHelper(pinsUsed, ContactLimits.freePins),
          value: pin,
          onChanged: onPin,
        ),
        gap,
        AuroraTextField(
          label: ContactsCopy.notesLabel,
          controller: notes,
          hintText: ContactsCopy.notesHint,
          helperText: ContactsCopy.notesHelper,
          maxLines: AuroraTextField.textareaOpenLines,
          onChanged: (_) => onEdited(),
        ),
        if (!premium) ...[
          gap,
          Text(
            ContactsCopy.footerCount(contactCount, ContactLimits.freeContacts),
            textAlign: TextAlign.center,
            style: AuroraType.helper,
          ),
        ],
      ],
    );
  }
}

class AddAfterHoursButton extends StatelessWidget {
  const AddAfterHoursButton({super.key, required this.onTap});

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
