import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// A labelled row of mutually exclusive choices: the chosen one is ink with
/// paper text, the others outlined. [compact] uses the smaller type of a
/// three-way choice.
class SegmentedChoice extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.helper,
    this.compact = false,
  });

  final String label;

  /// (stored value, shown label) pairs.
  final List<(String, String)> options;
  final String? value;
  final ValueChanged<String> onChanged;
  final String? helper;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final style = compact
        ? AuroraEmergencyType.segmentSm
        : AuroraEmergencyType.segment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuroraFieldLabel(label: label, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0) SizedBox(width: a.of(AuroraSpacing.space3)),
                Expanded(
                  child: _Segment(
                    label: options[i].$2,
                    selected: options[i].$1 == value,
                    style: style,
                    onTap: () => onChanged(options[i].$1),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (helper != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space2)),
          AuroraFieldHelper(text: helper!),
        ],
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.style,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.buttonHeight),
        ),
        padding: a.symmetric(
          horizontal: AuroraSpacing.space2,
          vertical: AuroraSpacing.space3,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AuroraColors.ink : AuroraColors.paper,
          borderRadius: AuroraRadius.md,
          border: Border.all(
            color: selected ? AuroraColors.ink : AuroraColors.inkInputBorder,
            width: selected ? AuroraBorders.emphasis : AuroraBorders.regular,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: style.copyWith(
            color: selected ? AuroraColors.paper : AuroraColors.inkBody,
          ),
        ),
      ),
    );
  }
}
