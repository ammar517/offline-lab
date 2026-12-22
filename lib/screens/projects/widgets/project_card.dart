import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';
import '../../../models/project_model.dart';
import '../../../widgets/status_badge.dart';

class ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback? onTap;
  final String totalFileSize;
  final String lastModified;

  const ProjectCard({
    super.key,
    required this.project,
    required this.totalFileSize,
    required this.lastModified,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.panel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.games_rounded,
                      size: 24,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          project.packageName ?? 'unknown.package',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontFamily: 'JetBrainsMono',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                    size: 24,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.info_outline_rounded,
                    label: 'v${project.versionName ?? "1.0"}',
                  ),
                  const SizedBox(width: 12),
                  _InfoChip(
                    icon: Icons.storage_rounded,
                    label: totalFileSize,
                  ),
                  const Spacer(),
                  _InfoChip(
                    icon: Icons.schedule_rounded,
                    label: lastModified,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  StatusBadge(
                    label: _getStatusLabel(project.status),
                    type: _getStatusType(project.status),
                  ),
                  const SizedBox(width: 8),
                  if (_hasCompatibilityInfo(project))
                    StatusBadge(
                      label: _getCompatibilityLabel(project),
                      type: _getCompatibilityType(project),
                    ),
                ],
              ),
            ],
          ),
        ),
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

  bool _hasCompatibilityInfo(ProjectModel project) {
    return project.analysis != null &&
        project.analysis!.containsKey('compatibility');
  }

  String _getCompatibilityLabel(ProjectModel project) {
    final compat = project.analysis?['compatibility'] as String?;
    switch (compat) {
      case 'compatible':
        return 'COMPATIBLE';
      case 'partially_compatible':
        return 'PARTIAL';
      case 'incompatible':
        return 'INCOMPATIBLE';
      default:
        return 'UNKNOWN';
    }
  }

  StatusType _getCompatibilityType(ProjectModel project) {
    final compat = project.analysis?['compatibility'] as String?;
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
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}