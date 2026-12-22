import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class StorageService extends ChangeNotifier {
  String? _workspaceDir;

  Future<int> getAvailableStorage() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final stat = await dir.stat();
      // Simplified: return a placeholder based on platform
      // In production, use platform channel or dart:io statvfs
      if (Platform.isAndroid) {
        return await _getAndroidStorage();
      }
      return 10 * 1024 * 1024 * 1024; // 10GB fallback
    } catch (e) {
      return 0;
    }
  }

  Future<int> _getAndroidStorage() async {
    try {
      final result = await Process.run('df', ['/data']);
      if (result.exitCode == 0) {
        final lines = (result.stdout as String).split('\n');
        if (lines.length > 1) {
          final parts = lines[1].split(RegExp(r'\s+'));
          if (parts.length >= 4) {
            final available = int.tryParse(parts[3]) ?? 0;
            return available * 1024; // df reports in 1K blocks
          }
        }
      }
    } catch (e) {
      // Fallback
    }
    return 5 * 1024 * 1024 * 1024; // 5GB default
  }

  Future<bool> hasEnoughSpace(int requiredBytes) async {
    final available = await getAvailableStorage();
    return available >= requiredBytes;
  }

  Future<String> getWorkspaceDir() async {
    if (_workspaceDir != null) return _workspaceDir!;

    final appDir = await getApplicationDocumentsDirectory();
    _workspaceDir = '${appDir.path}/offline_lab_workspace';
    await createWorkspaceDir();
    return _workspaceDir!;
  }

  Future<void> createWorkspaceDir() async {
    final dir = await getWorkspaceDir();
    final directory = Directory(dir);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
  }

  Future<void> clearCache() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/offline_lab_cache');
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
      }
      await cacheDir.create(recursive: true);
    } catch (e) {
      // Ignore
    }
  }

  Future<void> clearTempFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempLabDir = Directory('${tempDir.path}/offline_lab_temp');
      if (await tempLabDir.exists()) {
        await tempLabDir.delete(recursive: true);
      }
      await tempLabDir.create(recursive: true);
    } catch (e) {
      // Ignore
    }
  }

  String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<int> getCacheSize() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final cacheDir = Directory('${tempDir.path}/offline_lab_cache');
      if (!await cacheDir.exists()) return 0;

      int totalSize = 0;
      await for (final entity in cacheDir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }
      return totalSize;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getWorkspaceSize() async {
    try {
      final workspace = await getWorkspaceDir();
      final dir = Directory(workspace);
      if (!await dir.exists()) return 0;

      int totalSize = 0;
      await for (final entity in dir.list(recursive: true)) {
        if (entity is File) {
          totalSize += await entity.length();
        }
      }
      return totalSize;
    } catch (e) {
      return 0;
    }
  }

  // Synchronous accessors for UI (return cached/last known values)
  int getAvailableStorageSync() => _lastAvailableStorage;
  String? get workspaceDir => _workspaceDir;
  int get cacheSize => _lastCacheSize;

  int _lastAvailableStorage = 0;
  int _lastCacheSize = 0;

  Future<void> refreshStats() async {
    _lastAvailableStorage = await getAvailableStorage();
    _lastCacheSize = await getCacheSize();
    notifyListeners();
  }
}