import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../models/project_model.dart';
import '../../models/build_model.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/info_row.dart';
import '../../widgets/section_header.dart';
import '../../widgets/beta_badge.dart';
import '../../widgets/empty_state.dart';
import '../../services/project_service.dart';
import '../../services/build_service.dart';
import 'widgets/file_info_tile.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;

  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 9, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _currentTab = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectService>(
      builder: (context, projectService, _) {
        final project = projectService.getProject(widget.projectId);

        if (project == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.panel,
              foregroundColor: AppColors.textWhite,
              title: const Text('PROJECT DETAILS'),
              elevation: 0,
            ),
            body: const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Project Not Found',
              description: 'The requested project could not be found',
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  backgroundColor: AppColors.panel,
                  foregroundColor: AppColors.textWhite,
                  pinned: true,
                  expandedHeight: 140,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      project.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.panel,
                            AppColors.background,
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusBadge(
                                  label: _getStatusLabel(project.status),
                                  type: _getStatusType(project.status),
                                ),
                                const SizedBox(width: 8),
                                if (project.versionName != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.panelLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'v${project.versionName}',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              project.packageName ?? 'unknown.package',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  bottom: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    indicatorColor: AppColors.primaryBlue,
                    labelColor: AppColors.primaryBlue,
                    unselectedLabelColor: AppColors.textSecondary,
                    tabs: [
                      const Tab(text: 'Overview'),
                      const Tab(text: 'Files'),
                      const Tab(text: 'Analysis'),
                      const Tab(text: 'Compatibility'),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Offline Dev'),
                            const SizedBox(width: 4),
                            BetaBadge(type: BetaType.beta),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Simulation'),
                            const SizedBox(width: 4),
                            BetaBadge(type: BetaType.beta),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Testing'),
                            const SizedBox(width: 4),
                            BetaBadge(type: BetaType.beta),
                          ],
                        ),
                      ),
                      const Tab(text: 'Build History'),
                      const Tab(text: 'Settings'),
                    ],
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(context, project),
                _buildFilesTab(context, project),
                _buildAnalysisTab(context, project),
                _buildCompatibilityTab(context, project),
                _buildComingSoonTab('Offline Development', Icons.build_rounded),
                _buildComingSoonTab('Simulation', Icons.videogame_asset_rounded),
                _buildComingSoonTab('Testing', Icons.bug_report_rounded),
                _buildBuildHistoryTab(context, project),
                _buildSettingsTab(context, project),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverviewTab(BuildContext context, ProjectModel project) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Project Information',
          subtitle: 'Basic details about this project',
        ),
        const SizedBox(height: 16),
        PanelCard(
          child: Column(
            children: [
              InfoRow(
                label: 'Project Name',
                value: project.name,
              ),
              InfoRow(
                label: 'Package',
                value: project.packageName ?? 'unknown',
                isMonospace: true,
              ),
              InfoRow(
                label: 'Version',
                value: project.versionName ?? 'N/A',
              ),
              InfoRow(
                label: 'Created',
                value: DateFormat('MMM dd, yyyy HH:mm')
                    .format(project.createdAt),
              ),
              InfoRow(
                label: 'Last Updated',
                value: DateFormat('MMM dd, yyyy HH:mm')
                    .format(project.updatedAt),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(
          title: 'Quick Actions',
          subtitle: 'Common tasks for this project',
        ),
        const SizedBox(height: 16),
        PanelCard(
          child: Column(
            children: [
              LabButton(
                text: 'RUN ANALYSIS',
                icon: Icons.analytics_rounded,
                isFullWidth: true,
                onPressed: () {
                  // TODO: Implement analysis
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Analysis feature coming soon'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              LabButton(
                text: 'START BUILD',
                icon: Icons.build_rounded,
                variant: LabButtonVariant.secondary,
                isFullWidth: true,
                onPressed: () {
                  _tabController.animateTo(7); // Build History tab
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(
          title: 'Files',
          subtitle: 'Imported game files',
        ),
        const SizedBox(height: 16),
        FileInfoTile(
          fileName: project.apkPath.split('/').last,
          fileSize: 'APK',
          type: FileInfoType.apk,
          status: FileInfoStatus.verified,
        ),
        if (project.obbPath != null)
          FileInfoTile(
            fileName: project.obbPath!.split('/').last,
            fileSize: 'OBB',
            type: FileInfoType.obb,
            status: FileInfoStatus.verified,
          ),
        if (project.dataPath != null)
          FileInfoTile(
            fileName: project.dataPath!.split('/').last,
            fileSize: 'DATA',
            type: FileInfoType.gameData,
            status: FileInfoStatus.verified,
          ),
      ],
    );
  }

  Widget _buildFilesTab(BuildContext context, ProjectModel project) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Project Files',
          subtitle: 'All imported files for this project',
        ),
        const SizedBox(height: 16),
        FileInfoTile(
          fileName: project.apkPath.split('/').last,
          fileSize: 'Main APK',
          filePath: project.apkPath,
          type: FileInfoType.apk,
          status: FileInfoStatus.verified,
        ),
        if (project.obbPath != null)
          FileInfoTile(
            fileName: project.obbPath!.split('/').last,
            fileSize: 'OBB File',
            filePath: project.obbPath,
            type: FileInfoType.obb,
            status: FileInfoStatus.verified,
          ),
        if (project.dataPath != null)
          FileInfoTile(
            fileName: project.dataPath!.split('/').last,
            fileSize: 'Game Data',
            filePath: project.dataPath,
            type: FileInfoType.gameData,
            status: FileInfoStatus.verified,
          ),
      ],
    );
  }

  Widget _buildAnalysisTab(BuildContext context, ProjectModel project) {
    if (project.analysis == null) {
      return Center(
        child: EmptyState(
          icon: Icons.analytics_outlined,
          title: 'Not Analyzed',
          description: 'Run analysis to check compatibility and features',
          action: LabButton(
            text: 'RUN ANALYSIS',
            icon: Icons.play_arrow_rounded,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Analysis feature coming soon'),
                ),
              );
            },
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Analysis Results',
          subtitle: 'Detailed analysis of the project',
        ),
        const SizedBox(height: 16),
        PanelCard(
          title: 'Analysis Summary',
          titleIcon: Icons.assessment_rounded,
          child: Column(
            children: [
              InfoRow(
                label: 'Status',
                value: 'COMPLETED',
                valueColor: AppColors.successGreen,
              ),
              InfoRow(
                label: 'Analyzed At',
                value: DateFormat('MMM dd, yyyy HH:mm')
                    .format(project.updatedAt),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompatibilityTab(BuildContext context, ProjectModel project) {
    if (project.analysis == null ||
        !project.analysis!.containsKey('compatibility')) {
      return const Center(
        child: EmptyState(
          icon: Icons.computer_outlined,
          title: 'No Compatibility Data',
          description: 'Run analysis to check offline compatibility',
        ),
      );
    }

    final compatibility = project.analysis!['compatibility'] as String?;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Offline Compatibility Report',
          subtitle: 'Assessment of offline functionality',
        ),
        const SizedBox(height: 16),
        PanelCard(
          title: 'Compatibility Status',
          titleIcon: Icons.check_circle_outline_rounded,
          child: Column(
            children: [
              StatusBadge(
                label: _getCompatibilityLabel(compatibility),
                type: _getCompatibilityType(compatibility),
              ),
              const SizedBox(height: 16),
              const Text(
                'This assessment is based on static analysis of the APK. '
                'Dynamic testing may reveal additional compatibility issues.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComingSoonTab(String title, IconData icon) {
    return Center(
      child: EmptyState(
        icon: icon,
        title: title,
        description: 'This feature is coming in a future version',
        action: BetaBadge(type: BetaType.comingSoon),
      ),
    );
  }

  Widget _buildBuildHistoryTab(BuildContext context, ProjectModel project) {
    return Consumer<BuildService>(
      builder: (context, buildService, _) {
        final builds = buildService.buildHistory
            .where((b) => b.projectId == project.id)
            .toList();

        if (builds.isEmpty) {
          return const EmptyState(
            icon: Icons.build_outlined,
            title: 'No Builds Yet',
            description: 'Build history will appear here after you start a build',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: builds.length,
          itemBuilder: (context, index) {
            final build = builds[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: PanelCard(
                title: 'Build #${index + 1}',
                titleIcon: Icons.build_rounded,
                statusText: build.stage.name.toUpperCase(),
                statusColor: _getBuildStageColor(build.stage),
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Type',
                      value: build.type.name,
                    ),
                    InfoRow(
                      label: 'Started',
                      value: DateFormat('MMM dd, HH:mm')
                          .format(build.startTime),
                    ),
                    if (build.endTime != null)
                      InfoRow(
                        label: 'Completed',
                        value: DateFormat('MMM dd, HH:mm')
                            .format(build.endTime!),
                      ),
                    if (build.outputPath != null)
                      InfoRow(
                        label: 'Output',
                        value: build.outputPath!.split('/').last,
                        isMonospace: true,
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSettingsTab(BuildContext context, ProjectModel project) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Project Settings',
          subtitle: 'Manage project configuration',
        ),
        const SizedBox(height: 16),
        PanelCard(
          title: 'Rename Project',
          titleIcon: Icons.edit_rounded,
          child: Column(
            children: [
              TextField(
                controller: TextEditingController(text: project.name),
                style: const TextStyle(color: AppColors.textWhite),
                decoration: InputDecoration(
                  labelText: 'Project Name',
                  labelStyle: const TextStyle(color: AppColors.textSecondary),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: AppColors.primaryBlue, width: 2),
                  ),
                  filled: true,
                  fillColor: AppColors.panelLight,
                ),
              ),
              const SizedBox(height: 16),
              LabButton(
                text: 'RENAME',
                icon: Icons.check_rounded,
                isFullWidth: true,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Rename feature coming soon'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PanelCard(
          title: 'Delete Project',
          titleIcon: Icons.delete_rounded,
          statusText: 'DANGER',
          statusColor: AppColors.errorRed,
          child: Column(
            children: [
              const Text(
                'Once you delete a project, there is no going back. '
                'Please be certain.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              LabButton(
                text: 'DELETE PROJECT',
                icon: Icons.delete_forever_rounded,
                variant: LabButtonVariant.danger,
                isFullWidth: true,
                onPressed: () => _showDeleteDialog(context, project),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context, ProjectModel project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text(
          'Delete Project',
          style: TextStyle(color: AppColors.textWhite),
        ),
        content: Text(
          'Are you sure you want to delete "${project.name}"? '
          'This action cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await context.read<ProjectService>().deleteProject(project.id);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Project deleted'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
              }
            },
            child: const Text(
              'DELETE',
              style: TextStyle(color: AppColors.errorRed),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.created:
        return 'IMPORTED';
      case ProjectStatus.analyzing:
        return 'ANALYZING';
      case ProjectStatus.analyzed:
        return 'ANALYZED';
      case ProjectStatus.building:
        return 'BUILDING';
      case ProjectStatus.built:
        return 'READY FOR DEVELOPMENT';
      case ProjectStatus.exporting:
        return 'EXPORTING';
      case ProjectStatus.exported:
        return 'COMPLETED';
      case ProjectStatus.failed:
        return 'FAILED';
    }
  }

  StatusType _getStatusType(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.created:
        return StatusType.imported;
      case ProjectStatus.analyzing:
        return StatusType.running;
      case ProjectStatus.analyzed:
        return StatusType.analyzed;
      case ProjectStatus.building:
        return StatusType.building;
      case ProjectStatus.built:
        return StatusType.ready;
      case ProjectStatus.exporting:
        return StatusType.running;
      case ProjectStatus.exported:
        return StatusType.completed;
      case ProjectStatus.failed:
        return StatusType.failed;
    }
  }

  String _getCompatibilityLabel(String? compat) {
    switch (compat) {
      case 'compatible':
        return 'COMPATIBLE';
      case 'partially_compatible':
        return 'PARTIALLY COMPATIBLE';
      case 'incompatible':
        return 'INCOMPATIBLE';
      default:
        return 'UNKNOWN';
    }
  }

  StatusType _getCompatibilityType(String? compat) {
    switch (compat) {
      case 'compatible':
        return StatusType.compatible;
      case 'partially_compatible':
        return StatusType.partiallyCompatible;
      case 'incompatible':
        return StatusType.notSupported;
      default:
        return StatusType.incomplete;
    }
  }

  Color _getBuildStageColor(BuildStage stage) {
    switch (stage) {
      case BuildStage.completed:
        return AppColors.successGreen;
      case BuildStage.failed:
        return AppColors.errorRed;
      case BuildStage.cancelled:
        return AppColors.textSecondary;
      default:
        return AppColors.primaryBlue;
    }
  }
}