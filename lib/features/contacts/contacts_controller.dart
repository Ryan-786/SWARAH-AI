import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/emergency_contact.dart';
import '../../repository/contacts_repository.dart';

final contactsControllerProvider =
    AsyncNotifierProvider<ContactsController, List<EmergencyContact>>(
      ContactsController.new,
    );

class ContactsController extends AsyncNotifier<List<EmergencyContact>> {
  final Uuid _uuid = const Uuid();

  @override
  Future<List<EmergencyContact>> build() async {
    return ref.read(contactsRepositoryProvider).loadContacts();
  }

  Future<void> addContact({
    required String name,
    required String phone,
    required String relationship,
  }) async {
    final current = [...(state.value ?? const <EmergencyContact>[])];
    if (current.length >= 3) {
      throw StateError('Only three emergency contacts are allowed.');
    }

    current.add(
      EmergencyContact(
        id: _uuid.v4(),
        name: name,
        phone: phone,
        relationship: relationship,
        isPrimary: current.isEmpty,
      ),
    );
    await _save(current);
  }

  Future<void> updateContact(EmergencyContact contact) async {
    final current = [...(state.value ?? const <EmergencyContact>[])];
    final index = current.indexWhere((entry) => entry.id == contact.id);
    if (index == -1) {
      return;
    }
    current[index] = contact;
    await _save(current);
  }

  Future<void> deleteContact(String id) async {
    final current = [...(state.value ?? const <EmergencyContact>[])];
    current.removeWhere((entry) => entry.id == id);
    await _save(current);
  }

  Future<void> _save(List<EmergencyContact> contacts) async {
    state = AsyncData(contacts);
    await ref.read(contactsRepositoryProvider).saveContacts(contacts);
  }
}
