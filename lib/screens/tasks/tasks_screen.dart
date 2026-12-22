import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/progress_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../services/task_service.dart';
import '../../models/task_model.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final taskService = context.watch<TaskService>();
    final activeTasks = taskService.activeTasks;
    final completedTasks = taskService.completedTasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('TASK MANAGER'),
        backgroundColor: AppColors.background,
      ),
      body: activeTasks.isEmpty && completedTasks.isEmpty
          ? const EmptyState(
              icon: Icons.list_alt,
              title: 'No Tasks',
              description: 'Tasks will appear here when you start operations',
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (activeTasks.isNotEmpty) ...[
                    const Text('ACTIVE TASKS', style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    ...activeTasks.map((task) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _TaskCard(task: task, taskService: taskService),
                        )),
                    const SizedBox(height: 16),
                  ],
                  if (completedTasks.isNotEmpty) ...[
                    const Text('COMPLETED TASKS', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    ...completedTasks.map((task) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _TaskCard(task: task, taskService: taskService),
                        )),
                  ],
                ],
              ),
            ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final TaskService taskService;

  const _TaskCard({Key? key, required this.task, required this.taskService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final statusType = _getStatusType(task.status);
    return PanelCard(
      title: task.name,
      titleIcon: _getCategoryIcon(task.category),
      statusText: task.status.name.toUpperCase(),
      statusColor: _getStatusColor(task.status),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ID: ${task.id}', style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'monospace', fontSize: 12)),
          Text('Stage: ${task.stage}', style: const TextStyle(color: AppColors.cyan, fontSize: 13)),
          const SizedBox(height: 8),
          LabProgressIndicator(progress: task.progress, stageText: task.stage),
          const SizedBox(height: 8),
          Row(
            children: [
              if (task.status == TaskStatus.running)
                LabButton(text: 'PAUSE', onPressed: () => taskService.pauseTask(task.id), variant: LabButtonVariant.secondary),
              if (task.status == TaskStatus.paused)
                LabButton(text: 'RESUME', onPressed: () => taskService.resumeTask(task.id)),
              if (task.status == TaskStatus.running || task.status == TaskStatus.paused) ...[
                const SizedBox(width: 8),
                LabButton(text: 'CANCEL', onPressed: () => taskService.cancelTask(task.id), variant: LabButtonVariant.danger),
              ],
            ],
          ),
        ],
      ),
    );
  }

  StatusType _getStatusType(TaskStatus status) {
    switch (status) {
      case TaskStatus.running:
        return StatusType.running;
      case TaskStatus.paused:
        return StatusType.paused;
      case TaskStatus.completed:
        return StatusType.completed;
      case TaskStatus.failed:
        return StatusType.failed;
      case TaskStatus.cancelled:
        return StatusType.cancelled;
      case TaskStatus.pending:
        return StatusType.pending;
    }
  }

  Color _getStatusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.running:
        return AppColors.primaryBlue;
      case TaskStatus.paused:
        return AppColors.warningOrange;
      case TaskStatus.completed:
        return AppColors.successGreen;
      case TaskStatus.failed:
        return AppColors.errorRed;
      default:
        return AppColors.disabled;
    }
  }

  IconData _getCategoryIcon(TaskCategory category) {
    switch (category) {
      case TaskCategory.import:
        return Icons.file_download;
      case TaskCategory.analysis:
        return Icons.analytics;
      case TaskCategory.build:
        return Icons.build;
      case TaskCategory.export:
        return Icons.save_alt;
      case TaskCategory.cleanup:
        return Icons.delete;
      case TaskCategory.other:
        return Icons.settings;
    }
  }
}