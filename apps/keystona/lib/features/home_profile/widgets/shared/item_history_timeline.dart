import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_shared.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_row_transition.dart';
import 'item_timeline_row.dart';

/// The HISTORY card: a vertical rail of dated entries, newest first, with the
/// title, who did it and what it cost. Put the dashed "Log a repair or
/// service" button (`DashedActionButton`) under it.
///
/// With [onEntryTap], rows that carry an `entryId` (real service-log entries)
/// are tappable and call it with that id; derived rows never are.
class ItemHistoryTimeline extends StatefulWidget {
  const ItemHistoryTimeline({
    super.key,
    required this.rows,
    this.onEntryTap,
    this.loaded = true,
  });

  final List<ItemTimelineRow> rows;
  final ValueChanged<String>? onEntryTap;

  /// False while the service log is still loading: the entries that arrive
  /// with it are the baseline and do not animate.
  final bool loaded;

  @override
  State<ItemHistoryTimeline> createState() => _ItemHistoryTimelineState();
}

/// An entry that arrives while the screen is open (a service just logged)
/// grows in at its place and flashes lime once (B4); the rest are at rest.
class _ItemHistoryTimelineState extends State<ItemHistoryTimeline> {
  final Set<String> _known = <String>{};
  final Set<String> _fresh = <String>{};
  late bool _baselined;

  @override
  void initState() {
    super.initState();
    _baselined = widget.loaded;
    _known.addAll(_ids(widget.rows));
  }

  static Iterable<String> _ids(List<ItemTimelineRow> rows) =>
      rows.map((r) => r.entryId).whereType<String>();

  @override
  void didUpdateWidget(ItemHistoryTimeline old) {
    super.didUpdateWidget(old);
    final wasBaselined = _baselined;
    if (widget.loaded) _baselined = true;
    for (final id in _ids(widget.rows)) {
      if (_known.add(id) && wasBaselined) _fresh.add(id);
    }
  }

  VoidCallback? _tapFor(ItemTimelineRow row) {
    final id = row.entryId;
    final handler = widget.onEntryTap;
    if (id == null || handler == null) return null;
    return () => handler(id);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final rows = widget.rows;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Padding(
        padding: a.symmetric(
          horizontal: AuroraSpacing.space6,
          vertical: AuroraSpacing.space7,
        ),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++)
              AuroraRowEnterOnce(
                key: ValueKey(rows[i].entryId ?? 'derived-${rows[i].title}'),
                active: _fresh.contains(rows[i].entryId),
                child: _Entry(
                  row: rows[i],
                  last: i == rows.length - 1,
                  onTap: _tapFor(rows[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.row, required this.last, this.onTap});

  final ItemTimelineRow row;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final dot = a.of(AuroraHomeSizes.timelineDot);
    final entry = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: dot,
            child: Column(
              children: [
                Container(
                  width: dot,
                  height: dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: row.hollow ? AuroraColors.paper : AuroraColors.ink,
                    border: Border.all(
                      color: AuroraColors.ink,
                      width: AuroraBorders.emphasis,
                    ),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: SizedBox(
                      width: AuroraHomeSizes.timelineRail,
                      child: const ColoredBox(
                        color: AuroraColors.inkInputBorder,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space6)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: last ? 0 : a.of(AuroraSpacing.space8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.dateLabel.toUpperCase(),
                          style: AuroraType.label,
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space1)),
                        Text(row.title, style: AuroraHomeType.entryTitle),
                        if (row.subtitle != null) ...[
                          SizedBox(height: a.of(AuroraSpacing.space1)),
                          Text(
                            row.subtitle!,
                            style: AuroraType.bodySm.copyWith(
                              color: AuroraColors.inkSubtle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (row.costLabel != null) ...[
                    SizedBox(width: a.of(AuroraSpacing.space3)),
                    Text(row.costLabel!, style: AuroraHomeType.entryTitle),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return entry;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: row.title,
      child: entry,
    );
  }
}
