import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/contacts/contacts_controller.dart';
import '../models/emergency_contact.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/contact_card.dart';
import '../widgets/glass_panel.dart';
import '../widgets/section_title.dart';

class EmergencyContactsScreen extends ConsumerWidget {
  const EmergencyContactsScreen({super.key});

  static const routePath = '/contacts';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts =
        ref.watch(contactsControllerProvider).valueOrNull ?? const [];

    return AppPageScaffold(
      title: 'Emergency Contacts',
      subtitle:
          'Store up to three people who should be reached first when an SOS flow is armed.',
      actions: [
        IconButton(
          tooltip: 'Add contact',
          onPressed: () => _showContactDialog(context, ref),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Trusted circle',
            subtitle:
                'Primary contacts appear first inside the prepared dispatch plan.',
          ),
          const SizedBox(height: 18),
          if (contacts.isEmpty)
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No contacts added yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add one to three trusted contacts so call and SMS actions can be prepared instantly.',
                  ),
                  const SizedBox(height: 18),
                  AppPrimaryButton(
                    label: 'Add First Contact',
                    icon: Icons.contact_phone_rounded,
                    onPressed: () => _showContactDialog(context, ref),
                  ),
                ],
              ),
            )
          else
            ...contacts.map(
              (contact) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ContactCard(
                  contact: contact,
                  onEdit: () =>
                      _showContactDialog(context, ref, contact: contact),
                  onDelete: () async {
                    await ref
                        .read(contactsControllerProvider.notifier)
                        .deleteContact(contact.id);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showContactDialog(
    BuildContext context,
    WidgetRef ref, {
    EmergencyContact? contact,
  }) async {
    final nameController = TextEditingController(text: contact?.name ?? '');
    final phoneController = TextEditingController(text: contact?.phone ?? '');
    final relationshipController = TextEditingController(
      text: contact?.relationship ?? '',
    );

    await showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  contact == null ? 'Add Contact' : 'Edit Contact',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: 'Name',
                  controller: nameController,
                  prefixIcon: Icons.person_rounded,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Phone',
                  controller: phoneController,
                  prefixIcon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Relationship',
                  controller: relationshipController,
                  prefixIcon: Icons.favorite_rounded,
                ),
                const SizedBox(height: 18),
                AppPrimaryButton(
                  label: contact == null ? 'Save Contact' : 'Update Contact',
                  onPressed: () async {
                    try {
                      if (contact == null) {
                        await ref
                            .read(contactsControllerProvider.notifier)
                            .addContact(
                              name: nameController.text.trim(),
                              phone: phoneController.text.trim(),
                              relationship: relationshipController.text.trim(),
                            );
                      } else {
                        await ref
                            .read(contactsControllerProvider.notifier)
                            .updateContact(
                              contact.copyWith(
                                name: nameController.text.trim(),
                                phone: phoneController.text.trim(),
                                relationship: relationshipController.text
                                    .trim(),
                              ),
                            );
                      }
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    } on StateError catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString())),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    nameController.dispose();
    phoneController.dispose();
    relationshipController.dispose();
  }
}
