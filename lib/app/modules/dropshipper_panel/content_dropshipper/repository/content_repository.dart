import '../../../../api_providers/json_api.dart';

class ContentRepository {
  const ContentRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  /// → a page of posts. Without the user the own reactions are left out.
  Future<ApiReply> posts({
    required int page,
    required String search,
    required int userId,
  }) => _api.send(
    'GET',
    'feed-posts',
    query: {
      'page': '$page',
      'per_page': '20',
      'user_id': '$userId',
      if (search.isNotEmpty) 'search': search,
    },
  );

  /// The same reaction again takes it away. → {user_reaction, reactions_count}
  Future<ApiReply> react(int post, String type, int userId) => _api.send(
    'POST',
    'feed-posts/$post/react',
    body: {'type': type, 'user_id': userId},
  );

  Future<ApiReply> comments(int post) =>
      _api.send('GET', 'feed-posts/$post/comments');

  Future<ApiReply> addComment(int post, String text, int userId, {int? to}) =>
      _api.send(
        'POST',
        'feed-posts/$post/comments',
        body: {'comment': text, 'user_id': userId, 'parent_id': ?to},
      );

  Future<ApiReply> deleteComment(int id) =>
      _api.send('DELETE', 'feed-posts/comments/$id');

  Future<ApiReply> pages(int userId) =>
      _api.send('GET', 'facebook/pages', query: {'user_id': '$userId'});

  /// Facebook answers slowly.
  Future<ApiReply> shareToPage(int post, int page, String caption) => _api.send(
    'POST',
    'feed-posts/$post/share-to-page',
    body: {'facebook_page_id': page, 'custom_caption': caption},
    timeout: const Duration(seconds: 90),
  );
}
