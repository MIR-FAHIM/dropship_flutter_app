import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart'
    show plainNumber, taka, uploadUrl;

/// ৳১,২৩৪.৫০
String exactTaka(num value) => banglaDigits(taka(value));

/// $১২.৫
String banglaUsd(num value) => '\$${banglaDigits(plainNumber(value))}';

String _text(dynamic value) => '${value ?? ''}'.trim();

List<String> _keys(dynamic list) => [
  if (list is List)
    for (final key in list) '$key',
];

/// The words for the keys of the API.
class ExpertWords {
  static const skills = {
    'ad_marketer': '📢 অ্যাড মার্কেটার',
    'graphic_designer': '🎨 গ্রাফিক ডিজাইনার',
    'video_editor': '🎬 ভিডিও এডিটর',
    'page_manager': '💬 পেজ ম্যানেজার',
    'content_writer': '✍️ কনটেন্ট রাইটার',
  };
  static const platforms = {
    'facebook': 'ফেসবুক',
    'google': 'গুগল',
    'tiktok': 'টিকটক',
    'youtube': 'ইউটিউব',
  };
  static const tracking = {
    'pixel': 'পিক্সেল',
    'capi': 'Conversions API (CAPI)',
    'server_side': 'সার্ভার-সাইড ট্র্যাকিং',
  };
  static const capabilities = {
    'product_angle': 'প্রোডাক্ট অ্যাঙ্গেল',
    'creative_strategy': 'ক্রিয়েটিভ স্ট্র্যাটেজি',
    'funnel': 'ফানেল',
    'tracking': 'ট্র্যাকিং সেটআপ',
    'retargeting': 'রিটার্গেটিং',
    'full_plan': 'A to Z প্ল্যান',
  };
  static const levels = {'pro': 'আপার লেভেল', 'mid': 'মিড লেভেল'};
  static const niches = {
    'gadgets_electronics': 'স্মার্ট গ্যাজেট ও ইলেকট্রনিক্স',
    'fashion_beauty': 'ফ্যাশন ও লাইফস্টাইল',
    'health_lifestyle': 'হেলথ, বিউটি ও অর্গানিক',
    'home_kitchen': 'হোম ডেকর ও কিচেন',
    'kids_toys': 'কিডস ও টয়স',
    'general': 'জেনারেল / মিক্সড',
  };

  /// What an expert is good at.
  static const campaignTypes = {
    'purchase_website': 'পারচেজ ক্যাম্পেইন (ওয়েবসাইট/পিক্সেল)',
    'messenger': 'মেসেজ ক্যাম্পেইন (ইনবক্স/হোয়াটসঅ্যাপ)',
    'mixed': 'পারচেজ ও মেসেজ দুটোই',
    'tiktok_shop': 'টিকটক শপ / টিকটক অ্যাডস',
  };

  /// What the dropshipper asks for.
  static const campaigns = {
    'purchase': 'পারচেজ (ওয়েবসাইটে অর্ডার)',
    'message': 'মেসেজ (ইনবক্সে অর্ডার)',
  };
  static const videos = {
    'product': 'প্রোডাক্টের ভিডিও ব্যবহার হবে',
    'link': 'আমার ভিডিও আছে (লিংক)',
    'needed': 'ভিডিও বানাতে হবে',
  };
  static const experience = {
    'none': 'আগে অ্যাড চালাইনি',
    'little': 'কয়েকবার চালিয়েছি / বুস্ট করেছি',
    'regular': 'নিয়মিত চালাই',
  };
  static const proofKinds = {
    'spend': 'অ্যাড খরচ ও বিলিং',
    'result': 'ক্যাম্পেইনের রেজাল্ট',
    'running': 'চলমান ক্যাম্পেইন',
  };
  static const proofCampaigns = {'purchase': 'পারচেজ', 'message': 'মেসেজ'};
  static const metrics = {
    'spend_usd': 'খরচ \$',
    'roas': 'ROAS',
    'cpa': 'প্রতি রেজাল্টে খরচ ৳',
    'ctr': 'CTR %',
    'results': 'রেজাল্ট',
  };

  /// The word, or the key itself for one this version does not know.
  static String of(Map<String, String> words, String key) =>
      words[key] ?? (key.isEmpty ? '—' : key);
}

class ExpertStats {
  ExpertStats.fromJson(dynamic json)
    : rating = num.tryParse('${asMap(json)['avg_rating']}'),
      reviews = asNumber(asMap(json)['reviews']).toInt(),
      completed = asNumber(asMap(json)['completed']).toInt();

  /// Null: nobody rated yet.
  final num? rating;
  final int reviews;
  final int completed;
}

/// Ad cost and service charge of a job.
class HireEstimate {
  const HireEstimate({required this.usd, required this.ads, required this.fee});

  static HireEstimate? from(dynamic json) => json is! Map
      ? null
      : HireEstimate(
          usd: asNumber(json['usd']),
          ads: asNumber(json['ad_cost'] ?? json['ads']),
          fee: asNumber(json['fee']),
        );

  final num usd;
  final num ads;
  final num fee;

  num get total => ads + fee;
}

class ExpertPrice {
  ExpertPrice._(Map<dynamic, dynamic> json)
    : dollarRate = asNumber(json['dollar_rate']),
      isFlat = json['fee_model'] == 'flat',
      fee = asNumber(json['fee']),
      slabs = [
        for (final slab in asRows(json['slabs']))
          (
            upTo: num.tryParse('${slab['up_to_usd']}'),
            fee: asNumber(slab['fee']),
          ),
      ];

  static ExpertPrice? from(dynamic json) =>
      json is Map ? ExpertPrice._(json) : null;

  /// Taka for one dollar of ads.
  final num dollarRate;

