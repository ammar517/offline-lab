import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/log_model.dart';

class LogService extends ChangeNotifier {
  static const _maxEntries = 1000;
  final _logs = <LogModel>[];
  final _uuid = const Uuid();
  final _formatter = DateFormat('yyyy-MM-dd HH:mm:ss');

  List<LogModel> get logs => List.unmodifiable(_logs);

  List<LogModel> getFilteredLogs(LogLevel? level) {
    if (level == null) return List.unmodifiable(_logs);
    return _logs.where((log) => log.level == level).toList();
  }

  void logInfo(String module, String event, String description) {
    _addLog(LogLevel.info, module, event, description);
  }

  void logSuccess(String module, String event, String description) {
    _addLog(LogLevel.success, module, event, description);
  }

  void logWarning(String module, String event, String description) {
    _addLog(LogLevel.warning, module, event, description);
  }

  void logError(String module, String event, String description) {
    _addLog(LogLevel.error, module, event, description);
  }

  void logDebug(String module, String event, String description) {
    _addLog(LogLevel.debug, module, event, description);
  }

  void _addLog(LogLevel level, String module, String event, String description) {
    // Don't log sensitive data
    final sanitized = _sanitize(description);

    final log = LogModel(
      id: _uuid.v4(),
      timestamp: DateTime.now(),
      module: module,
      event: event,
      level: level,
      description: sanitized,
    );

    _logs.add(log);

    // Keep max entries
    if (_logs.length > _maxEntries) {
      _logs.removeAt(0);
    }

    notifyListeners();
  }

  String _sanitize(String text) {
    // Basic sanitization: remove potential keys/passwords
    // In production, use more sophisticated filtering
    return text
        .replaceAll(RegExp(r'(password|key|token|secret)\s*[:=]\s*\S+', caseSensitive: false), '[REDACTED]');
  }

  Future<String> exportLogs() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${dir.path}/offline_lab_logs');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File('${exportDir.path}/logs_$timestamp.txt');

      final buffer = StringBuffer();
      buffer.writeln('OFFLINE LAB - Log Export');
      buffer.writeln('Generated: ${_formatter.format(DateTime.now())}');
      buffer.writeln('=' * 60);
      buffer.writeln();

      for (final log in _logs) {
        buffer.writeln(log.toString());
      }

      await file.writeAsString(buffer.toString());
      return file.path;
    } catch (e) {
      rethrow;
    }
  }

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }

  int get logCount => _logs.length;

  Map<LogLevel, int> get statsByLevel {
    final stats = <LogLevel, int>{};
    for (final log in _logs) {
      stats[log.level] = (stats[log.level] ?? 0) + 1;
    }
    return stats;
  }
}