import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/info_row.dart';
import '../../widgets/progress_indicator.dart';
import '../../services/build_service.dart';
import '../../services/storage_service.dart';
import '../../models/build_model.dart';

class BuildCenterScreen extends StatefulWidget {
  final String projectId;
  final String projectName;
  const BuildCenterScreen({Key? key, required this.projectId, required this.projectName}) : super(key: key);

  @override
  State<BuildCenterScreen> createState() => _BuildCenterScreenState();
}

class _BuildCenterScreenState extends State<BuildCenterScreen> {
  BuildType _buildType = BuildType.debugBuild;
  bool _isValidating = false;
  bool _isBuilding = false;

  Future<void> _validateProject() async {
    setState(() => _isValidating = true);
    final buildService = context.read<BuildService>();
    await buildService.validateProject(widget.projectId);
    setState(() => _isValidating = false);
  }

  Future<void> _startBuild() async {
    setState(() => _isBuilding = true);
    final buildService = context.read<BuildService>();
    await buildService.startBuild(widget.projectId, _buildType);
    setState(() => _isBuilding = false);
  }

  @override
  Widget build(BuildContext context) {
    final buildService = context.watch<BuildService>();
    final storageService = context.watch<StorageService>();
    final currentBuild = buildService.currentBuild;
    final availableStorage = storageService.getAvailableStorageSync();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ANDROID BUILD CENTER'),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Build Info Panel
            PanelCard(
              title: 'BUILD INFO',
              titleIcon: Icons.info,
              child: Column(
                children: [
                  InfoRow(label: 'Project Name', value: widget.projectName),
                  InfoRow(label: 'Build Version', value: '0.1.0'),
                  InfoRow(label: 'Build Type', value: _buildType.name),
                  InfoRow(label: 'Estimated Storage', value: '${currentBuild?.estimatedStorageBytes ?? 0} bytes'),
                  InfoRow(label: 'Available Storage', storageService.formatFileSize(availableStorage)),
                  InfoRow(label: 'Build Status', value: currentBuild?.stage.name.toUpperCase() ?? 'IDLE'),
                  InfoRow(label: 'Output File', value: currentBuild?.outputPath ?? 'Not built'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Build Type Selector
            PanelCard(
              title: 'BUILD TYPE',
              titleIcon: Icons.build,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: LabButton(
                          text: 'DEBUG',
                          onPressed: () => setState(() => _buildType = BuildType.debugBuild),
                          variant: _buildType == BuildType.debugBuild ? LabButtonVariant.primary : LabButtonVariant.secondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LabButton(
                          text: 'RELEASE',
                          onPressed: () => setState(() => _buildType = BuildType.releaseBuild),
                          variant: _buildType == BuildType.releaseBuild ? LabButtonVariant.primary : LabButtonVariant.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Build Modules
            const SectionHeader(title: 'BUILD MODULES'),
            const SizedBox(height: 12),
            _buildModuleCard('BUILD CONFIGURATION', Icons.settings, false),
            _buildModuleCard('RESOURCE VALIDATION', Icons.verified, false),
            _buildModuleCard('DEPENDENCY CHECK', Icons.checklist, false),
            _buildModuleCard('COMPILATION', Icons.code, true),
            _buildModuleCard('APK PACKAGING', Icons.inventory, true),
            _buildModuleCard('APK SIGNING', Icons.lock, true),
            _buildModuleCard('INSTALLATION TEST', Icons.install_mobile, true),
            _buildModuleCard('EXPORT MANAGER', Icons.save_alt, false),
            const SizedBox(height: 16),

            // Progress
            if (_isBuilding && currentBuild != null) ...[
              LabProgressIndicator(
                progress: currentBuild.progress,
                stageText: currentBuild.currentStage,
              ),
              const SizedBox(height: 16),
            ],

            // Action Buttons
            LabButton(
              text: _isValidating ? 'VALIDATING...' : 'VALIDATE PROJECT',
              onPressed: _isValidating ? null : _validateProject,
              isFullWidth: true,
              variant: LabButtonVariant.secondary,
            ),
            const SizedBox(height: 8),
            LabButton(
              text: _isBuilding ? 'BUILDING...' : 'START BUILD',
              onPressed: _isBuilding ? null : _startBuild,
              isFullWidth: true,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LabButton(
                    text: 'CANCEL BUILD',
                    onPressed: _isBuilding ? () => buildService.cancelBuild() : null,
                    variant: LabButtonVariant.danger,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LabButton(
                    text: 'EXPORT APK',
                    onPressed: currentBuild?.stage == BuildStage.completed
                        ? () => buildService.exportApk(currentBuild!.id)
                        : null,
                    variant: LabButtonVariant.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleCard(String title, IconData icon, bool isBeta) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: PanelCard(
        title: title,
        titleIcon: icon,
        statusText: isBeta ? 'BETA' : null,
        statusColor: AppColors.warningOrange,
        child: Text(
          isBeta ? 'Coming in future version' : 'Available',
          style: TextStyle(color: isBeta ? AppColors.textSecondary : AppColors.successGreen),
        ),
      ),
    );
  }
}