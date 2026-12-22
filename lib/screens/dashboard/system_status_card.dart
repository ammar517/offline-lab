import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../services/storage_service.dart';
import '../../services/task_service.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/info_row.dart';

class SystemStatusCard extends StatefulWidget {
  final int activeProjectCount;

  const SystemStatusCard({
    super.key,
    this.activeProjectCount = 0,
  });

  @override
  State<SystemStatusCard> createState() => _SystemStatusCardState();
}

class _SystemStatusCardState extends State<SystemStatusCard> {
  String _storageText = '...';
  String _cacheText = '...';
  String _workspaceText = '...';

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
  }

  Future<void> _loadStorageInfo() async {
    final storageService = context.read<StorageService>();
    final available = await storageService.getAvailableStorage();
    final cacheSize = await storageService.getCacheSize();
    final workspaceSize = await storageService.getWorkspaceSize();

    if (!mounted) return;
    setState(() {
      _storageText = storageService.formatFileSize(available);
      _cacheText = storageService.formatFileSize(cacheSize);
      _workspaceText = storageService.formatFileSize(workspaceSize);
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskService = context.watch<TaskService>();
    final activeTasks = taskService.activeTasks.length;

    return PanelCard(
      title: 'SYSTEM STATUS',
      titleIcon: Icons.monitor_heart_rounded,
      statusText: 'OPERATIONAL',
      statusColor: AppColors.successGreen,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          InfoRow(
            label: 'Storage Available',
            value: _storageText,
            valueColor: AppColors.successGreen,
          ),
          InfoRow(
            label: 'Cache Size',
            value: _cacheText,
          ),
          InfoRow(
            label: 'Workspace Size',
            value: _workspaceText,
          ),
          InfoRow(
            label: 'Active Projects',
            value: '${widget.activeProjectCount}',
            valueColor: AppColors.cyan,
          ),
          InfoRow(
            label: 'Active Tasks',
            value: '$activeTasks',
            valueColor:
                activeTasks > 0 ? AppColors.warningOrange : AppColors.textWhite,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.successGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'All systems operational',
                style: TextStyle(
                  color: AppColors.successGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                'HEALTHY',
                style: TextStyle(
                  color: AppColors.successGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}