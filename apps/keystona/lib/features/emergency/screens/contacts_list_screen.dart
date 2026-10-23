import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/error_view.dart';
import '../../../services/providers/service_providers.dart';
import '../contacts_copy.dart';
import '../models/emergency_contact.dart';
import '../presenters/contact_actions.dart';
import '../presenters/contact_limits.dart';
import '../presenters/contact_list_view.dart';
import '../presenters/contact_routes.dart';
import '../providers/contacts_list_provider.dart';
import '../providers/online_status_provider.dart';
import '../widgets/contact_add_pill.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/contact_gutter.dart';
import '../widgets/contact_top_bar.dart';
import '../widgets/contacts_empty_state.dart';
import '../widgets/contacts_filter_row.dart';
import '../widgets/contacts_header.dart';
import '../widgets/contacts_list_skeleton.dart';
import '../widgets/contacts_no_match.dart';
import '../widgets/contacts_search_field.dart';
import '../widgets/contacts_sections.dart';
import '../widgets/contacts_usage_meter.dart';

/// "Who to call": every contact, pinned first, with search and trade filters.
class ContactsListScreen extends ConsumerStatefulWidget {
  const ContactsListScreen({super.key});

  @override
  ConsumerState<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends ConsumerState<ContactsListScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  ContactFilter _filter = ContactFilter.all;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(AuroraDurations.searchDebounce, () {
      if (mounted) setState(() => _query = value);
    });
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.emergency);
    }
  }

  Future<void> _add(List<EmergencyContact> all) async {
    final online = ref.read(onlineStatusProvider);
    if (!ContactActions.requireOnline(context, online: online)) return;
    final premium = ref.read(isPremiumProvider);
    if (!ContactLimits.canAdd(count: all.length, premium: premium)) {
      await ContactActions.showContactLimit(context);
      return;
    }
    await showAddContactSheet(context);
  }

  @override
  Widget build(BuildContext context) {
    // Watched so the provider lives (and has read connectivity) before a write
    // handler reads it; a bare read would always see the optimistic default.
    ref.watch(onlineStatusProvider);
    final contacts = ref.watch(contactsListProvider);
    final all = contacts.value ?? const <EmergencyContact>[];
    final a = context.aurora;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: RefreshIndicator(
          color: AuroraColors.coral,
          onRefresh: () => ref.read(contactsListProvider.notifier).refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: a.of(AuroraSpacing.screenPadTop),
                        bottom: a.of(AuroraContactSizes.bottomPad),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ContactGutter(
                            child: ContactTopBar(
                              backLabel: ContactsCopy.backToEmergency,
                              onBack: _back,
                              trailing: ContactAddPill(
                                label: ContactsCopy.add,
                                onTap: () => _add(all),
                              ),
                            ),
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space3)),
                          const ContactGutter(child: ContactsHeader()),
                          SizedBox(height: a.of(AuroraSpacing.space7)),
                          ..._content(contacts, all),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    AsyncValue<List<EmergencyContact>> contacts,
    List<EmergencyContact> all,
  ) {
    final gap = SizedBox(
      height: context.aurora.of(AuroraContactSizes.sectionGap),
    );
    if (contacts.hasError && !contacts.hasValue) {
      return [
        ErrorView(
          message: ContactsCopy.loadError,
          onRetry: () => ref.read(contactsListProvider.notifier).refresh(),
        ),
      ];
    }
    if (!contacts.hasValue) {
      return const [ContactGutter(child: ContactsListSkeleton())];
    }
    if (all.isEmpty) {
      return [ContactsEmptyState(onAdd: () => _add(all))];
    }
    final view = ContactListView.build(all, filter: _filter, query: _query);
    final premium = ref.watch(isPremiumProvider);
    return [
      ContactGutter(
        child: ContactsSearchField(controller: _search, onChanged: _onQuery),
      ),
      gap,
      ContactsFilterRow(
        selected: _filter,
        total: all.length,
        onSelect: (f) => setState(() => _filter = f),
      ),
      gap,
      if (view.isEmpty)
        ContactsNoMatch(onAdd: () => _add(all))
      else
        ContactsSections(
          pinned: view.pinned,
          rest: view.rest,
          onOpen: (c) => context.push(ContactRoutes.detail(c.id)),
          onCall: (c) => ContactActions.dial(
            context,
            c,
            ref.read(contactsListProvider.notifier),
          ),
        ),
      if (!premium) ...[
        gap,
        ContactGutter(
          child: ContactsUsageMeter(
            count: all.length,
            limit: ContactLimits.freeContacts,
          ),
        ),
      ],
    ];
  }
}
