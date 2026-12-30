import '../../../api_providers/json_api.dart';

/// What the dropshipper panel's frame shows: balance, cart, bell.
class RootDropshipperRepository {
  const RootDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → {balance: {balance}}
  Future<ApiReply> balance(int userId) =>
      _api.send('GET', 'users/getBalance/$userId');

  /// → {total_items}
  Future<ApiReply> cart(int userId) => _api.send('GET', 'carts/active/$userId');

  /// Their own updates only (never admin alerts) → {notifications, summary}
  Future<ApiReply> notifications(int userId) => _api.send(
    'GET',
    'notifications/user/$userId',
    query: {'audience': 'user', 'per_page': '5'},
  );

  Future<ApiReply> markRead(int notificationId, int userId) => _api.send(
    'PATCH',
    'notifications/read-unread/$notificationId',
    body: {'is_seen': true, 'user_id': userId},
  );

  Future<ApiReply> markAllRead(int userId) => _api.send(
    'PATCH',
    'notifications/mark-all-read/$userId',
    query: {'audience': 'user'},
  );
}