  /// One service charge, or one for each step of ad spend.
  final bool isFlat;
  final num fee;
  final List<({num? upTo, num fee})> slabs;

  String get shortFee => isFlat || slabs.isEmpty
      ? exactTaka(fee)
      : '${exactTaka(slabs.map((s) => s.fee).reduce((a, b) => a < b ? a : b))}'
            ' থেকে';

  /// Ad spend of step [index]: "$১০০ – $৫০০".
  String range(int index) {
    final from = index > 0 ? slabs[index - 1].upTo : null;
    final to = slabs[index].upTo;
    return switch ((from, to)) {
      (null, null) => 'যেকোনো খরচ',
      (final from?, null) => '${banglaUsd(from)}-এর বেশি',
      (null, final to?) => '${banglaUsd(to)} পর্যন্ত',
      (final from?, final to?) => '${banglaUsd(from)} – ${banglaUsd(to)}',
    };
  }

  String get feeText => isFlat || slabs.isEmpty
      ? exactTaka(fee)
      : [
          for (var i = 0; i < slabs.length; i++)
            '${range(i)}: ${exactTaka(slabs[i].fee)}',
        ].join(', ');

  /// The same sum as the API's.
  HireEstimate? estimate(num daily, num days) {
    final usd = _cents(daily * days);
    if (usd <= 0) return null;
    var charge = fee;
    for (final slab in slabs) {
      charge = slab.fee;
      if (slab.upTo == null || usd <= slab.upTo!) break;
    }
    return HireEstimate(
      usd: usd,
      ads: _cents(usd * dollarRate).ceil(),
      fee: charge,
    );
  }

  static num _cents(num value) => (value * 100).round() / 100;
}

class ExpertProof {
  ExpertProof.fromJson(Map<String, dynamic> json)
    : kind = _text(json['kind']),
      image = uploadUrl({'file_name': json['image']}),
      caption = _text(json['caption']),
      campaign = _text(json['campaign_type']),
      niche = _text(json['niche']),
      metrics = asMap(json['metrics']),
      account = _text(json['account_no']);

  final String kind;
  final String? image;
  final String caption;
  final String campaign;
  final String niche;
  final Map<String, dynamic> metrics;
  final String account;

  String get title => kind == 'spend'
      ? 'অ্যাড অ্যাকাউন্ট ${banglaDigits(account)}'
      : ExpertWords.of(ExpertWords.proofKinds, kind);
}

/// The dropshipper's open request to an expert or for a service, or null.
int? _openRequest(dynamic json) => int.tryParse('${asMap(json)['id']}');

/// Someone who runs ads. The API gives the first name only.
class AdExpert {
  AdExpert.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = _text(json['display_name']),
      level = _text(json['level']),
      platforms = _keys(json['platforms']),
      campaignType = _text(json['campaign_type']),
      niche = _text(json['niche']),
      years = asNumber(json['experience_years']),
      spendBadge = _text(json['spend_badge']),
      price = ExpertPrice.from(json['price']),
      launchMin = asNumber(json['launch_hours_min']),
      launchMax = asNumber(json['launch_hours_max']),
      minDailyUsd = asNumber(json['min_daily_budget_usd']),
      proofCount = asNumber(json['proof_count']).toInt(),
      stats = ExpertStats.fromJson(json['stats']),
      capabilities = _keys(json['capabilities']),
      tracking = _keys(json['tracking']),
      scalingNote = _text(json['scaling_note']),
      proofs = asRows(json['proofs']).map(ExpertProof.fromJson).toList(),
      openRequest = _openRequest(json['open_request']);

  final int id;
  final String name;
  final String level;
  final List<String> platforms;
  final String campaignType;
  final String niche;
  final num years;

  /// "$100K+"
  final String spendBadge;
  final ExpertPrice? price;
  final num launchMin;
  final num launchMax;

  /// 0 when there is none.
  final num minDailyUsd;
  final int proofCount;
  final ExpertStats stats;

  /// From here on only with the details.
  final List<String> capabilities;
  final List<String> tracking;
  final String scalingNote;
  final List<ExpertProof> proofs;
  final int? openRequest;

  String get launchText {
    if (launchMax <= 0) return '';
    final range = launchMin == launchMax
        ? plainNumber(launchMax)
        : '${plainNumber(launchMin)}–${plainNumber(launchMax)}';
    return '${banglaDigits(range)} ঘণ্টায় শুরু';
  }
}

/// Work with a fixed description, such as a set of banners.
class ExpertService {
  ExpertService.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      expertId = int.tryParse('${json['expert_id']}'),
      skill = _text(json['skill']),
      title = _text(json['title']),
      summary = _text(json['short_description']),
      description = _text(json['description']),
      cover = uploadUrl({'file_name': json['cover_image']}),
      proof = uploadUrl({'file_name': json['proof_image']}),
      stats = ExpertStats.fromJson(json['stats']),
      openRequest = _openRequest(json['open_request']);

  final int id;

  /// The ad expert who does it, or null.
  final int? expertId;
  final String skill;
  final String title;
  final String summary;
  final String description;
  final String? cover;
  final String? proof;
  final ExpertStats stats;
  final int? openRequest;
}

/// A product to advertise.
class AdProduct {
  AdProduct.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = _text(json['name']),
      _image = json['image'],
      hasVideo = json['has_video'] == true,
      isSourcing = json['sourcing'] != null && json['sourcing'] != false;

  final int id;
  final String name;
  final dynamic _image;
  final bool hasVideo;

  /// From a sourcing request, not from our list.
  final bool isSourcing;

  String? get image => uploadUrl({'file_name': _image});

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'image': _image,
    'has_video': hasVideo,
  };
}
