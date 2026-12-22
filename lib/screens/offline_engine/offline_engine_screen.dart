import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/beta_badge.dart';

class OfflineEngineScreen extends StatelessWidget {
  final String projectId;
  const OfflineEngineScreen({Key? key, required this.projectId}) : super(key: key);

  static const _modules = [
    _OfflineModule('LOCAL SESSION MANAGER', Icons.settings_ethernet, 'Manage local game sessions'),
    _OfflineModule('LOCAL SERVER FRAMEWORK', Icons.dns, 'Local server components for authorized projects'),
    _OfflineModule('GAME STATE MANAGER', Icons.gamepad, 'Local game state management'),
    _OfflineModule('MATCH SIMULATOR', Icons.sports_esports, 'Local matchmaking system'),
    _OfflineModule('BOT INTEGRATION', Icons.smart_toy, 'AI bot integration'),
    _OfflineModule('PHYSICS COMPATIBILITY', Icons.science, 'Physics system compatibility check'),
    _OfflineModule('RESOURCE MANAGEMENT', Icons.inventory_2, 'Map, audio, model resource management'),
    _OfflineModule('OFFLINE DEPENDENCY REPORT', Icons.list_alt, 'List components needed for offline operation'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('OFFLINE DEVELOPMENT ENGINE'),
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
                  const Icon(Icons.info_outline, color: AppColors.warningOrange),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Offline Engine modules require engine-specific adapter development. These features will be available in future versions.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const SectionHeader(title: 'ENGINE MODULES'),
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

class _OfflineModule {
  final String title;
  final IconData icon;
  final String description;
  const _OfflineModule(this.title, this.icon, this.description);
}