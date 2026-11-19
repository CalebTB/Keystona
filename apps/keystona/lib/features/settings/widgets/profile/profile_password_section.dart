import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../password_strength.dart';
import '../../settings_copy.dart';
import 'profile_password_field.dart';
import 'profile_strength_bar.dart';

/// "• PASSWORD  Change". Open it to enter the current and a new password;
/// closed it is just the header. Only shown for email sign-ins.
class ProfilePasswordSection extends StatelessWidget {
  const ProfilePasswordSection({
    super.key,
    required this.open,
    required this.onToggle,
    required this.currentController,
    required this.newController,
    required this.onChanged,
  });

  final bool open;
  final VoidCallback onToggle;
  final TextEditingController currentController;
  final TextEditingController newController;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final score = PasswordStrength.score(newController.text);
    final typed = newController.text.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: a.of(AuroraSizes.sectionDot),
                    height: a.of(AuroraSizes.sectionDot),
                    decoration: const BoxDecoration(
                      color: AuroraColors.cobalt,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: Text(
                        SettingsCopy.passwordLabel,
                        style: AuroraType.sectionTitle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Flexible(
              child: GhostButton(
                label: open
                    ? SettingsCopy.passwordCancel
                    : SettingsCopy.passwordChange,
                onPressed: onToggle,
              ),
            ),
          ],
        ),
        if (open) ...[
          SizedBox(height: a.of(AuroraSpacing.space5)),
          ProfilePasswordField(
            label: SettingsCopy.currentPassword,
            controller: currentController,
            onChanged: onChanged,
            autofillHint: AutofillHints.password,
          ),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          ProfilePasswordField(
            label: SettingsCopy.newPassword,
            controller: newController,
            onChanged: onChanged,
            helper: typed
                ? PasswordStrength.label(score)
                : SettingsCopy.passwordHelp,
            autofillHint: AutofillHints.newPassword,
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          ProfileStrengthBar(score: score),
        ],
      ],
    );
  }
}
