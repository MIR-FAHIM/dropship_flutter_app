import '../../../../api_providers/json_api.dart';

/// Same endpoints as the website's dropshipper dashboard.
class HomeDropshipperRepository {
  const HomeDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → [products], plus `activity` beside `data`
  Future<ApiReply> campaignProducts() =>
      _api.send('GET', 'me/campaign-products');

  /// [answer]: seen, run, help, running or no.
  Future<ApiReply> answerCampaign(int id, String answer) => _api.send(
    'POST',
    'me/campaign-products/$id/answer',
    body: {'answer': answer},
  );

  /// → {case}
  Future<ApiReply> takeCare() => _api.send('GET', 'me/take-care');

  /// → {completed_orders_count, …}
  Future<ApiReply> advanceRequirement(int userId) => _api.send(
    'GET',
    'orders/check-advance-requirement',
    query: {'user_id': '$userId'},
  );

  Future<ApiReply> notices() => _api.send('GET', 'notices/reseller');

  /// → {leaderboard}
  Future<ApiReply> leaderboard(Map<String, String> range) => _api.send(
    'GET',
    'product-clicks/leaderboard',
    query: {'limit': '5', ...range},
  );

  /// → {delivered_orders, …}
  Future<ApiReply> sellerTeam() => _api.send('GET', 'seller-team/summary');
}
