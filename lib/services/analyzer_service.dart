import 'dart:io';
import '../models/project_model.dart';
import 'project_service.dart';

class EngineDetectionResult {
  final String? engineName;
  final double confidence;
  final List<String> indicators;

  const EngineDetectionResult({
    this.engineName,
    this.confidence = 0.0,
    this.indicators = const [],
  });
}

class ResourceInventory {
  final int totalFiles;
  final int totalSize;
  final Map<String, int> filesByType;
  final List<String> largeFiles;

  const ResourceInventory({
    required this.totalFiles,
    required this.totalSize,
    required this.filesByType,
    required this.largeFiles,
  });
}

class CompatibilityReport {
  final CompatibilityResult result;
  final List<String> issues;
  final List<String> recommendations;
  final double score;

  const CompatibilityReport({
    required this.result,
    required this.issues,
    required this.recommendations,
    required this.score,
  });
}

class StorageAnalysis {
  final int apkSize;
  final int obbSize;
  final int dataDirectorySize;
  final int totalSize;
  final int estimatedBuildSize;

  const StorageAnalysis({
    required this.apkSize,
    required this.obbSize,
    required this.dataDirectorySize,
    required this.totalSize,
    required this.estimatedBuildSize,
  });
}

class AnalysisResult {
  final String projectId;
  final CompatibilityResult compatibility;
  final double progress;
  final EngineDetectionResult engine;
  final ResourceInventory resources;
  final CompatibilityReport report;
  final DateTime analyzedAt;

  const AnalysisResult({
    required this.projectId,
    required this.compatibility,
    required this.progress,
    required this.engine,
    required this.resources,
    required this.report,
    required this.analyzedAt,
  });
}

class AnalyzerService {
  final ProjectService _projectService;

  AnalyzerService(this._projectService);

  Future<AnalysisResult> analyzeProject(String projectId) async {
    final project = _projectService.getProject(projectId);
    if (project == null) {
      throw ArgumentError('Project not found: $projectId');
    }

    final engine = await detectEngine(project.apkPath);
    final resources = await inventoryResources(projectId);
    final report = await checkCompatibility(projectId);
    final storage = await analyzeStorage(projectId);

    return AnalysisResult(
      projectId: projectId,
      compatibility: report.result,
      progress: 1.0,
      engine: engine,
      resources: resources,
      report: report,
      analyzedAt: DateTime.now(),
    );
  }

  Future<EngineDetectionResult> detectEngine(String apkPath) async {
    final file = File(apkPath);
    if (!await file.exists()) {
      return const EngineDetectionResult(
        engineName: null,
        confidence: 0.0,
        indicators: [],
      );
    }

    final indicators = <String>[];
    String? detectedEngine;
    double confidence = 0.0;

    // Check for common game engine indicators
    // In production, parse APK contents
    final fileName = file.path.toLowerCase();

    if (fileName.contains('unity')) {
      indicators.add('Unity engine detected');
      detectedEngine = 'Unity';
      confidence = 0.9;
    } else if (fileName.contains('unreal')) {
      indicators.add('Unreal Engine detected');
      detectedEngine = 'Unreal';
      confidence = 0.9;
    } else if (fileName.contains('godot')) {
      indicators.add('Godot Engine detected');
      detectedEngine = 'Godot';
      confidence = 0.85;
    } else if (fileName.contains('cocos')) {
      indicators.add('Cocos2d-x detected');
      detectedEngine = 'Cocos2d-x';
      confidence = 0.8;
    } else {
      // Default: assume native Android game
      indicators.add('No specific engine detected');
      detectedEngine = 'Native';
      confidence = 0.5;
    }

    return EngineDetectionResult(
      engineName: detectedEngine,
      confidence: confidence,
      indicators: indicators,
    );
  }

