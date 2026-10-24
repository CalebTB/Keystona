import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../home_profile/providers/appliances_provider.dart';
import '../../home_profile/providers/systems_provider.dart';
import '../projects_copy.dart';

/// What the project is linked to: a system or an appliance of the home.
class ProjectLinkChoice {
  const ProjectLinkChoice({
    this.systemId,
    this.applianceId,
    this.label,
    this.isRemove = false,
  });

  /// "Remove link".
  const ProjectLinkChoice.remove()
      : systemId = null,
        applianceId = null,
        label = ProjectsCopy.linkRemove,
        isRemove = true;

  final String? systemId;
  final String? applianceId;
  final String? label;
  final bool isRemove;
}

/// A sheet listing the home's systems and appliances to link a project to.
/// Resolves to the choice, [ProjectLinkChoice.remove] to drop the link, or
/// null when dismissed.
class ProjectLinkSheet extends ConsumerWidget {
  const ProjectLinkSheet({super.key, this.hasLink = false});

  final bool hasLink;

  static Future<ProjectLinkChoice?> show(
    BuildContext context, {
    bool hasLink = false,
  }) =>
      AuroraSheet.showAuto<ProjectLinkChoice>(
        context,
        title: ProjectsCopy.linkSheetTitle,
        child: ProjectLinkSheet(hasLink: hasLink),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final systems = ref.watch(systemsProvider).value ?? const [];
    final appliances = ref.watch(appliancesProvider).value ?? const [];
    final choices = <ProjectLinkChoice>[
      for (final s in systems) ProjectLinkChoice(systemId: s.id, label: s.name),
      for (final x in appliances)
        ProjectLinkChoice(applianceId: x.id, label: x.name),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (choices.isEmpty)
          Padding(
            padding: a.all(AuroraSpacing.space5),
            child: Text(
              ProjectsCopy.linkNone,
              textAlign: TextAlign.center,
              style: AuroraProjectType.bodyMuted,
            ),
          ),
        for (final c in choices) _Row(choice: c),
        if (hasLink) ...[
          const Divider(
            height: AuroraBorders.hairline,
            thickness: AuroraBorders.hairline,
            color: AuroraColors.inkBorder,
          ),
          _Row(
            choice: const ProjectLinkChoice.remove(),
            destructive: true,
          ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.choice, this.destructive = false});

  final ProjectLinkChoice choice;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: () => Navigator.of(context).pop(choice),
      semanticLabel: choice.label,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraProjectSizes.sheetRowMin),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            choice.label ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AuroraType.button.copyWith(
              color: destructive ? AuroraColors.coralDeep : AuroraColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
