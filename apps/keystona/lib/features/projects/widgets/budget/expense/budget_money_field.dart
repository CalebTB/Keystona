import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_field_chrome.dart';

/// A labeled money field with a leading "$" (Aurora's text field has no
/// prefix slot). Accepts digits and a decimal point.
class BudgetMoneyField extends StatefulWidget {
  const BudgetMoneyField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.helperText,
    this.hintText = '0.00',
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? helperText;
  final String hintText;

  @override
  State<BudgetMoneyField> createState() => _BudgetMoneyFieldState();
}

class _BudgetMoneyFieldState extends State<BudgetMoneyField> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = _focus.hasFocus);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuroraFieldLabel(label: widget.label, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        AuroraFieldBox(
          active: _focused,
          padding: a.symmetric(horizontal: AuroraSpacing.space6),
          child: Row(
            children: [
              Text(
                r'$',
                style: AuroraType.input.copyWith(
                  color: AuroraColors.inkPlaceholder,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: widget.onChanged,
                  style: AuroraType.input,
                  cursorColor: AuroraColors.cobalt,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: widget.hintText,
                    hintStyle: AuroraType.input.copyWith(
                      color: AuroraColors.inkPlaceholder,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.helperText != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space2)),
          AuroraFieldHelper(text: widget.helperText!),
        ],
      ],
    );
  }
}
