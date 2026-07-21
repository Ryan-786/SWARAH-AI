import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../models/app_permission.dart';

final permissionServiceProvider = Provider<PermissionService>((ref) {
  return const PermissionService();
});

class PermissionService {
  const PermissionService();

  Future<List<AppPermission>> bootstrapPermissions({
    required List<AppPermission> cachedPermissions,
  }) async {
    final locationGranted = await _locationPermissionGranted();

    return cachedPermissions.map((permission) {
      if (permission.category == PermissionCategory.location) {
        return permission.copyWith(isGranted: locationGranted);
      }
      return permission;
    }).toList();
  }

  Future<bool> requestPermission(PermissionCategory category) async {
    switch (category) {
      case PermissionCategory.location:
        if (kIsWeb) {
          return true;
        }

        try {
          final enabled = await Geolocator.isLocationServiceEnabled();
          if (!enabled) {
            return false;
          }

          final permission = await Geolocator.requestPermission();
          final granted =
              permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse;
          return granted;
        } catch (_) {
          return false;
        }
      case PermissionCategory.microphone:
      case PermissionCategory.notifications:
      case PermissionCategory.contacts:
        return true;
      case PermissionCategory.backgroundService:
        return false;
    }
  }

  Future<bool> _locationPermissionGranted() async {
    if (kIsWeb) {
      return true;
    }

    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return false;
      }

      final permission = await Geolocator.checkPermission();
      final granted =
          permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
      return granted;
    } catch (_) {
      return false;
    }
  }
}
