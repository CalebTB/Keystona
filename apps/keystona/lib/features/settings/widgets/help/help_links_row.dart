import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../settings_copy.dart';

/// "Terms  Privacy  What's new". A link whose page is not published yet
/// (null callback) is drawn but does nothing.
class HelpLinksRow extends StatelessWidget {
  const HelpLinksRow({
    super.key,
    required this.onTerms,
    required this.onPrivacy,
    required this.onWhatsNew,
  });

  final VoidCallback onTerms;
  final VoidCallback onPrivacy;
  final VoidCallback onWhatsNew;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    Widget link(String label, VoidCallback onTap) => AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: Text(label, style: AuroraSettingsBType.link),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: a.of(AuroraSpacing.space8),
      children: [
        link(SettingsHubCopy.terms, onTerms),
        link(SettingsHubCopy.privacy, onPrivacy),
        link(SettingsHubCopy.whatsNew, onWhatsNew),
      ],
    );
  }
}
