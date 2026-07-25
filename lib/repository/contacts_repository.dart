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
  static const _wrongRyanNumbers = {
    '917985895744',
    '18887917125',
    '17307931949',
  };
  static const _verifiedRyanNumber = '+917985898744';

  Future<List<EmergencyContact>> loadContacts() async {
    final raw = _storage.box(StorageService.contactsBoxName).get(_key);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final contacts = decoded
          .map(
            (entry) => EmergencyContact.fromJson(
              Map<String, dynamic>.from(entry as Map),
            ),
          )
          .toList();

      final correctedContacts = _correctVerifiedNumbers(contacts);
      if (!_sameContacts(contacts, correctedContacts)) {
        await saveContacts(correctedContacts);
      }

      return correctedContacts;
    }

    return const [];
  }

  Future<void> saveContacts(List<EmergencyContact> contacts) async {
    final payload = contacts.map((contact) => contact.toJson()).toList();
    await _storage
        .box(StorageService.contactsBoxName)
        .put(_key, jsonEncode(payload));
  }

  List<EmergencyContact> _correctVerifiedNumbers(
    List<EmergencyContact> contacts,
  ) {
    return contacts
        .map(
          (contact) => _wrongRyanNumbers.contains(_digitsOnly(contact.phone))
              ? contact.copyWith(phone: _verifiedRyanNumber)
              : contact,
        )
        .toList();
  }

  String _digitsOnly(String phone) => phone.replaceAll(RegExp(r'\D'), '');

  bool _sameContacts(
    List<EmergencyContact> contacts,
    List<EmergencyContact> correctedContacts,
  ) {
    if (contacts.length != correctedContacts.length) {
      return false;
    }

    for (var index = 0; index < contacts.length; index += 1) {
      if (contacts[index].phone != correctedContacts[index].phone) {
        return false;
      }
    }

    return true;
  }
}
