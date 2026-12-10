class AppVersionAdminModel {
  const AppVersionAdminModel({
    required this.id,
    required this.platform,
    required this.versionName,
    required this.buildNumber,
    required this.minSupportedBuild,
    required this.isForceUpdate,
    required this.title,
    required this.releaseNotes,
    required this.storeUrl,
    required this.isActive,
    required this.releasedAt,
  });

  factory AppVersionAdminModel.fromJson(Map<String, dynamic> json) =>
      AppVersionAdminModel(
        id: _int(json['id']),
        platform: json['platform']?.toString() ?? 'android',
        versionName: json['version_name']?.toString() ?? '',
        buildNumber: _int(json['build_number']),
        minSupportedBuild: _int(json['min_supported_build']),
        isForceUpdate: _bool(json['is_force_update']),
        title: json['title']?.toString() ?? '',
        releaseNotes: json['release_notes']?.toString() ?? '',
        storeUrl: json['store_url']?.toString() ?? '',
        isActive: _bool(json['is_active'], defaultValue: true),
        releasedAt: json['released_at']?.toString() ?? '',
      );

  final int id;
  final String platform;
  final String versionName;
  final int buildNumber;
  final int minSupportedBuild;
  final bool isForceUpdate;
  final String title;
  final String releaseNotes;
  final String storeUrl;
  final bool isActive;
  final String releasedAt;
}

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

bool _bool(dynamic value, {bool defaultValue = false}) {
  if (value == null) return defaultValue;
  if (value is bool) return value;
  if (value is num) return value != 0;
  return value.toString() == '1' || value.toString().toLowerCase() == 'true';
}
