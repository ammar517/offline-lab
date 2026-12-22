import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/build_model.dart';
import '../models/project_model.dart';
import 'project_service.dart';
import 'storage_service.dart';

class BuildService extends ChangeNotifier {
  final ProjectService _projectService;
  final StorageService _storageService;
  final _uuid = const Uuid();

  BuildModel? _currentBuild;
  final _buildHistory = <BuildModel>[];

  BuildService(this._projectService, this._storageService);

  BuildModel? get currentBuild => _currentBuild;
  List<BuildModel> get buildHistory => List.unmodifiable(_buildHistory);

  Future<bool> validateProject(String projectId) async {
    final project = _projectService.getProject(projectId);
    if (project == null) return false;

    // Check if APK exists (simplified for v0.1.0)
    // In production, check file existence
    return project.apkPath.isNotEmpty;
  }

  Future<void> startBuild(String projectId, BuildType type) async {
    final project = _projectService.getProject(projectId);
    if (project == null) {
      throw ArgumentError('Project not found: $projectId');
    }

    final estimatedStorage = estimateStorage(projectId);
    final hasSpace = await _storageService.hasEnoughSpace(estimatedStorage);
    if (!hasSpace) {
      throw StateError('Not enough storage space for build');
    }

    final buildId = _uuid.v4();
    final build = BuildModel(
      id: buildId,
      projectId: projectId,
      type: type,
      stage: BuildStage.validating,
      startTime: DateTime.now(),
      estimatedStorageBytes: estimatedStorage,
    );

    _currentBuild = build;
    _buildHistory.add(build);
    notifyListeners();

    // Simulate build stages
    await _runBuildStages(buildId);
  }

  Future<void> _runBuildStages(String buildId) async {
    final stages = [
      (BuildStage.building, 'Compiling resources'),
      (BuildStage.packaging, 'Packaging APK'),
      (BuildStage.signing, 'Signing build'),
      (BuildStage.testing, 'Running tests'),
    ];

    for (var i = 0; i < stages.length; i++) {
      final (stage, description) = stages[i];
      await Future.delayed(const Duration(milliseconds: 500));

      final build = _buildHistory.firstWhere((b) => b.id == buildId);
      final updated = build.copyWith(
        stage: stage,
        progress: (i + 1) / (stages.length + 1),
        currentStage: description,
      );

      final index = _buildHistory.indexWhere((b) => b.id == buildId);
      _buildHistory[index] = updated;
      if (_currentBuild?.id == buildId) {
        _currentBuild = updated;
      }
      notifyListeners();
    }

    // Complete
    await Future.delayed(const Duration(milliseconds: 300));
    final build = _buildHistory.firstWhere((b) => b.id == buildId);
    final completed = build.copyWith(
      stage: BuildStage.completed,
      progress: 1.0,
      currentStage: 'Completed',
      endTime: DateTime.now(),
      outputPath: _generateOutputPath(build.projectId),
    );

    final index = _buildHistory.indexWhere((b) => b.id == buildId);
    _buildHistory[index] = completed;
    if (_currentBuild?.id == buildId) {
      _currentBuild = completed;
    }
    notifyListeners();
  }

  Future<void> cancelBuild() async {
    final build = _currentBuild;
    if (build == null || !build.isActive) return;

    final cancelled = build.copyWith(
      stage: BuildStage.cancelled,
      endTime: DateTime.now(),
      currentStage: 'Cancelled',
    );

    final index = _buildHistory.indexWhere((b) => b.id == build.id);
    _buildHistory[index] = cancelled;
    _currentBuild = cancelled;
    notifyListeners();
  }

  Future<String?> exportApk(String buildId) async {
    final build = _buildHistory.firstWhere(
      (b) => b.id == buildId,
      orElse: () => throw ArgumentError('Build not found'),
    );

    if (build.stage != BuildStage.completed) {
      throw StateError('Build must be completed before export');
    }

    // In production, copy APK to export directory
    return build.outputPath;
  }

  int estimateStorage(String projectId) {
    final project = _projectService.getProject(projectId);
    if (project == null) return 0;

    // Estimate: APK size + 2x for build artifacts + 500MB overhead
    // Simplified: assume APK is 100MB, so estimate 750MB
    return 750 * 1024 * 1024; // 750MB
  }

  String _generateOutputPath(String projectId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '/data/data/com.termux/files/home/offline_lab_workspace/builds/$projectId/build_$timestamp.apk';
  }

  void clearHistory() {
    _buildHistory.clear();
    _currentBuild = null;
    notifyListeners();
  }

  List<BuildModel> getActiveBuilds() =>
      _buildHistory.where((b) => b.isActive).toList();

  List<BuildModel> getCompletedBuilds() =>
      _buildHistory.where((b) => b.isCompleted).toList();
}