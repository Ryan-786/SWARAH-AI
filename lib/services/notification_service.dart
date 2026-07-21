import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return const NotificationService();
});

class NotificationService {
  const NotificationService();

  Future<void> showAlert({required String title, required String body}) async {
    if (kIsWeb) {
      debugPrint('Web notification: $title - $body');
      return;
    }

    debugPrint('Notification: $title - $body');
  }

  Future<void> requestPermission() async {
    if (kIsWeb) {
      debugPrint('Web notification permission requested');
      return;
    }
  }
}
