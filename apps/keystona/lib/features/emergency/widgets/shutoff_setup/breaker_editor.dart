import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../home_profile/widgets/shared/dashed_action_button.dart';
import '../../models/breaker_entry.dart';
import '../../shutoff_copy.dart';
import '../emergency_icons.dart';

/// Edits the panel's breaker map: a number, what it runs, its amps and the
/// area it belongs to (the chips the map filters by). Entries are typed in;
/// there is no photo reading.
class BreakerEditor extends StatefulWidget {
  const BreakerEditor({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final List<BreakerEntry> initial;
  final ValueChanged<List<BreakerEntry>> onChanged;

  @override
  State<BreakerEditor> createState() => _BreakerEditorState();
}

class _Draft {
  _Draft(BreakerEntry entry)
      : number = TextEditingController(text: entry.number),
        label = TextEditingController(text: entry.label),
        amps = TextEditingController(text: entry.amps?.toString() ?? ''),
        area = entry.area;

  final TextEditingController number;
  final TextEditingController label;
  final TextEditingController amps;
  String? area;

  BreakerEntry get entry => BreakerEntry(
        number: number.text.trim(),
        label: label.text.trim(),
        amps: int.tryParse(amps.text.trim()),
        area: area,
      );

  void dispose() {
    number.dispose();
    label.dispose();
    amps.dispose();
  }
}

class _BreakerEditorState extends State<BreakerEditor> {
  late final List<_Draft> _drafts = [
    for (final e in widget.initial) _Draft(e),
  ];

  @override
  void dispose() {
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _emit() =>
      widget.onChanged([for (final d in _drafts) d.entry]);

  void _add() {
    setState(() => _drafts.add(_Draft(const BreakerEntry(number: ''))));
    _emit();
  }

  void _remove(_Draft draft) {
    setState(() => _drafts.remove(draft));
    draft.dispose();
    _emit();
  }

  void _pickArea(_Draft draft, String area) {
    setState(() => draft.area = draft.area == area ? null : area);
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraFieldLabel(label: ShutoffCopy.breakers, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        for (final draft in _drafts) ...[
          _BreakerCard(
            key: ObjectKey(draft),
            draft: draft,
            onChanged: _emit,
            onArea: (area) => _pickArea(draft, area),
            onRemove: () => _remove(draft),
          ),
          SizedBox(height: a.of(AuroraSpacing.space3)),
        ],
        DashedActionButton(
          icon: EmergencyIcons.add,
          label: ShutoffCopy.addBreaker,
          onTap: _add,
        ),
      ],
    );
  }
}

class _BreakerCard extends StatelessWidget {
  const _BreakerCard({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onArea,
    required this.onRemove,
  });

  final _Draft draft;
  final VoidCallback onChanged;
  final ValueChanged<String> onArea;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Padding(
        padding: a.all(AuroraSpacing.space6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AuroraTextField(
                    label: ShutoffCopy.breakerNumber,
                    controller: draft.number,
                    onChanged: (_) => onChanged(),
                  ),
                ),
                SizedBox(width: a.of(AuroraSpacing.space3)),
                Expanded(
                  child: AuroraTextField(
                    label: ShutoffCopy.breakerAmps,
                    controller: draft.amps,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => onChanged(),
                  ),
                ),
              ],
            ),
            SizedBox(height: a.of(AuroraSpacing.space5)),
            AuroraTextField(
              label: ShutoffCopy.breakerLabel,
              controller: draft.label,
              hintText: ShutoffCopy.breakerLabelPlaceholder,
              onChanged: (_) => onChanged(),
            ),
            SizedBox(height: a.of(AuroraSpacing.space5)),
            AuroraFieldLabel(label: ShutoffCopy.breakerArea, isRequired: false),
            SizedBox(height: a.of(AuroraSpacing.space2)),
            Wrap(
              spacing: a.of(AuroraSpacing.space2),
              runSpacing: a.of(AuroraSpacing.space2),
              children: [
                for (final area in BreakerAreas.all)
                  FilterPill(
                    label: area,
                    selected: draft.area == area,
                    onTap: () => onArea(area),
                  ),
              ],
            ),
            SizedBox(height: a.of(AuroraSpacing.space3)),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AuroraPressable(
                onTap: onRemove,
                semanticLabel: ShutoffCopy.removeBreaker,
                enforceTouchTarget: true,
                child: Text(
                  ShutoffCopy.removeBreaker,
                  style: AuroraType.buttonSm.copyWith(
                    color: AuroraColors.coralDeep,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
