import '../subscription/models/free_limits.dart';
import 'settings_copy.dart';

/// The four Help topics, in the order the kit draws them.
enum HelpTopic {
  start(SettingsHubCopy.topicStart),
  docs(SettingsHubCopy.topicDocs),
  emergency(SettingsHubCopy.topicEmergency),
  plan(SettingsHubCopy.topicPlan);

  const HelpTopic(this.label);
  final String label;
}

/// One question and its answer.
class HelpFaq {
  const HelpFaq(this.topic, this.question, this.answer);

  final HelpTopic topic;
  final String question;
  final String answer;
}

/// Help content (kit: SettingsHelp script). The document limit reads
/// [FreeLimits.documents] (the kit draws 50; Caleb decided 25).
abstract final class HelpContent {
  static final List<HelpFaq> faqs = [
    const HelpFaq(
      HelpTopic.start,
      'Where do I start with a house I just bought?',
      'Add your systems first — HVAC, water heater, roof. Each one brings its '
      'own maintenance reminders, so your task list fills itself in.',
    ),
    const HelpFaq(
      HelpTopic.start,
      'Does Scan work on any label?',
      'Most appliance and furnace labels, yes. Point at the sticker with the '
      'model and serial number; anything we can’t read stays blank for you to '
      'fill in.',
    ),
    HelpFaq(
      HelpTopic.docs,
      'How many documents can I keep for free?',
      '${FreeLimits.documents} on the Free plan. Premium removes the limit. '
      'Nothing gets deleted if you go over — you just can’t add more until you '
      'upgrade or remove some.',
    ),
    const HelpFaq(
      HelpTopic.docs,
      'Is my stuff private?',
      'Yes. Documents are encrypted and only you and the people you invite '
      'can see them. We never sell or share your data.',
    ),
    const HelpFaq(
      HelpTopic.emergency,
      'Does Emergency work without internet?',
      'Yes. Shutoffs, contacts and insurance are saved on your phone, so they '
      'open even with no signal.',
    ),
    const HelpFaq(
      HelpTopic.plan,
      'What happens when my free trial ends?',
      'You’re charged on day 30 unless you cancel in the App Store first. We '
      'remind you on day 27. If you cancel, everything you added stays.',
    ),
  ];

  /// Articles under [topic].
  static int count(HelpTopic topic) =>
      faqs.where((f) => f.topic == topic).length;

  /// The questions to show for [topic] (null = all) and [query] (matches the
  /// question and the answer, case-insensitive).
  static List<HelpFaq> filter({HelpTopic? topic, String query = ''}) {
    final q = query.trim().toLowerCase();
    return [
      for (final f in faqs)
        if ((topic == null || f.topic == topic) &&
            (q.isEmpty || '${f.question} ${f.answer}'.toLowerCase().contains(q)))
          f,
    ];
  }

  /// The section title: topic name when filtered, RESULTS when searching.
  static String title({HelpTopic? topic, String query = ''}) {
    if (topic != null) return topic.label.toUpperCase();
    if (query.trim().isNotEmpty) return SettingsCopy.helpResults;
    return SettingsCopy.helpCommon;
  }
}
