import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';

/// A hidden-text field in the Aurora look (the shared text field has no
/// obscure option). Owns its focus node; the caller owns [controller].
class ProfilePasswordField extends StatefulWidget {
  const ProfilePasswordField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.helper,
    this.autofillHint,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? helper;
  final String? autofillHint;

  @override
  State<ProfilePasswordField> createState() => _ProfilePasswordFieldState();
}

class _ProfilePasswordFieldState extends State<ProfilePasswordField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final hint = widget.autofillHint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuroraFieldLabel(label: widget.label, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        AuroraFieldBox(
          active: _focus.hasFocus,
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            autofillHints: hint == null ? null : [hint],
            onChanged: widget.onChanged,
            style: AuroraType.input,
            cursorColor: AuroraColors.cobalt,
            decoration: const InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        if (widget.helper != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space2)),
          AuroraFieldHelper(text: widget.helper!),
        ],
      ],
    );
  }
}
