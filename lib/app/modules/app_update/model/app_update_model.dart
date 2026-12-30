enum AppUpdateType { none, optional, force }

class AppUpdateModel {
  const AppUpdateModel({
    required this.type,
    this.latestVersion = '',
    this.latestBuild = 0,
    this.title = '',
    this.releaseNotes = '',
    this.storeUrl = '',
  });

  static const none = AppUpdateModel(type: AppUpdateType.none);

  factory AppUpdateModel.fromResponse(dynamic response) {
    if (response is! Map || response['status'] != 'success') return none;
    final data = response['data'];
    if (data is! Map) return none;
    final type = switch (data['update_type']?.toString()) {
      'force' => AppUpdateType.force,
      'optional' => AppUpdateType.optional,
      _ => AppUpdateType.none,
    };
    final storeUrl = data['store_url']?.toString() ?? '';
    if (type == AppUpdateType.none) return none;
    final build = data['latest_build'];
    return AppUpdateModel(
      type: type,
      latestVersion: data['latest_version']?.toString() ?? '',
      latestBuild: build is num ? build.toInt() : int.tryParse('$build') ?? 0,
      title: data['title']?.toString() ?? '',
      releaseNotes: data['release_notes']?.toString() ?? '',
      storeUrl: storeUrl,
    );
  }

  final AppUpdateType type;
  final String latestVersion;
  final int latestBuild;
  final String title;
  final String releaseNotes;
  final String storeUrl;

  /// Uses [fallback] when the admin gave no link.
  AppUpdateModel withStoreUrl(String fallback) => storeUrl.isNotEmpty
      ? this
      : AppUpdateModel(
          type: type,
          latestVersion: latestVersion,
          latestBuild: latestBuild,
          title: title,
          releaseNotes: releaseNotes,
          storeUrl: fallback,
        );

  bool get isForce => type == AppUpdateType.force;
}
