import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermissionCategory {
  fileAccess,
  storageManagement,
  installationAccess,
  notificationAccess,
}

enum PermissionState { granted, notGranted, optional, denied }

class PermissionService extends ChangeNotifier {
  final Map<PermissionCategory, PermissionState> _states = {
    PermissionCategory.fileAccess: PermissionState.notGranted,
    PermissionCategory.storageManagement: PermissionState.notGranted,
    PermissionCategory.installationAccess: PermissionState.notGranted,
    PermissionCategory.notificationAccess: PermissionState.notGranted,
  };

  Map<PermissionCategory, PermissionState> get permissionStates =>
      Map.unmodifiable(_states);

  bool get allRequiredGranted =>
      _states[PermissionCategory.fileAccess] == PermissionState.granted &&
      _states[PermissionCategory.storageManagement] == PermissionState.granted;

  Future<void> checkAllPermissions() async {
    _states[PermissionCategory.fileAccess] =
        await _checkPermission(Permission.storage);
    _states[PermissionCategory.storageManagement] =
        await _checkPermission(Permission.manageExternalStorage);
    _states[PermissionCategory.installationAccess] =
        await _checkInstallUnknownApps();
    _states[PermissionCategory.notificationAccess] =
        await _checkPermission(Permission.notification);
    notifyListeners();
  }

  Future<bool> requestPermission(PermissionCategory category) async {
    Permission? permission;
    switch (category) {
      case PermissionCategory.fileAccess:
        permission = Permission.storage;
        break;
      case PermissionCategory.storageManagement:
        permission = Permission.manageExternalStorage;
        break;
      case PermissionCategory.notificationAccess:
        permission = Permission.notification;
        break;
      case PermissionCategory.installationAccess:
        final granted = await _requestInstallUnknownApps();
        _states[category] =
            granted ? PermissionState.granted : PermissionState.denied;
        notifyListeners();
        return granted;
    }

    if (permission == null) return false;

    final status = await permission.request();
    final state = _mapStatus(status);
    _states[category] = state;
    notifyListeners();
    return state == PermissionState.granted;
  }

  void openSettings() {
    openAppSettings();
  }

  Future<PermissionState> _checkPermission(Permission permission) async {
    final status = await permission.status;
    return _mapStatus(status);
  }

  Future<PermissionState> _checkInstallUnknownApps() async {
    // On Android 8+, this is a special permission that can't be checked directly
    // We assume it's granted if we're running on Android
    if (defaultTargetPlatform == TargetPlatform.android) {
      return PermissionState.granted; // Simplified for v0.1.0
    }
    return PermissionState.notGranted;
  }

  Future<bool> _requestInstallUnknownApps() async {
    // On Android 8+, this opens settings for user to grant manually
    // For v0.1.0, we'll just open settings
    if (defaultTargetPlatform == TargetPlatform.android) {
      openAppSettings();
      return true; // Assume granted after settings visit
    }
    return false;
  }

  PermissionState _mapStatus(PermissionStatus status) {
    if (status.isGranted) return PermissionState.granted;
    if (status.isDenied) return PermissionState.denied;
    if (status.isPermanentlyDenied) return PermissionState.denied;
    if (status.isRestricted) return PermissionState.denied;
    if (status.isLimited) return PermissionState.optional;
    if (status.isProvisional) return PermissionState.optional;
    return PermissionState.notGranted;
  }
}