import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../help_content.dart';
import '../providers/settings_actions.dart';
import '../settings_copy.dart';
import '../widgets/help/help_contact_card.dart';
import '../widgets/help/help_faq_list.dart';
import '../widgets/help/help_links_row.dart';
import '../widgets/help/help_search_field.dart';
import '../widgets/help/help_topic_grid.dart';
import '../widgets/hub/settings_page.dart';
import '../widgets/hub/settings_page_header.dart';
import '../widgets/hub/settings_top_bar.dart';

/// Help (kit: SettingsHelp): search, topic filter, six accordions and the
/// email card. Route: `/settings/help`.
class SettingsHelpScreen extends ConsumerStatefulWidget {
  const SettingsHelpScreen({super.key});

  @override
  ConsumerState<SettingsHelpScreen> createState() => _SettingsHelpScreenState();
}

class _SettingsHelpScreenState extends ConsumerState<SettingsHelpScreen> {
  final TextEditingController _search = TextEditingController();
  HelpTopic? _topic;
  String _query = '';

  /// Questions the user toggled; absent = the default (first one open).
  final Map<String, bool> _toggled = {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.settings);
    }
  }

  bool _isOpen(HelpFaq faq) =>
      _toggled[faq.question] ?? identical(faq, HelpContent.faqs.first);

  void _toggle(HelpFaq faq) =>
      setState(() => _toggled[faq.question] = !_isOpen(faq));

  Future<void> _email() async {
    final opened = await ref.read(mailAppLauncherProvider)();
    if (!opened && mounted) {
      SnackbarService.showInfo(context, SettingsHubCopy.noMailApp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final faqs = HelpContent.filter(topic: _topic, query: _query);
    return SettingsPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsTopBar(onBack: _back),
          const SettingsPageHeader(
            eyebrow: SettingsCopy.eyebrow,
            title: SettingsCopy.helpTitle,
          ),
          gap,
          HelpSearchField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
          ),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          HelpTopicGrid(
            selected: _topic,
            onPick: (t) => setState(() => _topic = _topic == t ? null : t),
          ),
          gap,
          HelpFaqList(
            title: HelpContent.title(topic: _topic, query: _query),
            faqs: faqs,
            isOpen: _isOpen,
            onToggle: _toggle,
          ),
          gap,
          HelpContactCard(onTap: _email),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          HelpLinksRow(
            onTerms: () => openExternal(AuthLegalLinks.terms),
            onPrivacy: () => openExternal(AuthLegalLinks.privacy),
            onWhatsNew: () {},
          ),
        ],
      ),
    );
  }
}
