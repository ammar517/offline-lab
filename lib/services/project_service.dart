import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/project_model.dart';

class ProjectService extends ChangeNotifier {
  static const _storageKey = 'project_service_state';
  final _projects = <String, ProjectModel>{};
  final _uuid = const Uuid();

  List<ProjectModel> get projects =>
      _projects.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  ProjectModel? getProject(String id) => _projects[id];

  Future<ProjectModel> createProject({
    required String name,
    required String apkPath,
    String? obbPath,
    String? dataPath,
    String? packageName,
    String? versionName,
    int? versionCode,
    String? architecture,
    int? minSdkVersion,
  }) async {
    _validateProject(name, apkPath);

    final id = _uuid.v4();
    final now = DateTime.now();
    final project = ProjectModel(
      id: id,
      name: name,
      apkPath: apkPath,
      obbPath: obbPath,
      dataPath: dataPath,
      packageName: packageName,
      versionName: versionName,
      versionCode: versionCode,
      architecture: architecture,
      minSdkVersion: minSdkVersion,
      status: ProjectStatus.created,
      createdAt: now,
      updatedAt: now,
    );

    _projects[id] = project;
    await saveState();
    notifyListeners();
    return project;
  }

  Future<void> deleteProject(String id) async {
    _projects.remove(id);
    await saveState();
    notifyListeners();
  }

  Future<void> updateProjectStatus(String id, ProjectStatus status) async {
    final project = _projects[id];
    if (project == null) return;

    _validateStatusTransition(project.status, status);

    final updated = project.copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    _projects[id] = updated;
    await saveState();
    notifyListeners();
  }

  Future<void> updateProjectAnalysis(String id, Map<String, dynamic> analysis) async {
    final project = _projects[id];
    if (project == null) return;

    final updated = project.copyWith(
      analysis: analysis,
      status: ProjectStatus.analyzed,
      updatedAt: DateTime.now(),
    );
    _projects[id] = updated;
    await saveState();
    notifyListeners();
  }

  Future<void> saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _projects.values.map((p) => p.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));
    } catch (e) {
      // Ignore save errors
    }
  }

  Future<void> loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString == null) return;

      final jsonList = jsonDecode(jsonString) as List;
      _projects.clear();
      for (final json in jsonList) {
        final project = ProjectModel.fromJson(json as Map<String, dynamic>);
        _projects[project.id] = project;
      }
      notifyListeners();
    } catch (e) {
      // Ignore load errors
    }
  }

  void _validateProject(String name, String apkPath) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Project name cannot be empty');
    }
    if (apkPath.trim().isEmpty) {
      throw ArgumentError('APK path cannot be empty');
    }
  }

  void _validateStatusTransition(ProjectStatus from, ProjectStatus to) {
    // Define valid transitions
    final validTransitions = <ProjectStatus, Set<ProjectStatus>>{
      ProjectStatus.created: {
        ProjectStatus.analyzing,
        ProjectStatus.failed,
      },
      ProjectStatus.analyzing: {
        ProjectStatus.analyzed,
        ProjectStatus.failed,
      },
      ProjectStatus.analyzed: {
        ProjectStatus.building,
        ProjectStatus.failed,
      },
      ProjectStatus.building: {
        ProjectStatus.built,
        ProjectStatus.failed,
      },
      ProjectStatus.built: {
        ProjectStatus.exporting,
        ProjectStatus.failed,
      },
      ProjectStatus.exporting: {
        ProjectStatus.exported,
        ProjectStatus.failed,
      },
      ProjectStatus.exported: {},
      ProjectStatus.failed: {
        ProjectStatus.created,
        ProjectStatus.analyzing,
      },
    };

    final allowed = validTransitions[from] ?? {};
    if (!allowed.contains(to)) {
      throw StateError('Invalid status transition: $from -> $to');
    }
  }

  int get projectCount => _projects.length;

  List<ProjectModel> getProjectsByStatus(ProjectStatus status) =>
      _projects.values.where((p) => p.status == status).toList();
}