enum BuildType {
  fullBuild,
  quickBuild,
  incrementalBuild,
  debugBuild,
  releaseBuild,
}

enum BuildStage {
  validating,
  building,
  packaging,
  signing,
  testing,
  completed,
  failed,
  cancelled,
}

class BuildModel {
  final String id;
  final String projectId;
  final BuildType type;
  final BuildStage stage;
  final double progress; // 0.0 to 1.0
  final String currentStage;
  final DateTime startTime;
  final DateTime? endTime;
  final String? outputPath;
  final String? error;
  final int estimatedStorageBytes;
  final int actualStorageBytes;

  const BuildModel({
    required this.id,
    required this.projectId,
    required this.type,
    this.stage = BuildStage.validating,
    this.progress = 0.0,
    this.currentStage = '',
    required this.startTime,
    this.endTime,
    this.outputPath,
    this.error,
    this.estimatedStorageBytes = 0,
    this.actualStorageBytes = 0,
  });

  BuildModel copyWith({
    String? id,
    String? projectId,
    BuildType? type,
    BuildStage? stage,
    double? progress,
    String? currentStage,
    DateTime? startTime,
    DateTime? endTime,
    String? outputPath,
    String? error,
    int? estimatedStorageBytes,
    int? actualStorageBytes,
  }) {
    return BuildModel(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      type: type ?? this.type,
      stage: stage ?? this.stage,
      progress: progress ?? this.progress,
      currentStage: currentStage ?? this.currentStage,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      outputPath: outputPath ?? this.outputPath,
      error: error ?? this.error,
      estimatedStorageBytes:
          estimatedStorageBytes ?? this.estimatedStorageBytes,
      actualStorageBytes: actualStorageBytes ?? this.actualStorageBytes,
    );
  }

  bool get isCompleted =>
      stage == BuildStage.completed || stage == BuildStage.failed;
  bool get isCancelled => stage == BuildStage.cancelled;
  bool get isActive =>
      !isCompleted && !isCancelled;

  Duration get elapsed {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'type': type.name,
      'stage': stage.name,
      'progress': progress,
      'currentStage': currentStage,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'outputPath': outputPath,
      'error': error,
      'estimatedStorageBytes': estimatedStorageBytes,
      'actualStorageBytes': actualStorageBytes,
    };
  }

  factory BuildModel.fromJson(Map<String, dynamic> json) {
    return BuildModel(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      type: BuildType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => BuildType.fullBuild,
      ),
      stage: BuildStage.values.firstWhere(
        (e) => e.name == json['stage'],
        orElse: () => BuildStage.validating,
      ),
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      currentStage: json['currentStage'] as String? ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      outputPath: json['outputPath'] as String?,
      error: json['error'] as String?,
      estimatedStorageBytes:
          json['estimatedStorageBytes'] as int? ?? 0,
      actualStorageBytes: json['actualStorageBytes'] as int? ?? 0,
    );
  }
}