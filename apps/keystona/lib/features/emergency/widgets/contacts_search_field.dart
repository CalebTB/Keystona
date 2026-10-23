import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../contacts_copy.dart';

/// The "Search names or trades" box. The screen owns the controller and
/// debounces [onChanged].
class ContactsSearchField extends StatelessWidget {
  const ContactsSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraContactSizes.searchHeight),
      ),
      padding: a.symmetric(horizontal: AuroraSpacing.space6),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.lg,
        border: Border.all(
          color: AuroraColors.inkInputBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            size: a.of(AuroraContactSizes.searchIcon),
            color: AuroraColors.inkPlaceholder,
          ),
          SizedBox(width: a.of(AuroraSpacing.space4)),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: AuroraType.input,
              cursorColor: AuroraColors.cobalt,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: ContactsCopy.searchHint,
                hintStyle: AuroraType.input.copyWith(
                  color: AuroraColors.inkPlaceholder,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
