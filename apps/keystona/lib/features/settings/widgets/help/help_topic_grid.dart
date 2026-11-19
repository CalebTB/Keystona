import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../help_content.dart';
import '../../settings_copy.dart';
import 'help_topic_tile.dart';

/// The 2 x 2 topic tiles. Tapping the selected one clears the filter.
class HelpTopicGrid extends StatelessWidget {
  const HelpTopicGrid({
    super.key,
    required this.selected,
    required this.onPick,
  });

  final HelpTopic? selected;
  final ValueChanged<HelpTopic> onPick;

  Widget _tile(HelpTopic topic) => Expanded(
    child: HelpTopicTile(
      name: topic.label,
      count: SettingsHubCopy.articles(HelpContent.count(topic)),
      selected: selected == topic,
      onTap: () => onPick(topic),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = a.of(AuroraSpacing.space3);
    final topics = HelpTopic.values;
    return Column(
      children: [
        for (var i = 0; i < topics.length; i += 2) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _tile(topics[i]),
                SizedBox(width: gap),
                if (i + 1 < topics.length) _tile(topics[i + 1]) else const Spacer(),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
