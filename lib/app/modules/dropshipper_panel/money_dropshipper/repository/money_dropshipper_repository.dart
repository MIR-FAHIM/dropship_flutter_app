import '../../../../api_providers/json_api.dart';

/// Same money endpoints as the website.
class MoneyDropshipperRepository {
  const MoneyDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → {balance, available_balance, pending_reserved, hire_locked, credit,
  /// debit, items: {data, total, last_page}}
  Future<ApiReply> transactions(int userId, {int page = 1, int perPage = 20}) =>
      _api.send(
        'GET',
        'transactions/reseller',
        query: {
          'reseller_id': '$userId',
          'page': '$page',
          'per_page': '$perPage',
        },
      );

  Future<ApiReply> withdrawRequests(int userId) =>
      _api.send('GET', 'withdraws/user/$userId');

  /// Every call makes a new request: never send it again without checking.
  Future<ApiReply> withdraw(Map<String, dynamic> body) =>
      _api.send('POST', 'withdraws/add', body: body);

  /// The server takes each Trx ID only once.
  Future<ApiReply> recharge(Map<String, dynamic> body) =>
      _api.send('POST', 'wallet/topup', body: body);

  /// The methods that are on now: [{method, name, type, value, pay_to}]
  Future<ApiReply> payMethods() => _api.send('GET', 'wallet/topup/methods');

  Future<ApiReply> recharges() => _api.send('GET', 'wallet/topup/my-history');

  /// → {invoices: {data, total, last_page}, summary}
  Future<ApiReply> payoutInvoices(Map<String, String> query) =>
      _api.send('GET', 'dropshipper-payouts', query: query);

  /// [id] is the id or the invoice number.
  Future<ApiReply> payoutInvoice(String id) =>
      _api.send('GET', 'dropshipper-payouts/${Uri.encodeComponent(id)}');

  Future<ApiReply> completedOrders(int userId, int page) => _api.send(
    'GET',
    'orders/completed/$userId',
    query: {'page': '$page', 'per_page': '100'},
  );
}
