import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/info_row.dart';
import '../../widgets/section_header.dart';
import '../../services/file_processor_service.dart';
import '../../services/project_service.dart';
import '../../services/task_service.dart';
import '../../services/storage_service.dart';
import '../../services/log_service.dart';
import '../../models/task_model.dart';
import 'widgets/file_info_tile.dart';

class NewProjectScreen extends StatefulWidget {
  const NewProjectScreen({super.key});

  @override
  State<NewProjectScreen> createState() => _NewProjectScreenState();
}

class _NewProjectScreenState extends State<NewProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _projectNameController = TextEditingController();
  final _packageController = TextEditingController();
  final _sourceVersionController = TextEditingController();
  final _notesController = TextEditingController();

  String? _apkPath;
  String? _apkFileName;
  int _apkFileSize = 0;
  ApkMetadata? _apkMetadata;
  FileHashResult? _apkHash;

  List<_SelectedFile> _obbFiles = [];
  List<_SelectedFile> _gameDataFiles = [];

  bool _isLoading = false;
  bool _isReadingMetadata = false;

  @override
  void dispose() {
    _projectNameController.dispose();
    _packageController.dispose();
    _sourceVersionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickApk() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['apk'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      if (file.path != null) {
        setState(() {
          _isReadingMetadata = true;
          _apkPath = file.path;
          _apkFileName = file.name;
          _apkFileSize = file.size;
          _apkMetadata = null;
          _apkHash = null;
        });

        // Read metadata and hash
        final fileProcessor = context.read<FileProcessorService>();
        try {
          final metadata = await fileProcessor.readApkMetadata(file.path!);
          final hash = await fileProcessor.computeFileHash(file.path!);

          setState(() {
            _apkMetadata = metadata;
            _apkHash = hash;
            _isReadingMetadata = false;

            // Auto-fill fields
            if (_projectNameController.text.isEmpty) {
              _projectNameController.text = file.name.replaceAll('.apk', '');
            }
            if (_packageController.text.isEmpty) {
              _packageController.text = metadata.packageName;
            }
          });
        } catch (e) {
          setState(() => _isReadingMetadata = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error reading APK: $e'),
                backgroundColor: AppColors.errorRed,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _pickObbFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['obb'],
      allowMultiple: true,
    );

    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _obbFiles = result.files
            .where((f) => f.path != null)
            .map((f) => _SelectedFile(
                  name: f.name,
                  path: f.path!,
                  size: f.size,
                  type: FileInfoType.obb,
                  status: FileInfoStatus.selected,
                ))
            .toList();
      });
    }
  }

  Future<void> _pickObbFolder() async {
    final result = await FilePicker.platform.getDirectoryPath();

    if (result != null) {
      final dir = Directory(result);
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.obb'));

      setState(() {
        _obbFiles = files
            .map((f) => _SelectedFile(
                  name: f.path.split('/').last,
                  path: f.path,
                  size: f.lengthSync(),
                  type: FileInfoType.obb,
                  status: FileInfoStatus.selected,
                ))
            .toList();
      });
    }
  }

  Future<void> _pickGameData() async {
    final result = await FilePicker.platform.getDirectoryPath();

    if (result != null) {
      final dir = Directory(result);
      final files = dir.listSync().whereType<File>();

      setState(() {
        _gameDataFiles = files
            .map((f) => _SelectedFile(
                  name: f.path.split('/').last,
                  path: f.path,
                  size: f.lengthSync(),
                  type: FileInfoType.gameData,
                  status: FileInfoStatus.selected,
                ))
            .toList();
      });
    }
  }

  Future<void> _importProject() async {
    if (!_formKey.currentState!.validate()) return;
    if (_apkPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an APK file'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final taskService = context.read<TaskService>();
      final projectService = context.read<ProjectService>();
      final storageService = context.read<StorageService>();
      final logService = context.read<LogService>();

      // Check storage
      final totalSize = _apkFileSize +
          _obbFiles.fold<int>(0, (sum, f) => sum + f.size) +
          _gameDataFiles.fold<int>(0, (sum, f) => sum + f.size);

      final hasSpace = await storageService.hasEnoughSpace(totalSize * 2);
      if (!hasSpace) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Not enough storage space'),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Create import task
      final taskId = taskService.createTask(
        'Import: ${_projectNameController.text}',
        TaskCategory.import,
        totalSize,
      );

      taskService.updateProgress(taskId, 0.3, 'Creating project...');

      // Create project
      final project = await projectService.createProject(
        name: _projectNameController.text,
        apkPath: _apkPath!,
        obbPath: _obbFiles.isNotEmpty ? _obbFiles.first.path : null,
        dataPath:
            _gameDataFiles.isNotEmpty ? _gameDataFiles.first.path : null,
        packageName: _packageController.text.isNotEmpty
            ? _packageController.text
            : _apkMetadata?.packageName,
        versionName: _sourceVersionController.text.isNotEmpty
            ? _sourceVersionController.text
            : _apkMetadata?.versionName,
        versionCode: _apkMetadata?.versionCode,
      );

      taskService.updateProgress(taskId, 0.7, 'Finalizing import...');

      logService.logSuccess(
        'Project',
        'import_completed',
        'Project "${project.name}" imported successfully',
      );

      taskService.completeTask(taskId);

      if (mounted) {
        Navigator.of(context).popAndPushNamed(
          '/project-detail',
          arguments: project.id,
        );
      }
    } catch (e) {
      logService.logError('Project', 'import_failed', 'Failed to import: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.panel,
        foregroundColor: AppColors.textWhite,
        title: const Text('CREATE NEW PROJECT'),
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(color: AppColors.border, height: 1),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionHeader(
              title: 'Import your game files',
              subtitle:
                  'Import your game files and initialize a new workspace.',
            ),
            const SizedBox(height: 24),

            // Section A: Main APK File
            _buildApkSection(),
            const SizedBox(height: 16),

            // Section B: Additional Game Data (OBB)
            _buildObbSection(),
            const SizedBox(height: 16),

            // Section C: Game Data Directory
            _buildGameDataSection(),
            const SizedBox(height: 16),

            // Section D: Project Information
            _buildProjectInfoSection(),
            const SizedBox(height: 16),

            // Section E: Import Summary
            if (_apkPath != null) _buildImportSummary(),
            const SizedBox(height: 24),

            // Bottom buttons
            Row(
              children: [
                Expanded(
                  child: LabButton(
                    text: 'BACK',
                    variant: LabButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: LabButton(
                    text: 'IMPORT PROJECT',
                    icon: Icons.file_download_rounded,
                    isLoading: _isLoading,
                    onPressed: _apkPath != null ? _importProject : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildApkSection() {
    return PanelCard(
      title: 'MAIN APK FILE',
      titleIcon: Icons.android_rounded,
      statusText: _apkPath != null ? 'SELECTED' : 'REQUIRED',
      statusColor: _apkPath != null
          ? AppColors.successGreen
          : AppColors.warningOrange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_apkPath == null) ...[
            const Text(
              'Select the main APK file for your game',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 16),
            LabButton(
              text: 'SELECT APK',
              icon: Icons.file_upload_rounded,
              isFullWidth: true,
              onPressed: _pickApk,
            ),
          ] else ...[
            FileInfoTile(
              fileName: _apkFileName!,
              fileSize: _formatFileSize(_apkFileSize),
              type: FileInfoType.apk,
              status: _apkMetadata?.isValid == true
                  ? FileInfoStatus.verified
                  : FileInfoStatus.pending,
              onRemove: () {
                setState(() {
                  _apkPath = null;
                  _apkFileName = null;
                  _apkFileSize = 0;
                  _apkMetadata = null;
                  _apkHash = null;
                });
              },
            ),
            if (_isReadingMetadata) ...[
              const SizedBox(height: 12),
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Reading APK metadata...',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ] else if (_apkMetadata != null) ...[
              const SizedBox(height: 16),
              InfoRow(
                label: 'Package Name',
                value: _apkMetadata!.packageName,
                isMonospace: true,
              ),
              InfoRow(
                label: 'Version Name',
                value: _apkMetadata!.versionName,
              ),
              InfoRow(
                label: 'Version Code',
                value: _apkMetadata!.versionCode.toString(),
              ),
              if (_apkHash != null)
                InfoRow(
                  label: 'File Integrity',
                  value: '${_apkHash!.algorithm} ✓',
                  valueColor: AppColors.successGreen,
                ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildObbSection() {
    return PanelCard(
      title: 'ADDITIONAL GAME DATA (OBB)',
      titleIcon: Icons.storage_rounded,
      statusText: _obbFiles.isNotEmpty ? '${_obbFiles.length} FILES' : 'OPTIONAL',
      statusColor: _obbFiles.isNotEmpty
          ? AppColors.successGreen
          : AppColors.textSecondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add OBB files if your game requires them',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: LabButton(
                  text: 'SELECT OBB',
                  icon: Icons.file_upload_rounded,
                  variant: LabButtonVariant.secondary,
                  onPressed: _pickObbFiles,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LabButton(
                  text: 'SELECT OBB FOLDER',
                  icon: Icons.folder_open_rounded,
                  variant: LabButtonVariant.secondary,
                  onPressed: _pickObbFolder,
                ),
              ),
            ],
          ),
          if (_obbFiles.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...(_obbFiles.map((file) => FileInfoTile(
                  fileName: file.name,
                  fileSize: _formatFileSize(file.size),
                  type: file.type,
                  status: file.status,
                  onRemove: () {
                    setState(() {
                      _obbFiles.removeWhere((f) => f.path == file.path);
                    });
                  },
                )),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGameDataSection() {
    return PanelCard(
      title: 'GAME DATA DIRECTORY',
      titleIcon: Icons.folder_open_rounded,
      statusText: _gameDataFiles.isNotEmpty
          ? '${_gameDataFiles.length} FILES'
          : 'OPTIONAL',
      statusColor: _gameDataFiles.isNotEmpty
          ? AppColors.successGreen
          : AppColors.textSecondary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add additional game data files (assets, resources, etc.)',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 16),
          LabButton(
            text: 'SELECT GAME DATA',
            icon: Icons.folder_rounded,
            variant: LabButtonVariant.secondary,
            isFullWidth: true,
            onPressed: _pickGameData,
          ),
          if (_gameDataFiles.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...(_gameDataFiles.map((file) => FileInfoTile(
                  fileName: file.name,
                  fileSize: _formatFileSize(file.size),
                  type: file.type,
                  status: file.status,
                  onRemove: () {
                    setState(() {
                      _gameDataFiles.removeWhere((f) => f.path == file.path);
                    });
                  },
                )),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProjectInfoSection() {
    return PanelCard(
      title: 'PROJECT INFORMATION',
      titleIcon: Icons.info_outline_rounded,
      child: Column(
        children: [
          TextFormField(
            controller: _projectNameController,
            style: const TextStyle(color: AppColors.textWhite),
            decoration: _inputDecoration('Project Name'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Project name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _packageController,
            style: const TextStyle(color: AppColors.textWhite),
            decoration: _inputDecoration('Package Identifier'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Package identifier is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _sourceVersionController,
            style: const TextStyle(color: AppColors.textWhite),
            decoration: _inputDecoration('Source Version (optional)'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _notesController,
            style: const TextStyle(color: AppColors.textWhite),
            decoration: _inputDecoration('Project Notes (optional)'),
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildImportSummary() {
    final totalSize = _apkFileSize +
        _obbFiles.fold<int>(0, (sum, f) => sum + f.size) +
        _gameDataFiles.fold<int>(0, (sum, f) => sum + f.size);

    return PanelCard(
      title: 'IMPORT SUMMARY',
      titleIcon: Icons.summarize_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FileInfoTile(
            fileName: _apkFileName ?? 'APK',
            fileSize: _formatFileSize(_apkFileSize),
            type: FileInfoType.apk,
            status: FileInfoStatus.verified,
          ),
          if (_obbFiles.isNotEmpty)
            ..._obbFiles.map((file) => FileInfoTile(
                  fileName: file.name,
                  fileSize: _formatFileSize(file.size),
                  type: file.type,
                  status: FileInfoStatus.selected,
                )),
          if (_gameDataFiles.isNotEmpty)
            ..._gameDataFiles.map((file) => FileInfoTile(
                  fileName: file.name,
                  fileSize: _formatFileSize(file.size),
                  type: file.type,
                  status: FileInfoStatus.selected,
                )),
          const SizedBox(height: 16),
          const Divider(color: AppColors.border),
          const SizedBox(height: 16),
          InfoRow(
            label: 'Total Files',
            value: '${1 + _obbFiles.length + _gameDataFiles.length}',
          ),
          InfoRow(
            label: 'Total Size',
            value: _formatFileSize(totalSize),
            valueColor: AppColors.primaryBlue,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.panelLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.cyan,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'APK: REQUIRED  •  OBB: OPTIONAL  •  GAME DATA: OPTIONAL\n'
                    'Missing OBB/files may impact analysis quality',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.errorRed),
      ),
      filled: true,
      fillColor: AppColors.panelLight,
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class _SelectedFile {
  final String name;
  final String path;
  final int size;
  final FileInfoType type;
  final FileInfoStatus status;

  _SelectedFile({
    required this.name,
    required this.path,
    required this.size,
    required this.type,
    required this.status,
  });
}