  Future<ResourceInventory> inventoryResources(String projectId) async {
    final project = _projectService.getProject(projectId);
    if (project == null) {
      return const ResourceInventory(
        totalFiles: 0,
        totalSize: 0,
        filesByType: {},
        largeFiles: [],
      );
    }

    // Simplified resource inventory for v0.1.0
    // In production, scan APK contents
    final apkFile = File(project.apkPath);
    final apkSize = await apkFile.exists() ? await apkFile.length() : 0;

    return ResourceInventory(
      totalFiles: 1, // Just the APK for now
      totalSize: apkSize,
      filesByType: {'apk': apkSize},
      largeFiles: apkSize > 100 * 1024 * 1024 ? [project.apkPath] : [],
    );
  }

  Future<CompatibilityReport> checkCompatibility(String projectId) async {
    final project = _projectService.getProject(projectId);
    if (project == null) {
      return const CompatibilityReport(
        result: CompatibilityResult.unknown,
        issues: ['Project not found'],
        recommendations: ['Verify project configuration'],
        score: 0.0,
      );
    }

    final issues = <String>[];
    final recommendations = <String>[];
    double score = 1.0;

    // Check basic compatibility factors
    if (project.minSdkVersion != null && project.minSdkVersion! < 21) {
      issues.add('Low minimum SDK version (${project.minSdkVersion})');
      recommendations.add('Consider targeting SDK 21+ for better compatibility');
      score -= 0.2;
    }

    if (project.architecture == null) {
      issues.add('Architecture not specified');
      recommendations.add('Specify target architecture (ARM, x86)');
      score -= 0.1;
    }

    if (project.versionCode == null || project.versionCode == 0) {
      issues.add('Invalid version code');
      recommendations.add('Set a valid version code');
      score -= 0.1;
    }

    final result = score >= 0.8
        ? CompatibilityResult.compatible
        : score >= 0.5
            ? CompatibilityResult.partiallyCompatible
            : CompatibilityResult.incompatible;

    return CompatibilityReport(
      result: result,
      issues: issues,
      recommendations: recommendations,
      score: score.clamp(0.0, 1.0),
    );
  }

  Future<StorageAnalysis> analyzeStorage(String projectId) async {
    final project = _projectService.getProject(projectId);
    if (project == null) {
      return const StorageAnalysis(
        apkSize: 0,
        obbSize: 0,
        dataDirectorySize: 0,
        totalSize: 0,
        estimatedBuildSize: 0,
      );
    }

    int apkSize = 0;
    int obbSize = 0;
    int dataDirectorySize = 0;

    // APK size
    final apkFile = File(project.apkPath);
    if (await apkFile.exists()) {
      apkSize = await apkFile.length();
    }

    // OBB size
    if (project.obbPath != null) {
      final obbFile = File(project.obbPath!);
      if (await obbFile.exists()) {
        obbSize = await obbFile.length();
      }
    }

    // Data directory size (simplified)
    if (project.dataPath != null) {
      final dataDir = Directory(project.dataPath!);
      if (await dataDir.exists()) {
        await for (final entity in dataDir.list(recursive: true)) {
          if (entity is File) {
            dataDirectorySize += await entity.length();
          }
        }
      }
    }

    final totalSize = apkSize + obbSize + dataDirectorySize;
    final estimatedBuildSize = (totalSize * 2.5).round(); // Build overhead

    return StorageAnalysis(
      apkSize: apkSize,
      obbSize: obbSize,
      dataDirectorySize: dataDirectorySize,
      totalSize: totalSize,
      estimatedBuildSize: estimatedBuildSize,
    );
  }

  Future<bool> validateApkStructure(String apkPath) async {
    final file = File(apkPath);
    if (!await file.exists()) return false;

    // Basic validation: check if it's a valid APK (ZIP file)
    final fileName = file.path.toLowerCase();
    return fileName.endsWith('.apk');
  }

  Future<List<String>> listLargeFiles(String projectId, int thresholdMB) async {
    final project = _projectService.getProject(projectId);
    if (project == null) return [];

    final thresholdBytes = thresholdMB * 1024 * 1024;
    final largeFiles = <String>[];

    final apkFile = File(project.apkPath);
    if (await apkFile.exists()) {
      final size = await apkFile.length();
      if (size >= thresholdBytes) {
        largeFiles.add(project.apkPath);
      }
    }

    return largeFiles;
  }
}