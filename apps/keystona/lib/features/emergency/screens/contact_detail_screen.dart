import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/error_view.dart';
import '../../../services/providers/service_providers.dart';
import '../contacts_copy.dart';
import '../models/emergency_contact.dart';
import '../presenters/contact_actions.dart';
import '../presenters/contact_list_view.dart';
import '../presenters/contact_presenter.dart';
import '../providers/contacts_list_provider.dart';
import '../providers/online_status_provider.dart';
import '../widgets/contact_action_row.dart';
import '../widgets/contact_detail_header.dart';
import '../widgets/contact_detail_skeleton.dart';
import '../widgets/contact_form_sheet.dart';
import '../widgets/contact_gutter.dart';
import '../widgets/contact_notes_card.dart';
import '../widgets/contact_numbers_card.dart';
import '../widgets/contact_section_label.dart';
import '../widgets/contact_text_action.dart';
import '../widgets/contact_top_bar.dart';

/// One contact: call / text / pin, numbers, notes, remove. Shared with
/// Projects (contractors are contacts).
///
/// Not drawn here for lack of data: WORK AT YOUR HOME and SHOWS UP ON (no
/// repository read links a contact to projects, tasks or shutoffs yet).
class ContactDetailScreen extends ConsumerStatefulWidget {
  const ContactDetailScreen({super.key, required this.contactId});

  final String contactId;

  @override
  ConsumerState<ContactDetailScreen> createState() =>
      _ContactDetailScreenState();
}

class _ContactDetailScreenState extends ConsumerState<ContactDetailScreen> {
  /// True from a confirmed remove until the screen pops, so the "not found"
  /// state never flashes.
  bool _leaving = false;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.emergencyContacts);
    }
  }

  Future<void> _edit(EmergencyContact contact) async {
    final online = ref.read(onlineStatusProvider);
    if (!ContactActions.requireOnline(context, online: online)) return;
    await showAddContactSheet(context, existing: contact);
  }

  Future<void> _remove(EmergencyContact contact) async {
    final notifier = ref.read(contactsListProvider.notifier);
    final online = ref.read(onlineStatusProvider);
    final removed = await ContactActions.confirmRemove(
      context,
      contact: contact,
      online: online,
      notifier: notifier,
      onConfirmed: () => setState(() => _leaving = true),
    );
    if (!mounted) return;
    if (removed) {
      _back();
    } else {
      setState(() => _leaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watched so the provider lives (and has read connectivity) before a write
    // handler reads it; a bare read would always see the optimistic default.
    ref.watch(onlineStatusProvider);
    final contacts = ref.watch(contactsListProvider);
    final all = contacts.value ?? const <EmergencyContact>[];
    final contact = findContact(all, widget.contactId);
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
                              backLabel: ContactsCopy.backToContacts,
                              onBack: _back,
                              trailing: contact == null
                                  ? null
                                  : ContactTextAction(
                                      label: ContactsCopy.edit,
                                      onTap: () => _edit(contact),
                                    ),
                            ),
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space3)),
                          ..._body(contacts, contact, all),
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

  List<Widget> _body(
    AsyncValue<List<EmergencyContact>> contacts,
    EmergencyContact? contact,
    List<EmergencyContact> all,
  ) {
    if (_leaving) return const [];
    if (contacts.hasError && !contacts.hasValue) {
      return [
        ErrorView(
          message: ContactsCopy.loadError,
          onRetry: () => ref.read(contactsListProvider.notifier).refresh(),
        ),
      ];
    }
    if (!contacts.hasValue) {
      return const [ContactGutter(child: ContactDetailSkeleton())];
    }
    if (contact == null) {
      return const [
        ErrorView(
          title: ContactsCopy.notFoundTitle,
          message: ContactsCopy.notFoundBody,
        ),
      ];
    }
    return [
      ContactGutter(
        child: _ContactBody(
          contact: contact,
          onCall: () => ContactActions.dial(
            context,
            contact,
            ref.read(contactsListProvider.notifier),
          ),
          onText: () => ContactActions.text(context, contact.phonePrimary),
          onPin: () => ContactActions.togglePin(
            context,
            contact: contact,
            all: all,
            online: ref.read(onlineStatusProvider),
            premium: ref.read(isPremiumProvider),
            notifier: ref.read(contactsListProvider.notifier),
          ),
          onRemove: () => _remove(contact),
        ),
      ),
    ];
  }
}

class _ContactBody extends StatelessWidget {
  const _ContactBody({
    required this.contact,
    required this.onCall,
    required this.onText,
    required this.onPin,
    required this.onRemove,
  });

  final EmergencyContact contact;
  final VoidCallback onCall;
  final VoidCallback onText;
  final VoidCallback onPin;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraContactSizes.sectionGap));
    final title = ContactPresenter.title(contact);
    final person = ContactPresenter.person(contact);
    final category = ContactPresenter.categoryShort(contact.category);
    final notes = contact.notes?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContactDetailHeader(
          initials: ContactPresenter.initials(title),
          title: title,
          subtitle: person == null ? category : '$category · ${person.toUpperCase()}',
          pinned: contact.isFavorite,
          is24x7: contact.is24x7,
        ),
        gap,
        ContactActionRow(
          pinned: contact.isFavorite,
          onCall: onCall,
          onText: onText,
          onPin: onPin,
        ),
        gap,
        _Section(
          label: ContactsCopy.numbers,
          child: ContactNumbersCard(rows: _numberRows()),
        ),
        if (notes != null && notes.isNotEmpty) ...[
          gap,
          _Section(
            label: ContactsCopy.notes,
            child: ContactNotesCard(text: notes),
          ),
        ],
        gap,
        Center(
          child: ContactTextAction(
            label: ContactsCopy.remove,
            onTap: onRemove,
            color: AuroraColors.coralDeep,
          ),
        ),
      ],
    );
  }

  List<({String label, String value})> _numberRows() {
    String? text(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
    final after = text(contact.phoneSecondary);
    final email = text(contact.email);
    final hours = text(contact.availableHours);
    return [
      (
        label: ContactsCopy.main,
        value: ContactPresenter.formatPhone(contact.phonePrimary),
      ),
      if (after != null)
        (label: ContactsCopy.afterHours, value: ContactPresenter.formatPhone(after)),
      if (email != null) (label: ContactsCopy.email, value: email),
      if (hours != null) (label: ContactsCopy.hours, value: hours),
    ];
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContactSectionLabel(label),
        SizedBox(height: context.aurora.of(AuroraSpacing.space3)),
        child,
      ],
    );
  }
}
