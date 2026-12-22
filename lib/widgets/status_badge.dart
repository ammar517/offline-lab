import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum StatusType {
  // Project statuses
  imported,
  analyzed,
  ready,
  needsAttention,
  building,
  completed,
  failed,
  // Permission statuses
  granted,
  notGranted,
  optional,
  // Compatibility statuses
  compatible,
  partiallyCompatible,
  requiresDev,
  notSupported,
  incomplete,
  // Task statuses
  running,
  paused,
  cancelled,
  pending,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final StatusType type;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
  });

  Color get _color {
    switch (type) {
      case StatusType.imported:
        return AppColors.textSecondary;
      case StatusType.analyzed:
        return AppColors.cyan;
      case StatusType.ready:
        return AppColors.successGreen;
      case StatusType.needsAttention:
        return AppColors.warningOrange;
      case StatusType.building:
        return AppColors.primaryBlue;
      case StatusType.completed:
        return AppColors.successGreen;
      case StatusType.failed:
        return AppColors.errorRed;
      case StatusType.granted:
        return AppColors.successGreen;
      case StatusType.notGranted:
        return AppColors.errorRed;
      case StatusType.optional:
        return AppColors.textSecondary;
      case StatusType.compatible:
        return AppColors.successGreen;
      case StatusType.partiallyCompatible:
        return AppColors.warningOrange;
      case StatusType.requiresDev:
        return AppColors.primaryBlue;
      case StatusType.notSupported:
        return AppColors.errorRed;
      case StatusType.incomplete:
        return AppColors.warningOrange;
      case StatusType.running:
        return AppColors.primaryBlue;
      case StatusType.paused:
        return AppColors.warningOrange;
      case StatusType.cancelled:
        return AppColors.textSecondary;
      case StatusType.pending:
        return AppColors.disabled;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: _color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: _color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: _color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}