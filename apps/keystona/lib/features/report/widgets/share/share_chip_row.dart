import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';

/// A wrapping row of single-choice pills (what they see, link stops working).
class ShareChipRow<T> extends StatelessWidget {
  const ShareChipRow({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Wrap(
      spacing: a.of(AuroraSpacing.space2),
      runSpacing: a.of(AuroraSpacing.space2),
      children: [
        for (final (v, label) in options)
          FilterPill(
            label: label,
            selected: v == value,
            onTap: () => onChanged(v),
          ),
      ],
    );
  }
}
