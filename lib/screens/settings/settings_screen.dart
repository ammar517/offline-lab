import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/info_row.dart';
import '../../services/localization_service.dart';
import '../../services/storage_service.dart';
import '../../core/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localizationService = context.watch<LocalizationService>();
    final storageService = context.watch<StorageService>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SETTINGS'),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GENERAL
            const SectionHeader(title: 'GENERAL'),
            const SizedBox(height: 12),
            PanelCard(
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.language,
                    title: 'Language',
                    subtitle: localizationService.locale.languageCode == 'tr' ? 'Türkçe' : 'English',
                    trailing: DropdownButton<String>(
                      value: localizationService.locale.languageCode,
                      dropdownColor: AppColors.panelLight,
                      items: const [
                        DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
                        DropdownMenuItem(value: 'en', child: Text('English')),
                      ],
                      onChanged: (code) {
                        if (code != null) {
                          localizationService.setLocale(Locale(code));
                        }
                      },
                    ),
                  ),
                  const Divider(color: AppColors.border),
                  _SettingTile(
                    icon: Icons.dark_mode,
                    title: 'Theme',
                    subtitle: 'Dark (default)',
                    trailing: const Text('DARK', style: TextStyle(color: AppColors.primaryBlue)),
                  ),
                  const Divider(color: AppColors.border),
                  _SettingTile(
                    icon: Icons.notifications,
                    title: 'Notifications',
                    subtitle: 'Enable task notifications',
                    trailing: Switch(
                      value: true,
                      activeColor: AppColors.primaryBlue,
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // STORAGE
            const SectionHeader(title: 'STORAGE'),
            const SizedBox(height: 12),
            PanelCard(
              child: Column(
                children: [
                  InfoRow(label: 'Workspace Directory', value: storageService.workspaceDir ?? 'Not set'),
                  const Divider(color: AppColors.border),
                  InfoRow(label: 'Cache Size', value: storageService.formatFileSize(storageService.cacheSize)),
                  const Divider(color: AppColors.border),
                  LabButton(
                    text: 'CLEAR CACHE',
                    onPressed: () => storageService.clearCache(),
                    variant: LabButtonVariant.secondary,
                    isFullWidth: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // BUILD
            const SectionHeader(title: 'BUILD'),
            const SizedBox(height: 12),
            PanelCard(
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.build,
                    title: 'Default Build Format',
                    subtitle: 'APK',
                    trailing: const Text('APK', style: TextStyle(color: AppColors.primaryBlue)),
                  ),
                  const Divider(color: AppColors.border),
                  _SettingTile(
                    icon: Icons.lock,
                    title: 'Signing Configuration',
                    subtitle: 'Debug key (default)',
                    trailing: LabButton(text: 'CONFIGURE', onPressed: () {}, variant: LabButtonVariant.secondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // PERFORMANCE
            const SectionHeader(title: 'PERFORMANCE'),
            const SizedBox(height: 12),
            PanelCard(
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.memory,
                    title: 'Memory Management',
                    subtitle: 'Optimize RAM usage',
                    trailing: Switch(value: true, activeColor: AppColors.primaryBlue, onChanged: (_) {}),
                  ),
                  const Divider(color: AppColors.border),
                  _SettingTile(
                    icon: Icons.speed,
                    title: 'Background Processing',
                    subtitle: 'Allow background tasks',
                    trailing: Switch(value: true, activeColor: AppColors.primaryBlue, onChanged: (_) {}),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // SECURITY
            const SectionHeader(title: 'SECURITY'),
            const SizedBox(height: 12),
            PanelCard(
              child: Column(
                children: [
                  _SettingTile(
                    icon: Icons.security,
                    title: 'Permission Manager',
                    subtitle: 'Manage app permissions',
                    trailing: LabButton(text: 'MANAGE', onPressed: () {}, variant: LabButtonVariant.secondary),
                  ),
                  const Divider(color: AppColors.border),
                  _SettingTile(
                    icon: Icons.shield,
                    title: 'Privacy Settings',
                    subtitle: 'Data protection options',
                    trailing: LabButton(text: 'VIEW', onPressed: () {}, variant: LabButtonVariant.secondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ABOUT
            const SectionHeader(title: 'ABOUT'),
            const SizedBox(height: 12),
            PanelCard(
              child: Column(
                children: [
                  InfoRow(label: 'Application Version', value: AppConstants.appVersion),
                  const Divider(color: AppColors.border),
                  InfoRow(label: 'Developer', value: 'CyberNeurova'),
                  const Divider(color: AppColors.border),
                  InfoRow(label: 'License', value: 'MIT'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingTile({Key? key, required this.icon, required this.title, required this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.textWhite, fontSize: 14)),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}