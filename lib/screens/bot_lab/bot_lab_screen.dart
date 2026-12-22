import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/section_header.dart';

class BotLabScreen extends StatelessWidget {
  final String projectId;
  const BotLabScreen({Key? key, required this.projectId}) : super(key: key);

  static const _modules = [
    _BotModule('BOT MANAGER', Icons.smart_toy, 'Manage bot profiles'),
    _BotModule('BOT BEHAVIOR', Icons.psychology, 'Define bot behaviors'),
    _BotModule('DIFFICULTY SETTINGS', Icons.tune, 'Easy / Normal / Hard / Expert'),
    _BotModule('BOT POPULATION', Icons.groups, 'Set bot count for local testing'),
    _BotModule('NAVIGATION TEST', Icons.explore, 'Bot navigation in authorized projects'),
    _BotModule('COMBAT SIMULATION', Icons.gps_fixed, 'Game-rule compliant bot simulation'),
    _BotModule('BOT PERFORMANCE', Icons.speed, 'CPU, RAM and performance tracking'),
    _BotModule('BOT TEST REPORT', Icons.assessment, 'Bot test results'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI BOT LAB'),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PanelCard(
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: AppColors.warningOrange),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Bot system requires engine-specific adapter development. Bots are not automatically added to every game.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const SectionHeader(title: 'BOT MODULES'),
            const SizedBox(height: 12),
            ..._modules.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PanelCard(
                    title: m.title,
                    titleIcon: m.icon,
                    statusText: 'BETA',
                    statusColor: AppColors.warningOrange,
                    child: Text(m.description,
                        style: const TextStyle(color: AppColors.textSecondary)),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _BotModule {
  final String title;
  final IconData icon;
  final String description;
  const _BotModule(this.title, this.icon, this.description);
}