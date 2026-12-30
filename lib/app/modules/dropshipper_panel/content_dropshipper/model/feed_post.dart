import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart' show uploadUrl;

/// A ready Facebook post from our team: text and photos to use.
class FeedPost {
  FeedPost.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      author = _or(asMap(json['admin'])['name'], 'ResellerBrain'),
      title = _or(json['title'], ''),
      text = _or(json['content'], ''),
      photos = [
        if (json['images'] case final List images)
          for (final image in images) ?_photo(image),
      ],
      productId = int.tryParse('${asMap(json['product'])['id']}'),
      productName = _or(asMap(json['product'])['name'], ''),
      productSku = _or(asMap(json['product'])['sku'], ''),
      productPrice = _price(asMap(json['product'])),
      created = json['created_at'],
      shares = asNumber(json['shares_count']).toInt() {
    reaction.value = Reaction.of(json['user_reaction']);
    likes.value = asNumber(json['likes_count']).toInt();
    comments.value = asNumber(json['comments_count']).toInt();
  }

  final int id;
  final String author;
  final String title;
  final String text;
  final List<String> photos;
  final int? productId;
  final String productName;
  final String productSku;

  /// 0 when the API does not say.
  final num productPrice;
  final dynamic created;
  final int shares;

  /// The dropshipper's own.
  final reaction = Rxn<Reaction>();
  final likes = 0.obs;
  final comments = 0.obs;

  static String _or(dynamic value, String other) {
    final text = '${value ?? ''}'.trim();
    return text.isEmpty ? other : text;
  }

  static num _price(Map<String, dynamic> product) {
    final admin = asNumber(product['admin_price']);
    return admin > 0 ? admin : asNumber(product['unit_price']);
  }

  /// A text, {url} or {file_name}.
  static String? _photo(dynamic image) => image is String
      ? uploadUrl({'file_name': image})
      : uploadUrl({
          ...asMap(image),
          if (asMap(image)['url'] != null) 'external_link': asMap(image)['url'],
        });
}

enum Reaction {
  like('Like', '👍'),
  love('Love', '❤️'),
  care('Care', '🤗'),
  haha('Haha', '😂'),
  wow('Wow', '😮'),
  sad('Sad', '😢'),
  angry('Angry', '😡');

  const Reaction(this.label, this.emoji);

  final String label;
  final String emoji;

  static Reaction? of(dynamic name) =>
      values.firstWhereOrNull((reaction) => reaction.name == name);
}

class FeedComment {
  FeedComment.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      userId = asNumber(json['user_id']).toInt(),
      author = FeedPost._or(asMap(json['user'])['name'], 'Dropshipper'),
      isAdmin = _admins.contains(
        '${asMap(json['user'])['user_type'] ?? asMap(json['user'])['role']}'
            .toLowerCase(),
      ),
      text = '${json['comment'] ?? ''}',
      created = json['created_at'],
      replies = asRows(json['replies']).map(FeedComment.fromJson).toList();

  static const _admins = {'admin', 'superadmin', 'product manager'};

  final int id;
  final int userId;
  final String author;

  /// Someone of our team.
  final bool isAdmin;
  final String text;
  final dynamic created;
  final List<FeedComment> replies;
}

/// A connected Facebook page.
class FeedPage {
  FeedPage.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = [
        '${json['page_name'] ?? 'Facebook page'}',
        if ('${json['category'] ?? ''}'.isNotEmpty) '(${json['category']})',
      ].join(' ');

  final int id;
  final String name;
}

/// 5m, 3h, 2d, then the date.
String timeAgo(dynamic value) {
  final date = DateTime.tryParse('${value ?? ''}');
  if (date == null) return '';
  final passed = DateTime.now().difference(date);
  if (passed.inMinutes < 1) return 'Just now';
  if (passed.inHours < 1) return '${passed.inMinutes}m';
  if (passed.inDays < 1) return '${passed.inHours}h';
  if (passed.inDays < 7) return '${passed.inDays}d';
  return shortDateTime(value).split(',').first;
}
