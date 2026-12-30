import '../../../../api_providers/json_api.dart';

/// Same product endpoints as the website's dropshipper panel.
class ProductsDropshipperRepository {
  const ProductsDropshipperRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → a page of products: {data, current_page, last_page, total}
  Future<ApiReply> products({
    required int page,
    int? categoryId,
    String search = '',
    bool featured = false,
  }) => _api.send(
    'GET',
    'products/category/wise',
    query: {
      'page': '$page',
      if (categoryId != null) 'category_id': '$categoryId',
      if (search.isNotEmpty) 'search': search,
      if (featured) 'featured': '1',
    },
  );

  /// → the tree, every node with `children`
  Future<ApiReply> categories() => _api.send('GET', 'categories/with-children');

  /// Also counts as a view of the product.
  Future<ApiReply> details(int id, int userId) => _api.send(
    'GET',
    'products/details/$id',
    query: {'reseller_id': '$userId'},
  );

  /// → {text_contents}
  Future<ApiReply> captions(int id) =>
      _api.send('GET', 'social-media-text-contents/product/$id');

  /// → {qas}
  Future<ApiReply> questions(int id) =>
      _api.send('GET', 'product-assistant-qas/product/$id');

  /// The answer has `items` beside, not inside, `data`.
  Future<ApiReply> favourites(int userId) =>
      _api.send('GET', 'wishlists/list/$userId');

  /// The answer has the new row in `wishlist`.
  Future<ApiReply> addFavourite(int productId, int userId) => _api.send(
    'POST',
    'wishlists/add',
    body: {'product_id': productId, 'user_id': userId},
  );

  /// [id] of the wishlist row, not of the product.
  Future<ApiReply> removeFavourite(int id) =>
      _api.send('DELETE', 'wishlists/delete/$id');

  /// → {leaderboard}
  Future<ApiReply> leaderboard(int limit, Map<String, String> range) =>
      _api.send(
        'GET',
        'product-clicks/leaderboard',
        query: {'limit': '$limit', ...range},
      );
}
