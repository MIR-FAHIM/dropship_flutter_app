import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart' show uploadUrl;

/// A name in English and Bangla.
typedef TwoNames = (String en, String bn);

/// "Find this product for me": what was asked and what our team answered.
class SourcingRequest {
  SourcingRequest.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = '${json['product_name'] ?? ''}',
      image = uploadUrl({'file_name': json['product_image']}),
      platform = '${json['campaign_platform'] ?? ''}',
      budget = asNumber(json['daily_budget_usd']),
      campaign = '${json['campaign_status'] ?? ''}',
      deadline = json['deadline_at'],
      overdue = json['is_overdue'] == true,
      note = '${json['special_note'] ?? ''}',
      answer = '${json['admin_note'] ?? ''}',
      status = '${json['status'] ?? 'pending'}',
      price = asNumber(json['quoted_price_bdt']),
      productId = int.tryParse('${asMap(json['linked_product'])['id']}'),
      productName = '${asMap(json['linked_product'])['name'] ?? ''}';

  final int id;
  final String name;
  final String? image;
  final String platform;

  /// Dollars a day.
  final num budget;
  final String campaign;
  final dynamic deadline;
  final bool overdue;
  final String note;

  /// What our team wrote.
  final String answer;
  final String status;

  /// With packaging, once it is confirmed.
  final num price;

  /// The product in our list that can be ordered now, or null.
  final int? productId;
  final String productName;

  bool get waiting => status == 'pending' || status == 'checking';

  static const platforms = <String, TwoNames>{
    'facebook_instagram': ('Facebook & Instagram', 'ফেসবুক ও ইনস্টাগ্রাম'),
    'tiktok': ('TikTok Ads', 'টিকটক অ্যাডস'),
    'google_youtube': ('Google / YouTube', 'গুগল / ইউটিউব'),
    'other': ('Other', 'অন্যান্য'),
  };
  static const campaigns = <String, TwoNames>{
    'active': ('🟢 Active / Running', '🟢 চলমান'),
    'upcoming': ('🟡 Upcoming Launch', '🟡 শিগগিরই চালু'),
    'testing': ('🔵 Testing Phase', '🔵 টেস্টিং চলছে'),
  };
  static const deadlines = <String, TwoNames>{
    '2h': ('Within 2 hours', '২ ঘণ্টার মধ্যে'),
    '6h': ('Within 6 hours', '৬ ঘণ্টার মধ্যে'),
    '24h': ('Within 24 hours', '২৪ ঘণ্টার মধ্যে'),
    'days': ('In days', 'কয়েক দিনে'),
    'date': ('By a date', 'নির্দিষ্ট তারিখে'),
  };
  static const statuses = <String, TwoNames>{
    'pending': ('Pending', 'অপেক্ষমান'),
    'checking': ('Checking…', 'যাচাই চলছে…'),
    'confirmed': ('Confirmed', 'কনফার্মড'),
    'rejected': ('Not available', 'পাওয়া যায়নি'),
    'withdrawn': ('Withdrawn', 'প্রত্যাহার'),
  };

  /// The choices above the list.
  static const filters = <String, TwoNames>{
    'all': ('All', 'সব'),
    'open': ('Open', 'চলমান'),
    'confirmed': ('Confirmed', 'কনফার্মড'),
    'rejected': ('Not available', 'পাওয়া যায়নি'),
  };
}
