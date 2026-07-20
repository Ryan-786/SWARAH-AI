import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final mapServiceProvider = Provider<MapService>((ref) {
  return const MapService();
});

class MapService {
  const MapService();

  Future<void> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      return;
    }

    await launchUrl(uri, webOnlyWindowName: '_blank');
  }
}
