import '../../../../api_providers/json_api.dart';

class TeamDropshipperRepository {
  const TeamDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  Future<ApiReply> summary() => _api.send('GET', 'seller-team/summary');

  /// → {members, current_page, last_page, total}
  Future<ApiReply> members({required int level, required int page}) =>
      _api.send(
        'GET',
        'seller-team/members',
        query: {'level': '$level', 'page': '$page'},
      );
}
