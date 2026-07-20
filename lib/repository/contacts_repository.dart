import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/emergency_contact.dart';
import '../services/storage_service.dart';

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return ContactsRepository(storage);
});

class ContactsRepository {
  const ContactsRepository(this._storage);

  final StorageService _storage;

  static const _key = 'contacts';

  Future<List<EmergencyContact>> loadContacts() async {
    final raw = _storage.box(StorageService.contactsBoxName).get(_key);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (entry) => EmergencyContact.fromJson(
              Map<String, dynamic>.from(entry as Map),
            ),
          )
          .toList();
    }

    return const [];
  }

  Future<void> saveContacts(List<EmergencyContact> contacts) async {
    final payload = contacts.map((contact) => contact.toJson()).toList();
    await _storage
        .box(StorageService.contactsBoxName)
        .put(_key, jsonEncode(payload));
  }
}
