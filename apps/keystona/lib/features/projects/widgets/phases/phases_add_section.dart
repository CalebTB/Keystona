import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';
import 'phase_dashed_border.dart';

/// "Add a phase": a dashed field with an Add pill once something is typed,
/// the common phases of this kind of project, and the one-line footer.
class PhasesAddSection extends StatefulWidget {
  const PhasesAddSection({
    super.key,
    required this.suggestions,
    required this.suggestionsLabel,
    required this.onAdd,
  });

  /// Names offered as one-tap chips (already filtered against the list).
  final List<String> suggestions;
  final String suggestionsLabel;

  /// Adds a phase called this (trimmed, never empty).
  final ValueChanged<String> onAdd;

  /// The kit caps a phase name at 60 characters.
  static const int maxNameLength = 60;

  @override
  State<PhasesAddSection> createState() => _PhasesAddSectionState();
}

class _PhasesAddSectionState extends State<PhasesAddSection> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _controller.clear();
    widget.onAdd(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final hasText = _controller.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: PhaseDashedBorder(
                color: AuroraColors.inkInputBorder,
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: a.minControl(AuroraSizes.inputHeight),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space6)),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add,
                        size: a.of(AuroraPhaseSizes.addIcon),
                        color: AuroraColors.inkSecondary,
                      ),
                      SizedBox(width: a.of(AuroraSpacing.space3)),
                      Expanded(
                        child: Semantics(
                          label: PhasesCopy.addFieldLabel,
                          textField: true,
                          child: TextField(
                          controller: _controller,
                          maxLength: PhasesAddSection.maxNameLength,
                          textInputAction: TextInputAction.done,
                          onSubmitted: _submit,
                          style: AuroraType.input,
                          decoration: InputDecoration(
                            hintText: PhasesCopy.addHint,
                            hintStyle: AuroraType.input.copyWith(
                              color: AuroraColors.inkPlaceholder,
                            ),
                            counterText: '',
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: a.of(AuroraSpacing.space5),
                            ),
                          ),
                        ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasText) ...[
              SizedBox(width: a.of(AuroraSpacing.space3)),
              PrimaryButton(
                label: PhasesCopy.add,
                onPressed: () => _submit(_controller.text),
              ),
            ],
          ],
        ),
        if (widget.suggestions.isNotEmpty) ...[
          SizedBox(height: a.of(AuroraSpacing.space5)),
          Text(widget.suggestionsLabel, style: AuroraType.meta),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Wrap(
            spacing: a.of(AuroraSpacing.space3),
            runSpacing: a.of(AuroraSpacing.space1),
            children: [
              for (final name in widget.suggestions)
                _SuggestionChip(label: name, onTap: () => _submit(name)),
            ],
          ),
        ],
        SizedBox(height: a.of(AuroraSpacing.space5)),
        Text(PhasesCopy.addFooter, style: AuroraType.helper),
      ],
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: Container(
        constraints: BoxConstraints(minHeight: a.of(AuroraSizes.chipHeight)),
        padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space5)),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(
            color: AuroraColors.inkInputBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add,
              size: a.of(AuroraIconSizes.xs),
              color: AuroraColors.cobalt,
            ),
            SizedBox(width: a.of(AuroraSpacing.space2)),
            Flexible(child: Text(label, style: AuroraType.chip)),
          ],
        ),
      ),
    );
  }
}
