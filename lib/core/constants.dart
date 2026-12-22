class AppConstants {
  AppConstants._();

  static const String appName = 'OFFLINE LAB';
  static const String appVersion = '0.1.0';
  static const String appSubtitle = 'ANDROID GAME CONVERSION PLATFORM';

  // Storage
  static const int chunkSize = 1024 * 1024; // 1MB chunks

  // Build
  static const String defaultBuildOutput = 'offline_lab_build';

  // Supported file extensions
  static const List<String> apkExtensions = ['.apk'];
  static const List<String> obbExtensions = ['.obb'];

  // Task categories for display
  static const Map<String, String> taskCategoryNames = {
    'apkImport': 'APK Import',
    'fileValidation': 'File Validation',
    'gameAnalysis': 'Game Analysis',
    'resourceProcessing': 'Resource Processing',
    'offlineDevelopment': 'Offline Development',
    'botSimulation': 'Bot Simulation',
    'compilation': 'Compilation',
    'apkPackaging': 'APK Packaging',
    'apkExport': 'APK Export',
  };
}