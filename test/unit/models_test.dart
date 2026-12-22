import 'package:flutter_test/flutter_test.dart';
import 'package:offline_lab/models/project_model.dart';
import 'package:offline_lab/models/task_model.dart';
import 'package:offline_lab/models/log_model.dart';
import 'package:offline_lab/models/build_model.dart';

void main() {
  group('ProjectModel', () {
    test('should create project with required fields', () {
      final project = ProjectModel(
        id: '1',
        name: 'Test Game',
        packageName: 'com.test.game',
        versionName: '1.0',
        versionCode: 1,
        architecture: 'arm64-v8a',
        minSdkVersion: 24,
        apkPath: '/path/to/game.apk',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: ProjectStatus.created,
      );

      expect(project.id, '1');
      expect(project.name, 'Test Game');
      expect(project.status, ProjectStatus.created);
    });

    test('should serialize to JSON and back', () {
      final now = DateTime.now();
      final project = ProjectModel(
        id: '1',
        name: 'Test',
        packageName: 'com.test',
        versionName: '1.0',
        versionCode: 1,
        architecture: 'arm64-v8a',
        minSdkVersion: 24,
        apkPath: '/path.apk',
        createdAt: now,
        updatedAt: now,
        status: ProjectStatus.analyzed,
      );

      final json = project.toJson();
      final restored = ProjectModel.fromJson(json);

      expect(restored.id, project.id);
      expect(restored.name, project.name);
      expect(restored.status, project.status);
    });

    test('copyWith should create modified copy', () {
      final project = ProjectModel(
        id: '1',
        name: 'Test',
        packageName: 'com.test',
        versionName: '1.0',
        versionCode: 1,
        architecture: 'arm64-v8a',
        minSdkVersion: 24,
        apkPath: '/path.apk',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: ProjectStatus.created,
      );

      final updated = project.copyWith(status: ProjectStatus.analyzed);
      expect(updated.status, ProjectStatus.analyzed);
      expect(updated.name, project.name);
    });
  });

  group('TaskModel', () {
    test('should create task', () {
      final task = TaskModel(
        id: 't1',
        name: 'Import APK',
        category: TaskCategory.import,
        status: TaskStatus.running,
        progress: 0.5,
        stage: 'Processing',
        startTime: DateTime.now(),
        totalBytes: 1000,
      );

      expect(task.progress, 0.5);
      expect(task.status, TaskStatus.running);
    });

    test('progress should reflect value', () {
      final task = TaskModel(
        id: 't1',
        name: 'Test',
        category: TaskCategory.analysis,
        status: TaskStatus.running,
        progress: 0.75,
        stage: 'Analyzing',
        startTime: DateTime.now(),
        totalBytes: 100,
      );

      expect(task.progress, 0.75);
    });
  });

  group('LogModel', () {
    test('should create log entry', () {
      final log = LogModel(
        id: 'l1',
        timestamp: DateTime.now(),
        module: 'Analyzer',
        event: 'analysis_complete',
        level: LogLevel.success,
        description: 'Analysis completed successfully',
      );

      expect(log.level, LogLevel.success);
      expect(log.module, 'Analyzer');
    });

    test('should serialize to JSON', () {
      final log = LogModel(
        id: 'l1',
        timestamp: DateTime.now(),
        module: 'Test',
        event: 'test_event',
        level: LogLevel.error,
        description: 'Test error',
      );

      final json = log.toJson();
      expect(json['level'], 'error');
      expect(json['module'], 'Test');
    });
  });

  group('BuildModel', () {
    test('should create build', () {
      final build = BuildModel(
        id: 'b1',
        projectId: 'p1',
        type: BuildType.debugBuild,
        startTime: DateTime.now(),
        estimatedStorageBytes: 1000,
      );

      expect(build.stage, BuildStage.validating);
      expect(build.type, BuildType.debugBuild);
      expect(build.isActive, true);
    });

    test('should serialize to JSON and back', () {
      final build = BuildModel(
        id: 'b1',
        projectId: 'p1',
        type: BuildType.releaseBuild,
        startTime: DateTime.now(),
        estimatedStorageBytes: 5000,
        stage: BuildStage.completed,
        progress: 1.0,
        currentStage: 'Done',
      );

      final json = build.toJson();
      final restored = BuildModel.fromJson(json);

      expect(restored.id, build.id);
      expect(restored.type, build.type);
      expect(restored.stage, build.stage);
    });
  });
}