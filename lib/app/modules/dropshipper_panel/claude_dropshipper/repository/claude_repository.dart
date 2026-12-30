import '../../../../api_providers/json_api.dart';

class ClaudeRepository {
  const ClaudeRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → {address, can_connect, connected, connected_at, last_used_at}
  Future<ApiReply> connection() => _api.send('GET', 'connector/claude');

  Future<ApiReply> disconnect() => _api.send('DELETE', 'connector/claude');
}
