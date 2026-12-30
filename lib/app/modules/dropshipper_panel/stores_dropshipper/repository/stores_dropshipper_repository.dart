import '../../../../api_providers/json_api.dart';

class StoresDropshipperRepository {
  const StoresDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// Working vendors with more than one product.
  Future<ApiReply> stores() => _api.send('GET', 'vendors/stores');

  /// → a page of products
  Future<ApiReply> products(int storeId, int page) =>
      _api.send('GET', 'vendors/products/$storeId', query: {'page': '$page'});
}
