import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../settings_copy.dart';

/// "Search help": a bordered field with a magnifier. Filters as you type.
class HelpSearchField extends StatelessWidget {
  const HelpSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkInputBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSettingsBSizes.searchHeight),
        ),
        child: Padding(
          padding: a.symmetric(horizontal: AuroraSpacing.space6),
          child: Row(
            children: [
              Icon(
                CupertinoIcons.search,
                size: a.of(AuroraIconSizes.md),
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
                    hintText: SettingsCopy.helpSearch,
                    hintStyle: AuroraType.input.copyWith(
                      color: AuroraColors.inkPlaceholder,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
