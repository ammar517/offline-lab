enum ProjectStatus {
  created,
  analyzing,
  analyzed,
  building,
  built,
  exporting,
  exported,
  failed,
}

enum CompatibilityResult {
  compatible,
  partiallyCompatible,
  incompatible,
  unknown,
}

class ProjectModel {
  final String id;
  final String name;
  final String apkPath;
  final String? obbPath;
  final String? dataPath;
  final String? packageName;
  final String? versionName;
  final int? versionCode;
  final String? architecture;
  final int? minSdkVersion;
  final ProjectStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? analysis;

  const ProjectModel({
    required this.id,
    required this.name,
    required this.apkPath,
    this.obbPath,
    this.dataPath,
    this.packageName,
    this.versionName,
    this.versionCode,
    this.architecture,
    this.minSdkVersion,
    this.status = ProjectStatus.created,
    required this.createdAt,
    required this.updatedAt,
    this.analysis,
  });

  ProjectModel copyWith({
    String? id,
    String? name,
    String? apkPath,
    String? obbPath,
    String? dataPath,
    String? packageName,
    String? versionName,
    int? versionCode,
    String? architecture,
    int? minSdkVersion,
    ProjectStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? analysis,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      apkPath: apkPath ?? this.apkPath,
      obbPath: obbPath ?? this.obbPath,
      dataPath: dataPath ?? this.dataPath,
      packageName: packageName ?? this.packageName,
      versionName: versionName ?? this.versionName,
      versionCode: versionCode ?? this.versionCode,
      architecture: architecture ?? this.architecture,
      minSdkVersion: minSdkVersion ?? this.minSdkVersion,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      analysis: analysis ?? this.analysis,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'apkPath': apkPath,
      'obbPath': obbPath,
      'dataPath': dataPath,
      'packageName': packageName,
      'versionName': versionName,
      'versionCode': versionCode,
      'architecture': architecture,
      'minSdkVersion': minSdkVersion,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'analysis': analysis,
    };
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'] as String,
      name: json['name'] as String,
      apkPath: json['apkPath'] as String,
      obbPath: json['obbPath'] as String?,
      dataPath: json['dataPath'] as String?,
      packageName: json['packageName'] as String?,
      versionName: json['versionName'] as String?,
      versionCode: json['versionCode'] as int?,
      architecture: json['architecture'] as String?,
      minSdkVersion: json['minSdkVersion'] as int?,
      status: ProjectStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ProjectStatus.created,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      analysis: json['analysis'] as Map<String, dynamic>?,
    );
  }
}