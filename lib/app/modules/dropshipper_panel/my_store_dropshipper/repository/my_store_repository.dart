import '../../../../api_providers/json_api.dart';

class MyStoreRepository {
  const MyStoreRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  static const _profiles = 'reseller-store-profiles';
  static const _pages = 'reseller-product-pages';
  static const _orders = 'landing-page-orders';

  /* ------------------------------------------------------------ profile */

  Future<ApiReply> profile(int userId) =>
      _api.send('GET', '$_profiles/reseller/$userId');

  /// [id] null makes a new one.
  Future<ApiReply> saveProfile(
    int? id,
    Map<String, String> form,
    UploadPicture? logo,
  ) {
    final path = id == null ? '$_profiles/add' : '$_profiles/update/$id';
    return logo == null
        ? _api.send('POST', path, body: form)
        : _api.upload(path, fields: form, fileField: 'logo', picture: logo);
  }

  Future<ApiReply> testPixel(int id, String code) => _api.send(
    'POST',
    '$_profiles/$id/meta-test',
    body: {'test_event_code': code},
  );

  /* ------------------------------------------------------ product pages */

  Future<ApiReply> pages(int userId, int page) => _api.send(
    'GET',
    '$_pages/list',
    query: {'reseller_id': '$userId', 'page': '$page'},
  );

  Future<ApiReply> addPage(Map<String, dynamic> form) =>
      _api.send('POST', '$_pages/add', body: form);

  Future<ApiReply> updatePage(int id, Map<String, dynamic> form) =>
      _api.send('PUT', '$_pages/update/$id', body: form);

  Future<ApiReply> saveDesign(int id, Map<String, dynamic> design) =>
      _api.send('PUT', '$_pages/design/$id', body: design);

  Future<ApiReply> removePage(int id) =>
      _api.send('DELETE', '$_pages/remove/$id');

  /* ------------------------------------------------------------- orders */

  /// The server finds only a whole [code].
  Future<ApiReply> orders(
    int userId,
    int page, {
    required String status,
    required String code,
  }) => _api.send(
    'GET',
    '$_orders/list',
    query: {
      'reseller_id': '$userId',
      'page': '$page',
      if (status.isNotEmpty) 'status': status,
      if (code.isNotEmpty) 'tracking_code': code,
    },
  );

  Future<ApiReply> order(int id) => _api.send('GET', '$_orders/details/$id');

  Future<ApiReply> updateOrder(int id, Map<String, dynamic> form) =>
      _api.send('PUT', '$_orders/update/$id', body: form);

  Future<ApiReply> deleteOrder(int id) =>
      _api.send('DELETE', '$_orders/delete/$id');

  /// Makes a real order of it.
  Future<ApiReply> passOrder(int id) =>
      _api.send('POST', '$_orders/pass-order-to-reseller-brain/$id');
}
