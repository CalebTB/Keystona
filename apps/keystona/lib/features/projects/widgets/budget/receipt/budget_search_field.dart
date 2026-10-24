import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_sizes.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_field_chrome.dart';

/// Search box with a magnifier: a bordered field with no label.
class BudgetSearchField extends StatefulWidget {
  const BudgetSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<BudgetSearchField> createState() => _BudgetSearchFieldState();
}

class _BudgetSearchFieldState extends State<BudgetSearchField> {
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
    return AuroraFieldBox(
      active: _focused,
      padding: a.symmetric(horizontal: AuroraSpacing.space6),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.search,
            size: a.of(AuroraIconSizes.md),
            color: AuroraColors.inkSubtle,
          ),
          SizedBox(width: a.of(AuroraSpacing.space4)),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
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
                hintText: widget.hint,
                hintMaxLines: 2,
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
