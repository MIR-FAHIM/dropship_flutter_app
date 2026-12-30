import '../../../../api_providers/json_api.dart';

class FacebookRepository {
  const FacebookRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// Our server asks Facebook, which can answer slowly.
  static const _slow = Duration(seconds: 90);

  /// → {configured, pages: […]}
  Future<ApiReply> pages() => _api.send('GET', 'facebook/my-pages');

  /// → {url: Facebook's login page}
  Future<ApiReply> startConnect() => _api.send('GET', 'facebook/connect/start');

  /// The pages of the Facebook login that just finished. [key] is in the
  /// address Facebook's login came back to. → [{page_id, name, can_post, …}]
  Future<ApiReply> pending(String key) =>
      _api.send('GET', 'facebook/connect/pending/$key');

  /// → the connected pages
  Future<ApiReply> choose(String key, List<String> pages) => _api.send(
    'POST',
    'facebook/connect/pending/$key',
    body: {'page_ids': pages},
  );

  Future<ApiReply> check(int id) =>
      _api.send('POST', 'facebook/my-pages/$id/check', timeout: _slow);

  Future<ApiReply> disconnect(int id) =>
      _api.send('DELETE', 'facebook/my-pages/$id', timeout: _slow);

  /* ------------------------------------------------------------- posts */

  /// → {counts, totals, posts, current_page, last_page}
  Future<ApiReply> posts(int page, String status) => _api.send(
    'GET',
    'facebook/my-posts',
    query: {
      'per_page': '15',
      'page': '$page',
      if (status.isNotEmpty) 'status': status,
    },
  );

  /// Likes, comments and shares fresh from Facebook. → {updated}
  Future<ApiReply> refreshStats() => _api.send(
    'POST',
    'facebook/my-posts/refresh-stats',
    body: {'ids': <int>[]},
    timeout: _slow,
  );

  Future<ApiReply> cancelPost(int id) =>
      _api.send('DELETE', 'facebook/my-posts/$id', timeout: _slow);

  /* ------------------------------------------------------ one product */

  /// → {product, images, pages, limits}
  Future<ApiReply> draft(int product) =>
      _api.send('GET', 'facebook/products/$product/draft');

  Future<ApiReply> publish(int product, Map<String, dynamic> post) => _api.send(
    'POST',
    'facebook/products/$product/publish',
    body: post,
    timeout: const Duration(seconds: 180),
  );
}
