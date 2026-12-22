import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';

class TaskService extends ChangeNotifier {
  static const _storageKey = 'task_service_state';
  final _tasks = <String, TaskModel>{};
  final _uuid = const Uuid();

  List<TaskModel> get activeTasks => _tasks.values
      .where((t) =>
          t.status == TaskStatus.running ||
          t.status == TaskStatus.paused ||
          t.status == TaskStatus.pending)
      .toList();

  List<TaskModel> get completedTasks => _tasks.values
      .where((t) =>
          t.status == TaskStatus.completed ||
          t.status == TaskStatus.failed ||
          t.status == TaskStatus.cancelled)
      .toList();

  TaskModel? getTask(String taskId) => _tasks[taskId];

  String createTask(String name, TaskCategory category, int totalBytes) {
    final id = _uuid.v4();
    final task = TaskModel(
      id: id,
      name: name,
      category: category,
      totalBytes: totalBytes,
      startTime: DateTime.now(),
    );
    _tasks[id] = task;
    notifyListeners();
    return id;
  }

  void updateProgress(String taskId, double progress, String stage) {
    final task = _tasks[taskId];
    if (task == null) return;

    final updated = task.copyWith(
      progress: progress.clamp(0.0, 1.0),
      stage: stage,
      status: TaskStatus.running,
    );
    _tasks[taskId] = updated;
    notifyListeners();
  }

  void completeTask(String taskId) {
    final task = _tasks[taskId];
    if (task == null) return;

    final updated = task.copyWith(
      status: TaskStatus.completed,
      progress: 1.0,
      endTime: DateTime.now(),
    );
    _tasks[taskId] = updated;
    notifyListeners();
  }

  void failTask(String taskId, String error) {
    final task = _tasks[taskId];
    if (task == null) return;

    final updated = task.copyWith(
      status: TaskStatus.failed,
      endTime: DateTime.now(),
      error: error,
    );
    _tasks[taskId] = updated;
    notifyListeners();
  }

  void pauseTask(String taskId) {
    final task = _tasks[taskId];
    if (task == null) return;

    final updated = task.copyWith(status: TaskStatus.paused);
    _tasks[taskId] = updated;
    notifyListeners();
  }

  void resumeTask(String taskId) {
    final task = _tasks[taskId];
    if (task == null) return;

    final updated = task.copyWith(status: TaskStatus.running);
    _tasks[taskId] = updated;
    notifyListeners();
  }

  void cancelTask(String taskId) {
    final task = _tasks[taskId];
    if (task == null) return;

    final updated = task.copyWith(
      status: TaskStatus.cancelled,
      endTime: DateTime.now(),
    );
    _tasks[taskId] = updated;
    notifyListeners();
  }

  Future<void> saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _tasks.values.map((t) => t.toJson()).toList();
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
      _tasks.clear();
      for (final json in jsonList) {
        final task = TaskModel.fromJson(json as Map<String, dynamic>);
        _tasks[task.id] = task;
      }
      notifyListeners();
    } catch (e) {
      // Ignore load errors
    }
  }

  void clearCompleted() {
    _tasks.removeWhere((id, task) =>
        task.status == TaskStatus.completed ||
        task.status == TaskStatus.failed ||
        task.status == TaskStatus.cancelled);
    notifyListeners();
  }
}