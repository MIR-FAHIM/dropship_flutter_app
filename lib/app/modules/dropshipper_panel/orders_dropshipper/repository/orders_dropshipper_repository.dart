import '../../../../api_providers/json_api.dart';

/// Same order endpoints as the website.
class OrdersDropshipperRepository {
  const OrdersDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → {data, total, last_page, journey_counts: {sections, stages}}
  Future<ApiReply> orders(int userId, Map<String, String> query) =>
      _api.send('GET', 'orders/list/$userId', query: query);

  Future<ApiReply> order(int id) => _api.send('GET', 'orders/details/$id');

  /// → {consignment_id, tracking, events}
  Future<ApiReply> courierEvents(int id) =>
      _api.send('GET', 'orders/$id/courier-events');

  /// The missing part by bKash, or all of it from the wallet. The server
  /// decides the amount and never takes it twice.
  Future<ApiReply> payDeposit(int id, Map<String, dynamic> body) =>
      _api.send('POST', 'orders/$id/pay-advance', body: body);

  /// Public. Sent without the login: the courier's own "not allowed" answer is
  /// passed on, and must not log the dropshipper out.
  Future<ApiReply> track(String consignment) => _api.send(
    'GET',
    'delivery-companies/carrybee/track/${Uri.encodeComponent(consignment)}',
    auth: false,
  );
}
