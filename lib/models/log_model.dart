enum LogLevel {
  debug,
  info,
  success,
  warning,
  error,
}

class LogModel {
  final String id;
  final DateTime timestamp;
  final String module;
  final String event;
  final LogLevel level;
  final String description;

  const LogModel({
    required this.id,
    required this.timestamp,
    required this.module,
    required this.event,
    required this.level,
    required this.description,
  });

  LogModel copyWith({
    String? id,
    DateTime? timestamp,
    String? module,
    String? event,
    LogLevel? level,
    String? description,
  }) {
    return LogModel(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      module: module ?? this.module,
      event: event ?? this.event,
      level: level ?? this.level,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'module': module,
      'event': event,
      'level': level.name,
      'description': description,
    };
  }

  factory LogModel.fromJson(Map<String, dynamic> json) {
    return LogModel(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      module: json['module'] as String,
      event: json['event'] as String,
      level: LogLevel.values.firstWhere(
        (e) => e.name == json['level'],
        orElse: () => LogLevel.info,
      ),
      description: json['description'] as String,
    );
  }

  String get formattedTimestamp {
    return '${timestamp.hour.toString().padLeft(2, '0')}:'
        '${timestamp.minute.toString().padLeft(2, '0')}:'
        '${timestamp.second.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return '[${timestamp.toIso8601String()}] [${level.name.toUpperCase()}] [$module] $event: $description';
  }
}