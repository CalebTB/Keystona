import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/widgets/aurora/aurora_loader.dart';
import '../models/emergency_contact.dart';
import '../providers/contacts_list_provider.dart';
import '../presenters/contact_list_view.dart';
import '../widgets/contact_form_sheet.dart';

/// Add / Edit contact as a full page, for the routes
/// `/emergency/contacts/add` and `/emergency/contacts/:contactId/edit`.
/// Inside the app the same form opens as a sheet via [showAddContactSheet].
///
/// Pass [existingContact] (router `extra`) or [contactId] (path parameter) to
/// edit; pass neither to add.
class ContactFormScreen extends ConsumerWidget {
  const ContactFormScreen({super.key, this.existingContact, this.contactId});

  final EmergencyContact? existingContact;
  final String? contactId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var existing = existingContact;
    if (existing == null && contactId != null) {
      final list = ref.watch(contactsListProvider);
      if (!list.hasValue) {
        return const Scaffold(
          backgroundColor: AuroraColors.paper,
          body: Center(child: AuroraLoader()),
        );
      }
      existing = findContact(list.value!, contactId!);
    }
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: ContactFormSheet(
          existing: existing,
          asSheet: false,
          onClose: (_) => context.pop(),
        ),
      ),
    );
  }
}
