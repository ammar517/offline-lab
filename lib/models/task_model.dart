enum TaskCategory {
  import,
  analysis,
  build,
  export,
  cleanup,
  other,
}

enum TaskStatus {
  pending,
  running,
  paused,
  completed,
  failed,
  cancelled,
}

class TaskModel {
  final String id;
  final String name;
  final TaskCategory category;
  final TaskStatus status;
  final double progress; // 0.0 to 1.0
  final String stage;
  final DateTime startTime;
  final DateTime? endTime;
  final String? error;
  final int totalBytes;

  const TaskModel({
    required this.id,
    required this.name,
    required this.category,
    this.status = TaskStatus.pending,
    this.progress = 0.0,
    this.stage = '',
    required this.startTime,
    this.endTime,
    this.error,
    this.totalBytes = 0,
  });

  TaskModel copyWith({
    String? id,
    String? name,
    TaskCategory? category,
    TaskStatus? status,
    double? progress,
    String? stage,
    DateTime? startTime,
    DateTime? endTime,
    String? error,
    int? totalBytes,
  }) {
    return TaskModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      stage: stage ?? this.stage,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      error: error ?? this.error,
      totalBytes: totalBytes ?? this.totalBytes,
    );
  }

  Duration get elapsed {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  int get elapsedSeconds => elapsed.inSeconds;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.name,
      'status': status.name,
      'progress': progress,
      'stage': stage,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'error': error,
      'totalBytes': totalBytes,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: TaskCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => TaskCategory.other,
      ),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      stage: json['stage'] as String? ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      error: json['error'] as String?,
      totalBytes: json['totalBytes'] as int? ?? 0,
    );
  }
}