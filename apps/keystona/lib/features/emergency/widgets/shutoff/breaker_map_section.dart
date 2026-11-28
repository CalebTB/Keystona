import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../models/breaker_entry.dart';
import '../../presenters/breaker_filter.dart';
import '../../shutoff_copy.dart';
import 'breaker_cell.dart';

/// "JUST ONE ROOM · FIND A BREAKER": area chips over a numbered grid of the
/// panel's breakers under a MAIN bar. Picking an area lights the matches.
class BreakerMapSection extends StatefulWidget {
  const BreakerMapSection({super.key, required this.breakers, this.mainAmps});

  final List<BreakerEntry> breakers;
  final int? mainAmps;

  @override
  State<BreakerMapSection> createState() => _BreakerMapSectionState();
}

class _BreakerMapSectionState extends State<BreakerMapSection> {
  String? _area;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final filter = BreakerFilter(widget.breakers, area: _area);
    final hasBreakers = widget.breakers.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonoSectionLabel(
          ShutoffCopy.breakerMapLabel,
          trailing: hasBreakers ? ShutoffCopy.breakerCount(filter.shown) : null,
        ),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        if (!hasBreakers)
          Text(ShutoffCopy.noBreakers, style: AuroraType.helper)
        else ...[
          _AreaChips(
            selected: _area,
            onSelect: (area) => setState(() => _area = area),
          ),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          _Panel(filter: filter, mainAmps: widget.mainAmps),
          SizedBox(height: a.of(AuroraSpacing.space4)),
          Text(ShutoffCopy.breakerFootnote, style: AuroraType.helper),
        ],
      ],
    );
  }
}

class _AreaChips extends StatelessWidget {
  const _AreaChips({required this.selected, required this.onSelect});

  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterPill(
            label: ShutoffCopy.allAreas,
            selected: selected == null,
            onTap: () => onSelect(null),
          ),
          for (final area in BreakerAreas.all) ...[
            SizedBox(width: a.of(AuroraSpacing.space2)),
            FilterPill(
              label: area,
              selected: selected == area,
              onTap: () => onSelect(area),
            ),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.filter, required this.mainAmps});

  final BreakerFilter filter;
  final int? mainAmps;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = a.of(AuroraSpacing.space2);
    final breakers = filter.breakers;
    const columns = AuroraEmergencySizes.breakerColumns;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.ink,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: Padding(
        padding: a.all(AuroraSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MainBar(amps: mainAmps),
            SizedBox(height: gap),
            for (var i = 0; i < breakers.length; i += columns) ...[
              if (i > 0) SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      if (c > 0) SizedBox(width: gap),
                      Expanded(
                        child: i + c < breakers.length
                            ? BreakerCell(
                                entry: breakers[i + c],
                                highlighted: filter.matches(breakers[i + c]),
                                dimmed:
                                    filter.area != null &&
                                    !filter.matches(breakers[i + c]),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MainBar extends StatelessWidget {
  const _MainBar({required this.amps});

  final int? amps;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final meta = amps == null
        ? ShutoffCopy.wholeHouse
        : '$amps A · ${ShutoffCopy.wholeHouse}';
    return Container(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space5,
        vertical: AuroraSpacing.space4,
      ),
      decoration: const BoxDecoration(
        color: AuroraColors.ink,
        borderRadius: AuroraRadius.tile,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(ShutoffCopy.mainLabel, style: AuroraEmergencyType.mainBreaker),
          SizedBox(width: a.of(AuroraSpacing.space3)),
          Flexible(
            child: Text(
              meta,
              textAlign: TextAlign.end,
              style: AuroraEmergencyType.mainBreakerMeta,
            ),
          ),
        ],
      ),
    );
  }
}
