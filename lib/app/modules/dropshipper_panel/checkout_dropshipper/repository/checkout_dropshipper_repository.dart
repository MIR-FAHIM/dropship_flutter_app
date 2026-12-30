import '../../../../api_providers/json_api.dart';

/// Same cart and order endpoints as the website.
class CheckoutDropshipperRepository {
  const CheckoutDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /* -------------------------------------------------------------- cart */

  Future<ApiReply> cart(int userId) => _api.send('GET', 'carts/active/$userId');

  /// The same product and variant again adds to its quantity.
  Future<ApiReply> addToCart(Map<String, dynamic> body) =>
      _api.send('POST', 'carts/items/add', body: body);

  Future<ApiReply> setQty(int itemId, int qty) =>
      _api.send('PUT', 'carts/items/update/$itemId', body: {'qty': qty});

  Future<ApiReply> removeItem(int itemId) =>
      _api.send('DELETE', 'carts/items/delete/$itemId');

  Future<ApiReply> setNote(int itemId, String note) =>
      _api.send('PATCH', 'carts/items/note/$itemId', body: {'note': note});

  /* ---------------------------------------------------------- delivery */

  Future<ApiReply> divisions() => _api.send('GET', 'address/divisions');

  Future<ApiReply> districts(int divisionId) =>
      _api.send('GET', 'address/districts/$divisionId');

  Future<ApiReply> thanas(int districtId) =>
      _api.send('GET', 'address/upazilas/$districtId');

  /// → {charge, zone}. Without [fromDistrictId] the server counts from Dhaka.
  Future<ApiReply> deliveryCharge({
    required int divisionId,
    required int districtId,
    int? fromDistrictId,
  }) => _api.send(
    'GET',
    'deliveries/delivery-charge',
    query: {
      if (fromDistrictId != null) 'vendor_district_id': '$fromDistrictId',
      'customer_district_id': '$districtId',
      'division_id': '$divisionId',
    },
  );

  /* ------------------------------------------------------------- order */

  Future<ApiReply> advanceRule(int userId) => _api.send(
    'GET',
    'orders/check-advance-requirement',
    query: {'user_id': '$userId'},
  );

  /// For the admin report "Checkout Attempts".
  Future<ApiReply> recordAttempt(Map<String, dynamic> body) =>
      _api.send('POST', 'checkout-attempts', body: body);

  /// Waits longer than other requests: the server also sends the SMS and push
  /// messages before it answers.
  Future<ApiReply> placeOrder(Map<String, dynamic> body) => _api.send(
    'POST',
    'orders/checkout',
    body: body,
    timeout: const Duration(seconds: 90),
  );

  /// Newest orders for a customer's phone number.
  Future<ApiReply> ordersFor(int userId, String phone) => _api.send(
    'GET',
    'orders/list/$userId',
    query: {'search': phone, 'per_page': '5'},
  );
}
