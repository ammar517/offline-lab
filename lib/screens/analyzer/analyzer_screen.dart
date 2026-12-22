import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/panel_card.dart';
import '../../widgets/lab_button.dart';
import '../../widgets/section_header.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/progress_indicator.dart';
import '../../services/analyzer_service.dart';
import '../../services/project_service.dart';
import '../../models/project_model.dart';

class AnalyzerScreen extends StatefulWidget {
  final String projectId;
  const AnalyzerScreen({Key? key, required this.projectId}) : super(key: key);

  @override
  State<AnalyzerScreen> createState() => _AnalyzerScreenState();
}

class _AnalyzerScreenState extends State<AnalyzerScreen> {
  late final AnalyzerService _analyzerService;
  AnalysisResult? _result;
  double _progress = 0.0;
  bool _isAnalyzing = false;
  String _currentStage = '';

  @override
  void initState() {
    super.initState();
    final projectService = context.read<ProjectService>();
    _analyzerService = AnalyzerService(projectService);
  }

  final _modules = [
    _ModuleInfo('PACKAGE INSPECTOR', Icons.inventory, 'APK package structure inspection'),
    _ModuleInfo('ENGINE DETECTOR', Icons.memory, 'Unity, Unreal, Godot engine detection'),
    _ModuleInfo('RESOURCE INSPECTOR', Icons.folder_open, 'Resource inventory and listing'),
    _ModuleInfo('DEPENDENCY ANALYZER', Icons.hub, 'Component dependency analysis'),
    _ModuleInfo('STORAGE ANALYZER', Icons.storage, 'File sizes and storage requirements'),
    _ModuleInfo('COMPATIBILITY SCANNER', Icons.compatibility, 'Offline compatibility assessment'),
    _ModuleInfo('REPORT GENERATOR', Icons.assessment, 'Technical analysis report'),
  ];

  Future<void> _runAnalysis() async {
    setState(() {
      _isAnalyzing = true;
      _progress = 0.0;
      _currentStage = 'Starting analysis...';
    });

    try {
      final result = await _analyzerService.analyzeProject(widget.projectId);
      setState(() {
        _result = result;
        _progress = 1.0;
        _isAnalyzing = false;
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _currentStage = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('GAME ANALYSIS ENGINE'),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'ANALYSIS MODULES',
              subtitle: 'Run individual or full analysis',
            ),
            const SizedBox(height: 12),
            ..._modules.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PanelCard(
                    title: m.title,
                    titleIcon: m.icon,
                    child: Text(m.description,
                        style: const TextStyle(color: AppColors.textSecondary)),
                  ),
                )),
            const SizedBox(height: 16),
            if (_isAnalyzing) ...[
              LabProgressIndicator(progress: _progress, stageText: _currentStage),
              const SizedBox(height: 16),
            ],
            if (_result != null) ...[
              PanelCard(
                title: 'ANALYSIS RESULT',
                titleIcon: Icons.check_circle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildResultRow('Compatibility', _getCompatibilityLabel(_result!.compatibility)),
                    _buildResultRow('Engine', _result!.engine.engineName ?? 'Unknown'),
                    _buildResultRow('Total Files', '${_result!.resources.totalFiles}'),
                    _buildResultRow('Total Size', '${_result!.resources.totalSize} bytes'),
                    const SizedBox(height: 8),
                    if (_result!.report.issues.isNotEmpty) ...[
                      const Text('Issues:', style: TextStyle(color: AppColors.warningOrange)),
                      ..._result!.report.issues.map((i) => Padding(
                            padding: const EdgeInsets.only(left: 8, top: 4),
                            child: Text('• $i', style: const TextStyle(color: AppColors.textSecondary)),
                          )),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            LabButton(
              text: _isAnalyzing ? 'ANALYZING...' : 'RUN FULL ANALYSIS',
              onPressed: _isAnalyzing ? null : _runAnalysis,
              isFullWidth: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(color: AppColors.textWhite)),
        ],
      ),
    );
  }

  String _getCompatibilityLabel(CompatibilityResult result) {
    switch (result) {
      case CompatibilityResult.compatible:
        return 'COMPATIBLE';
      case CompatibilityResult.partiallyCompatible:
        return 'PARTIALLY COMPATIBLE';
      case CompatibilityResult.incompatible:
        return 'NOT COMPATIBLE';
      case CompatibilityResult.unknown:
        return 'UNKNOWN';
    }
  }
}

class _ModuleInfo {
  final String title;
  final IconData icon;
  final String description;
  _ModuleInfo(this.title, this.icon, this.description);
}