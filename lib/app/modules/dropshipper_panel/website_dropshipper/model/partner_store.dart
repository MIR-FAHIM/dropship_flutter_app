/// The dropshipper's own website, connected through the partner API.
class PartnerStore {
  PartnerStore.fromJson(Map<String, dynamic> json)
    : name = _text(json['store_name']),
      domain = _text(json['store_domain']),
      url = _text(json['store_url']),
      webhook = _text(json['webhook_url']),
      active = json['is_active'] != false && json['is_active'] != 0,
      lastSync = json['last_sync_at'],
      key = _text(json['api_key']),
      secret = _text(json['api_secret']),
      webhookSecret = _text(json['webhook_secret']);

  static String _text(dynamic value) => value?.toString() ?? '';

  final String name;
  final String domain;
  final String url;

  /// Where our server tells about order changes. May be empty.
  final String webhook;
  final bool active;

  /// Their website's last request, null before the first.
  final dynamic lastSync;

  final String key;
  final String secret;
  final String webhookSecret;
}
