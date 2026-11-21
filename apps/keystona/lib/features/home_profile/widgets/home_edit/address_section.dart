import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../edit/home_edit_form.dart';
import '../../home_edit_copy.dart';
import '../shared/mono_section_label.dart';
import 'field_pair.dart';
import 'home_edit_fields.dart';

/// ADDRESS: street, then city, state and ZIP.
class AddressSection extends StatelessWidget {
  const AddressSection({super.key, required this.form, this.fields});

  final HomeEditForm form;
  final HomeEditFields? fields;

  /// City, state and ZIP share a row 1.4 : 0.7 : 1.
  static const List<int> _flexes = [14, 7, 10];

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ListenableBuilder(
      listenable: form,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: a.of(AuroraSpacing.space6),
        children: [
          const MonoSectionLabel(HomeEditCopy.address),
          fields.wrapField(
            HomeEditField.street,
            AuroraTextField(
              label: HomeEditCopy.street,
              controller: form.street,
              required: true,
              keyboardType: TextInputType.streetAddress,
              validator: (_) => form.errorFor(HomeEditField.street),
            ),
          ),
          FieldPair(
            flexes: _flexes,
            children: [
              fields.wrapField(
                HomeEditField.city,
                AuroraTextField(
                  label: HomeEditCopy.city,
                  controller: form.city,
                  validator: (_) => form.errorFor(HomeEditField.city),
                ),
              ),
              fields.wrapField(
                HomeEditField.state,
                AuroraTextField(
                  label: HomeEditCopy.state,
                  controller: form.state,
                  helperText: form.stateHelp,
                  validator: (_) => form.errorFor(HomeEditField.state),
                ),
              ),
              fields.wrapField(
                HomeEditField.zip,
                AuroraTextField(
                  label: HomeEditCopy.zip,
                  controller: form.zip,
                  keyboardType: TextInputType.number,
                  validator: (_) => form.errorFor(HomeEditField.zip),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
