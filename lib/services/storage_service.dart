import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService.instance;
});

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const settingsBoxName = 'settings_box';
  static const contactsBoxName = 'contacts_box';
  static const historyBoxName = 'history_box';
  static const voiceBoxName = 'voice_box';

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<dynamic>(settingsBoxName),
      Hive.openBox<dynamic>(contactsBoxName),
      Hive.openBox<dynamic>(historyBoxName),
      Hive.openBox<dynamic>(voiceBoxName),
    ]);
    _initialized = true;
  }

  Box<dynamic> box(String name) => Hive.box<dynamic>(name);
}
