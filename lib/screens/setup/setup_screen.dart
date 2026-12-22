import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../theme/app_colors.dart';
import '../../services/permission_service.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/status_badge.dart';
import '../../navigation/route_names.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const _setupKey = 'setup_complete';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PermissionService>().checkAllPermissions();
    });
  }

  Future<void> _completeSetup() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_setupKey, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(RouteNames.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final permissionService = context.watch<PermissionService>();
    final states = permissionService.permissionStates;
    final canContinue = permissionService.allRequiredGranted;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),
                    _buildHeader(),
                    const SizedBox(height: 28),
                    _buildPermissionCard(
                      icon: Icons.folder_open_rounded,
                      title: 'File Access',
                      description:
                          'APK, OBB, and data file selection for project import.',
                      state: states[PermissionCategory.fileAccess]!,
                      category: PermissionCategory.fileAccess,
                      isRequired: true,
                    ),
                    const SizedBox(height: 14),
                    _buildPermissionCard(
                      icon: Icons.sd_storage_rounded,
                      title: 'Storage Management',
                      description:
                          'Large file handling, temp files, and output management.',
                      state: states[PermissionCategory.storageManagement]!,
                      category: PermissionCategory.storageManagement,
                      isRequired: true,
                    ),
                    const SizedBox(height: 14),
                    _buildPermissionCard(
                      icon: Icons.system_update_alt_rounded,
                      title: 'Installation Access',
                      description:
                          'APK installation on device for testing converted games.',
                      state: states[PermissionCategory.installationAccess]!,
                      category: PermissionCategory.installationAccess,
                      isRequired: false,
                    ),
                    const SizedBox(height: 14),
                    _buildPermissionCard(
                      icon: Icons.notifications_active_rounded,
                      title: 'Notification Access',
                      description:
                          'Long-running task notifications for builds and exports.',
                      state: states[PermissionCategory.notificationAccess]!,
                      category: PermissionCategory.notificationAccess,
                      isRequired: false,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildBottomBar(canContinue),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SYSTEM INITIALIZATION',
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Configure your workspace before starting.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.panelLight,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'You can skip optional permissions and grant them later.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionCard({
    required IconData icon,
    required String title,
    required String description,
    required PermissionState state,
    required PermissionCategory category,
    required bool isRequired,
  }) {
    final permissionService = context.read<PermissionService>();
    final isGranted = state == PermissionState.granted;
    final isOptional = !isRequired;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.panelLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.cyan),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: TextStyle(
                                color: AppColors.textWhite,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isOptional)
                            StatusBadge(
                              label: 'OPTIONAL',
                              type: StatusType.optional,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (!isOptional)
                  StatusBadge(
                    label: isGranted ? 'GRANTED' : 'NOT GRANTED',
                    type: isGranted ? StatusType.granted : StatusType.notGranted,
                  ),
                if (isOptional && isGranted)
                  StatusBadge(
                    label: 'GRANTED',
                    type: StatusType.granted,
                  ),
                const Spacer(),
                LabButton(
                  text: isGranted ? 'GRANTED' : 'GRANT ACCESS',
                  variant: LabButtonVariant.secondary,
                  onPressed: isGranted
                      ? null
                      : () async {
                          await permissionService.requestPermission(category);
                        },
                  icon: isGranted
                      ? Icons.check_rounded
                      : Icons.arrow_forward_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(bool canContinue) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: LabButton(
        text: canContinue ? 'CONTINUE' : 'GRANT REQUIRED PERMISSIONS',
        variant: LabButtonVariant.primary,
        isFullWidth: true,
        onPressed: canContinue ? _completeSetup : null,
        icon: canContinue ? Icons.arrow_forward_rounded : Icons.lock_outline_rounded,
      ),
    );
  }
}