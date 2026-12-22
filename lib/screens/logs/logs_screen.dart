import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/empty_state.dart';
import '../../services/log_service.dart';
import '../../models/log_model.dart';

class LogsScreen extends StatefulWidget {
  const LogsScreen({Key? key}) : super(key: key);

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  LogLevel? _filter;

  @override
  Widget build(BuildContext context) {
    final logService = context.watch<LogService>();
    final logs = _filter == null ? logService.logs : logService.getFilteredLogs(_filter);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SYSTEM LOG CENTER'),
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () => logService.exportLogs(),
            tooltip: 'Export Log',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showClearDialog(context, logService),
            tooltip: 'Clear Log',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('ALL', null),
                _buildFilterChip('INFO', LogLevel.info),
                _buildFilterChip('SUCCESS', LogLevel.success),
                _buildFilterChip('WARNING', LogLevel.warning),
                _buildFilterChip('ERROR', LogLevel.error),
                _buildFilterChip('DEBUG', LogLevel.debug),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Log list
          Expanded(
            child: logs.isEmpty
                ? const EmptyState(
                    icon: Icons.description,
                    title: 'No Logs',
                    description: 'Log entries will appear here',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: logs.length,
                    itemBuilder: (context, index) => _LogTile(log: logs[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, LogLevel? level) {
    final isSelected = _filter == level;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _filter = level),
        backgroundColor: AppColors.panel,
        selectedColor: AppColors.primaryBlue,
        labelStyle: TextStyle(color: isSelected ? AppColors.textWhite : AppColors.textSecondary),
      ),
    );
  }

  void _showClearDialog(BuildContext context, LogService logService) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: const Text('Clear Logs', style: TextStyle(color: AppColors.textWhite)),
        content: const Text('Are you sure you want to clear all logs?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              logService.clearLogs();
              Navigator.pop(ctx);
            },
            child: const Text('CLEAR', style: TextStyle(color: AppColors.errorRed)),
          ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  final LogModel log;
  const _LogTile({Key? key, required this.log}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PanelCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _getLevelColor(log.level),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  log.formattedTimestamp,
                  style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'monospace', fontSize: 11),
                ),
                const SizedBox(width: 12),
                Text(log.module, style: const TextStyle(color: AppColors.cyan, fontSize: 12)),
                const SizedBox(width: 8),
                Text(log.event, style: const TextStyle(color: AppColors.textWhite, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            Text(log.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Color _getLevelColor(LogLevel level) {
    switch (level) {
      case LogLevel.info:
        return AppColors.primaryBlue;
      case LogLevel.success:
        return AppColors.successGreen;
      case LogLevel.warning:
        return AppColors.warningOrange;
      case LogLevel.error:
        return AppColors.errorRed;
      case LogLevel.debug:
        return AppColors.textSecondary;
    }
  }
}