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
    // Without a link there is nothing to send the user to.
    if (type == AppUpdateType.none || storeUrl.isEmpty) return none;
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

  bool get isForce => type == AppUpdateType.force;
}
