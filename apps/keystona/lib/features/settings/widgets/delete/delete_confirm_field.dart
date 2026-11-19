import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_c.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../settings_copy.dart';

/// "TYPE DELETE TO CONFIRM" and its box. The border turns coral once the word
/// matches.
class DeleteConfirmField extends StatelessWidget {
  const DeleteConfirmField({
    super.key,
    required this.controller,
    required this.matches,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool matches;
  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: AuroraRadius.md,
      borderSide: BorderSide(color: color, width: width),
    );
    final idle = border(AuroraColors.inkInputBorder, AuroraBorders.regular);
    final ok = border(AuroraColors.coral, AuroraBorders.emphasis);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space2),
      children: [
        Text(SettingsCopy.deleteTypeLabel, style: AuroraType.label),
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.inputHeight),
          ),
          child: Semantics(
            label: SettingsCopy.deleteTypeLabel,
            textField: true,
            child: TextField(
              controller: controller,
              enabled: enabled,
              onChanged: onChanged,
              style: AuroraSettingsCType.word,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              cursorColor: AuroraColors.coral,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: a.of(AuroraSpacing.space6),
                  vertical: a.of(AuroraSpacing.space5),
                ),
                enabledBorder: matches ? ok : idle,
                focusedBorder: matches ? ok : idle,
                disabledBorder: idle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
