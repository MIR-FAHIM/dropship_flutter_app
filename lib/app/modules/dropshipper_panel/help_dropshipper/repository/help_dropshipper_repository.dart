import '../../../../api_providers/json_api.dart';

/// Notifications, notices and support tickets, as on the website.
class HelpDropshipperRepository {
  const HelpDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// Their own updates only (never admin alerts) → {notifications, summary}
  Future<ApiReply> notifications(int userId, Map<String, String> query) =>
      _api.send(
        'GET',
        'notifications/user/$userId',
        query: {'audience': 'user', 'per_page': '20', ...query},
      );

  Future<ApiReply> setSeen(int id, int userId, {required bool seen}) =>
      _api.send(
        'PATCH',
        'notifications/read-unread/$id',
        body: {'is_seen': seen, 'user_id': userId},
      );

  Future<ApiReply> notices(int page) => _api.send(
    'GET',
    'notices/reseller',
    query: {'per_page': '20', 'page': '$page'},
  );

  /// Every ticket of this dropshipper, newest first.
  Future<ApiReply> tickets(int userId) =>
      _api.send('GET', 'support-tickets/user/$userId');

  Future<ApiReply> addTicket(Map<String, dynamic> body) =>
      _api.send('POST', 'support-tickets/add', body: body);

  Future<ApiReply> editTicket(int id, String description) => _api.send(
    'PUT',
    'support-tickets/edit/$id',
    body: {'description': description},
  );

  /// The newest orders, to choose the one a ticket is about.
  Future<ApiReply> orders(int userId) =>
      _api.send('GET', 'orders/list/$userId', query: {'per_page': '50'});
}
