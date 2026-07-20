import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';

final appBootstrapProvider = FutureProvider<void>((ref) async {
  final storage = ref.read(storageServiceProvider);
  await storage.initialize();
});
