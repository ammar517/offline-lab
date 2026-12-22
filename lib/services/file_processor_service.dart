import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class FileHashResult {
  final String hash;
  final String algorithm;
  final int fileSize;

  const FileHashResult({
    required this.hash,
    required this.algorithm,
    required this.fileSize,
  });
}

class ApkMetadata {
  final String packageName;
  final String versionName;
  final int versionCode;
  final String? appName;
  final int fileSize;
  final bool isValid;

  const ApkMetadata({
    required this.packageName,
    required this.versionName,
    required this.versionCode,
    this.appName,
    required this.fileSize,
    required this.isValid,
  });
}

class FileChunk {
  final int index;
  final List<int> data;
  final int totalChunks;

  const FileChunk({
    required this.index,
    required this.data,
    required this.totalChunks,
  });
}

class FileProcessorService {
  static const _defaultChunkSize = 1024 * 1024; // 1MB

  Future<FileHashResult> computeFileHash(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw FileSystemException('File not found', filePath);
    }

    final fileSize = await file.length();
    final bytes = await file.readAsBytes();
    final hash = sha256.convert(bytes);

    return FileHashResult(
      hash: hash.toString(),
      algorithm: 'SHA-256',
      fileSize: fileSize,
    );
  }

  Future<ApkMetadata> readApkMetadata(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return const ApkMetadata(
        packageName: '',
        versionName: '',
        versionCode: 0,
        fileSize: 0,
        isValid: false,
      );
    }

    final fileSize = await file.length();

    // Simplified APK metadata reading for v0.1.0
    // In production, parse AndroidManifest.xml from APK
    // For now, extract from filename or return defaults
    final fileName = file.path.split('/').last;
    final packageName = _extractPackageName(fileName);

    return ApkMetadata(
      packageName: packageName,
      versionName: '1.0.0',
      versionCode: 1,
      appName: null,
      fileSize: fileSize,
      isValid: fileName.toLowerCase().endsWith('.apk'),
    );
  }

  String _extractPackageName(String fileName) {
    // Try to extract package name from APK filename
    // Format: com.example.app_v1.0.apk
    final match = RegExp(r'^([a-zA-Z0-9._]+)').firstMatch(fileName);
    return match?.group(1) ?? 'unknown.package';
  }

  Future<bool> verifyFileIntegrity(String filePath, String expectedHash) async {
    try {
      final result = await computeFileHash(filePath);
      return result.hash == expectedHash;
    } catch (e) {
      return false;
    }
  }

  Stream<FileChunk> processFileInChunks(String filePath, [int? chunkSize]) {
    final size = chunkSize ?? _defaultChunkSize;
    return _chunkStream(File(filePath), size);
  }

  Stream<FileChunk> _chunkStream(File file, int chunkSize) async* {
    if (!await file.exists()) {
      throw FileSystemException('File not found', file.path);
    }

    final fileSize = await file.length();
    final totalChunks = (fileSize / chunkSize).ceil();

    await for (final chunk in file.openRead()) {
      // This is a simplified implementation
      // In production, properly handle chunk boundaries
      yield FileChunk(
        index: 0,
        data: chunk,
        totalChunks: totalChunks,
      );
    }
  }

  Future<int> getFileSize(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return 0;
    return await file.length();
  }

  Future<bool> checkDiskSpace(int requiredBytes) async {
    try {
      // Use df command to check disk space
      final result = await Process.run('df', ['/data']);
      if (result.exitCode == 0) {
        final lines = (result.stdout as String).split('\n');
        if (lines.length > 1) {
          final parts = lines[1].split(RegExp(r'\s+'));
          if (parts.length >= 4) {
            final available = int.tryParse(parts[3]) ?? 0;
            return available * 1024 >= requiredBytes;
          }
        }
      }
    } catch (e) {
      // Fallback: assume we have space
    }
    return true;
  }

  Future<bool> copyFile(String source, String destination) async {
    try {
      final sourceFile = File(source);
      final destFile = File(destination);

      await destFile.create(recursive: true);
      await sourceFile.copy(destination);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}