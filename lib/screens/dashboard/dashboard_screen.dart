import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/beta_badge.dart';
import '../../services/task_service.dart';
import '../../navigation/route_names.dart';
import 'system_status_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildTitleBar(context)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 16),
                  const SystemStatusCard(activeProjectCount: 0),
                  const SizedBox(height: 24),
                  const SectionHeader(
                    title: 'MODULES',
                    subtitle: 'Access all platform capabilities',
                  ),
                  const SizedBox(height: 16),
                  _buildMenuGrid(context),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'OFFLINE LAB',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'ANDROID GAME CONVERSION PLATFORM',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const Spacer(),
          _buildIconButton(Icons.notifications_none_rounded, 'Notifications',
              () {}),
          const SizedBox(width: 4),
          _buildIconButton(Icons.settings_rounded, 'Settings', () {
            Navigator.of(context).pushNamed(RouteNames.settings);
          }),
          const SizedBox(width: 4),
          _buildIconButton(Icons.person_rounded, 'Profile', () {}),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.panelLight,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }

  Widget _buildMenuGrid(BuildContext context) {
    final menuItems = _getMenuItems(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: menuItems.length,
      itemBuilder: (context, index) {
        final item = menuItems[index];
        return _buildMenuCard(
          context,
          icon: item['icon'] as IconData,
          title: item['title'] as String,
          subtitle: item['subtitle'] as String,
          color: item['color'] as Color,
          route: item['route'] as String?,
          isBeta: item['isBeta'] as bool? ?? false,
        );
      },
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    String? route,
    bool isBeta = false,
  }) {
    return PanelCard(
      onTap: () {
        if (route != null) {
          Navigator.of(context).pushNamed(route);
        }
      },
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 22, color: color),
              ),
              const Spacer(),
              if (isBeta) const BetaBadge(type: BetaType.beta),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getMenuItems(BuildContext context) {
    return [
      {
        'icon': Icons.add_circle_rounded,
        'title': 'NEW PROJECT',
        'subtitle': 'Import and create new project',
        'color': AppColors.primaryBlue,
        'route': RouteNames.newProject,
      },
      {
        'icon': Icons.folder_rounded,
        'title': 'MY PROJECTS',
        'subtitle': 'Manage all imported projects',
        'color': AppColors.cyan,
        'route': RouteNames.projects,
      },
      {
        'icon': Icons.analytics_rounded,
        'title': 'GAME ANALYZER',
        'subtitle': 'Analyze APK compatibility',
        'color': AppColors.cyan,
        'route': RouteNames.analyzer,
      },
      {
        'icon': Icons.settings_ethernet_rounded,
        'title': 'OFFLINE ENGINE',
        'subtitle': 'Configure offline conversion',
        'color': AppColors.primaryBlue,
        'route': RouteNames.offlineEngine,
      },
      {
        'icon': Icons.smart_toy_rounded,
        'title': 'AI BOT LAB',
        'subtitle': 'Bot simulation and testing',
        'color': AppColors.cyan,
        'route': RouteNames.botLab,
        'isBeta': true,
      },
      {
        'icon': Icons.build_rounded,
        'title': 'BUILD CENTER',
        'subtitle': 'Build and package projects',
        'color': AppColors.successGreen,
        'route': RouteNames.buildCenter,
      },
      {
        'icon': Icons.list_alt_rounded,
        'title': 'TASK MANAGER',
        'subtitle': 'Monitor running tasks',
        'color': AppColors.warningOrange,
        'route': RouteNames.tasks,
      },
      {
        'icon': Icons.description_rounded,
        'title': 'LOG CENTER',
        'subtitle': 'View system and build logs',
        'color': AppColors.textSecondary,
        'route': RouteNames.logs,
      },
      {
        'icon': Icons.settings_rounded,
        'title': 'SETTINGS',
        'subtitle': 'App configuration',
        'color': AppColors.textSecondary,
        'route': RouteNames.settings,
      },
    ];
  }
}