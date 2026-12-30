import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart' show uploadUrl;
import 'ad_expert.dart';

String _text(dynamic value) => '${value ?? ''}'.trim();

/// A request to an expert, and the job it became.
class Hire {
  Hire.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      viaAdmin = json['mode'] == 'admin',
      skill = _text(json['skill']),
      title = _text(json['title']),
      brief = _text(json['brief']),
      budgetNote = _text(json['budget_note']),
      preferredTime = _text(json['preferred_time']),
      status = _text(json['status']),
      declineReason = _text(json['decline_reason']),
      cancelReason = _text(json['cancel_reason']),
      cancelledBy = _text(json['cancelled_by']),
      rating = asNumber(json['rating']).toInt(),
      review = _text(json['review']),
      created = json['created_at'],
      isQuiet = json['is_quiet'] == true,
      messages = asNumber(json['updates_count']).toInt(),
      next = json['next'] is Map
          ? HireNext.fromJson(asMap(json['next']))
          : null,
      partner = json['freelancer'] is Map
          ? HirePartner.fromJson(asMap(json['freelancer']))
          : null,
      contactShown = json['contact_unlocked'] == true,
      service = json['service'] is Map
          ? ExpertService.fromJson(asMap(json['service']))
          : null,
      quote = ExpertPrice.from(json['quote']),
      details = json['details'] is Map ? asMap(json['details']) : null,
      product = json['product'] is Map
          ? AdProduct.fromJson(asMap(json['product']))
          : null,
      estimate = HireEstimate.from(json['estimate']),
      offer = json['price_offer'] is Map
          ? PriceOffer.fromJson(asMap(json['price_offer']))
          : null,
      money = json['money'] is Map
          ? HireMoney.fromJson(asMap(json['money']))
          : null,
      updates = asRows(json['updates']).map(HireUpdate.fromJson).toList();

  final int id;

  /// ResellerBrain is in between. Only old jobs went straight to a person.
  final bool viaAdmin;
  final String skill;
  final String title;
  final String brief;
  final String budgetNote;
  final String preferredTime;
  final String status;
  final String declineReason;
  final String cancelReason;
  final String cancelledBy;

  /// 1–5, or 0 when it was not rated.
  final int rating;
  final String review;
  final dynamic created;

  /// Nothing was written for some days.
  final bool isQuiet;
  final int messages;
  final HireNext? next;
  final HirePartner? partner;
  final bool contactShown;
  final ExpertService? service;
  final ExpertPrice? quote;

  /// The form for an ad expert.
  final Map<String, dynamic>? details;
  final AdProduct? product;
  final HireEstimate? estimate;
  final PriceOffer? offer;
  final HireMoney? money;
  final List<HireUpdate> updates;

  bool get isOpen =>
      const {'requested', 'contacted', 'active'}.contains(status);
  bool get isActive => status == 'active';
  bool get isEnded => status == 'declined' || status == 'cancelled';

  /// An ad job, with money locked in the wallet.
  bool get isAd => next?.steps.contains('money') ?? false;

  /// Stopping needs our team to count the ad spend first.
  bool get moneyInUse =>
      money?.status == 'locked' && (isActive || money!.spent > 0);

  static const statuses = {
    'requested': 'উত্তরের অপেক্ষায়',
    'contacted': 'ResellerBrain কাজ করছে',
    'active': 'কাজ চলছে',
    'completed': 'সম্পন্ন',
    'declined': 'প্রত্যাখ্যাত',
    'cancelled': 'বাতিল',
  };
}

/// Where the job is and who has to do something, as the API says.
class HireNext {
  HireNext.fromJson(Map<String, dynamic> json)
    : key = _text(json['key']),
      step = _text(json['step']),
      who = _text(json['who']),
      steps = [
        if (json['steps'] case final List steps)
          for (final step in steps) '$step',
      ];

  final String key;
  final String step;

  /// dropshipper, expert, admin or nobody.
  final String who;
  final List<String> steps;

  bool get isMine => who == 'dropshipper';
}

class HirePartner {
  HirePartner.fromJson(Map<String, dynamic> json)
    : name = _text(json['business_name']).isEmpty
          ? _text(json['name'])
          : _text(json['business_name']),
      avatar = uploadUrl({'file_name': json['avatar']}),
      verified = json['verified'] == true,
      phone = _text(json['phone']),
      whatsapp = _text(json['whatsapp']),
      email = _text(json['email']);

  final String name;
  final String? avatar;
  final bool verified;
  final String phone;
  final String whatsapp;
  final String email;
}

/// Another expert was found, with another price.
class PriceOffer {
  PriceOffer.fromJson(Map<String, dynamic> json)
    : title = _text(json['title']).replaceFirst('Ad expert: ', ''),
      quote = ExpertPrice.from(json['quote']),
      estimate = HireEstimate.from(json['estimate']);

  final String title;
  final ExpertPrice? quote;
  final HireEstimate? estimate;
}

/// The money of an ad job in the wallet.
class HireMoney {
  HireMoney.fromJson(Map<String, dynamic> json)
    : status = _text(json['status']),
      toAgree = HireEstimate.from(json['to_agree']),
      dollarRate = asNumber(asMap(json['to_agree'])['dollar_rate']),
      total = asNumber(asMap(json['to_agree'])['total']),
      available = asNumber(json['available']),
      shortBy = asNumber(json['short_by']),
      lockedAds = asNumber(json['locked_ads']),
      lockedFee = asNumber(json['locked_fee']),
      spentUsd = asNumber(json['spent_usd']),
      spent = asNumber(json['spent']),
      chargedAds = asNumber(json['charged_ads']),
      chargedFee = asNumber(json['charged_fee']),
      unlocked = asNumber(json['unlocked']),
      stopping = json['stop_requested_at'] != null;

  /// locked, settled or empty.
  final String status;

  /// What the dropshipper is asked to agree to, or null.
  final HireEstimate? toAgree;
  final num dollarRate;

  /// Sent back as it came: the server compares it.
  final num total;
  final num available;
  final num shortBy;
  final num lockedAds;
  final num lockedFee;
  final num spentUsd;
  final num spent;
  final num chargedAds;
  final num chargedFee;
  final num unlocked;
  final bool stopping;
}

class HireUpdate {
  HireUpdate.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      role = _text(json['author_role']),
      author = _text(json['author']),
      text = _text(json['body']),
      link = _text(json['link']),
      created = json['created_at'];

  final int id;
  final String role;
  final String author;
  final String text;
  final String link;
  final dynamic created;

  bool get isMine => role == 'dropshipper';

  String get roleName => switch (role) {
    'freelancer' => 'ফ্রিল্যান্সার',
    'dropshipper' => 'ড্রপশিপার',
    _ => 'ResellerBrain',
  };
}
