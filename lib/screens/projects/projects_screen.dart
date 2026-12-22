import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/lab_button.dart';
import '../../services/project_service.dart';
import '../../services/storage_service.dart';
import 'widgets/project_card.dart';
import 'new_project_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    await context.read<ProjectService>().loadState();
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.panel,
        foregroundColor: AppColors.textWhite,
        title: const Text('MY PROJECTS'),
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: AppColors.border, height: 1),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _navigateToNewProject(),
          ),
        ],
      ),
      body: Consumer<ProjectService>(
        builder: (context, projectService, _) {
          final projects = projectService.projects;

          if (projects.isEmpty) {
            return EmptyState(
              icon: Icons.folder_open_rounded,
              title: 'No Projects Yet',
              description:
                  'Create your first project to start converting games to offline mode',
              action: LabButton(
                text: 'CREATE NEW PROJECT',
                icon: Icons.add_rounded,
                onPressed: () => _navigateToNewProject(),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: AppColors.primaryBlue,
            backgroundColor: AppColors.panel,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
                return _buildProjectCard(context, project);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToNewProject(),
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.add_rounded),
        label: const Text('NEW PROJECT'),
      ),
    );
  }

  Widget _buildProjectCard(BuildContext context, dynamic project) {
    final storageService = context.read<StorageService>();

    // Calculate total file size
    int totalSize = 0;
    try {
      // APK size would need to be calculated from file
      // For now, use placeholder
      totalSize = 0;
    } catch (e) {
      // Ignore
    }

    final lastModified =
        DateFormat('MMM dd, yyyy').format(project.updatedAt);

    return ProjectCard(
      project: project,
      totalFileSize: storageService.formatFileSize(totalSize),
      lastModified: lastModified,
      onTap: () {
        Navigator.of(context).pushNamed(
          '/project-detail',
          arguments: project.id,
        );
      },
    );
  }

  void _navigateToNewProject() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const NewProjectScreen(),
      ),
    );
  }
}