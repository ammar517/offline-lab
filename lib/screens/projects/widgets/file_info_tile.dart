import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class FileInfoTile extends StatelessWidget {
  final String fileName;
  final String fileSize;
  final String? filePath;
  final FileInfoType type;
  final FileInfoStatus status;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  const FileInfoTile({
    super.key,
    required this.fileName,
    required this.fileSize,
    this.filePath,
    this.type = FileInfoType.apk,
    this.status = FileInfoStatus.verified,
    this.onRemove,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, iconColor) = _getIconForType(type);
    final (statusLabel, statusColor) = _getStatusInfo(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.panelLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            fileSize,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (onRemove != null)
                  GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.errorRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (IconData, Color) _getIconForType(FileInfoType type) {
    switch (type) {
      case FileInfoType.apk:
        return (Icons.android_rounded, AppColors.primaryBlue);
      case FileInfoType.obb:
        return (Icons.storage_rounded, AppColors.cyan);
      case FileInfoType.gameData:
        return (Icons.folder_open_rounded, AppColors.warningOrange);
      case FileInfoType.archive:
        return (Icons.folder_zip_rounded, AppColors.textSecondary);
      case FileInfoType.other:
        return (Icons.insert_drive_file_rounded, AppColors.textSecondary);
    }
  }

  (String, Color) _getStatusInfo(FileInfoStatus status) {
    switch (status) {
      case FileInfoStatus.verified:
        return ('VERIFIED', AppColors.successGreen);
      case FileInfoStatus.pending:
        return ('PENDING', AppColors.warningOrange);
      case FileInfoStatus.error:
        return ('ERROR', AppColors.errorRed);
      case FileInfoStatus.selected:
        return ('SELECTED', AppColors.primaryBlue);
      case FileInfoStatus.missing:
        return ('MISSING', AppColors.textSecondary);
    }
  }
}

enum FileInfoType { apk, obb, gameData, archive, other }

enum FileInfoStatus { verified, pending, error, selected, missing }