import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

/// A post made from ResellerBrain on one of their pages.
class FbPost {
  FbPost.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      status = '${json['status'] ?? ''}',
      caption = '${json['caption'] ?? ''}',
      photos = asNumber(json['image_count']).toInt(),
      time = json['status'] == 'scheduled'
          ? json['scheduled_at']
          : json['published_at'] ?? json['created_at'],
      error = '${json['error'] ?? ''}',
      likes = asNumber(json['likes']),
      comments = asNumber(json['comments']),
      shares = asNumber(json['shares']),
      url = '${json['post_url'] ?? ''}',
      page = '${asMap(json['page'])['name'] ?? ''}',
      productId = int.tryParse('${asMap(json['product'])['id']}'),
      product = '${asMap(json['product'])['name'] ?? 'পোস্ট'}',
      image = asMap(json['product'])['image'] as String?;

  static const filters = {
    '': 'সব',
    'published': 'পোস্ট হয়েছে',
    'scheduled': 'শিডিউল করা',
    'failed': 'ব্যর্থ',
  };
  static const _names = {
    ...filters,
    'cancelled': 'বাতিল',
    'removed': 'Facebook থেকে মুছে ফেলা',
  };

  final int id;
  final String status;
  final String caption;
  final int photos;

  /// When it was or will be posted.
  final dynamic time;
  final String error;
  final num likes;
  final num comments;
  final num shares;
  final String url;
  final String page;
  final int? productId;
  final String product;
  final String? image;

  bool get scheduled => status == 'scheduled';
  bool get published => status == 'published';
  bool get failed => status == 'failed';

  String get statusName => _names[status] ?? status;
}
