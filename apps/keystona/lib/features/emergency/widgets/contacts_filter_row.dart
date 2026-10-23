import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../presenters/contact_list_view.dart';

/// Scrolling filter chips: All (with the count), Pinned, and the trades.
class ContactsFilterRow extends StatelessWidget {
  const ContactsFilterRow({
    super.key,
    required this.selected,
    required this.total,
    required this.onSelect,
  });

  final ContactFilter selected;
  final int total;
  final ValueChanged<ContactFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.screenPadH)),
      child: Row(
        children: [
          for (final filter in ContactFilter.values) ...[
            FilterPill(
              label: filter.label,
              count: filter == ContactFilter.all ? total : null,
              selected: filter == selected,
              onTap: () => onSelect(filter),
            ),
            if (filter != ContactFilter.values.last)
              SizedBox(width: a.of(AuroraSpacing.space2)),
          ],
        ],
      ),
    );
  }
}
