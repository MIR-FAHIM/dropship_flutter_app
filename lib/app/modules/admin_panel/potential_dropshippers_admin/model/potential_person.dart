/// `GET potential-dropshippers`: the scored list. The points, the step and the
/// status "ordered" all come from the server.
library;

String _text(Object? value) => value?.toString() ?? '';
int _number(Object? value) => int.tryParse(_text(value)) ?? 0;
DateTime? _date(Object? value) => DateTime.tryParse(_text(value));
List<T> _list<T>(Object? value, T Function(Map<String, dynamic>) read) =>
    (value is List ? value : const [])
        .whereType<Map>()
        .map((e) => read(Map<String, dynamic>.from(e)))
        .toList();

/// One reason for points, e.g. "Opened products 18 times" +15.
class PotentialReason {
  const PotentialReason({
    required this.key,
    required this.points,
    required this.value,
  });

  factory PotentialReason.fromJson(Map<String, dynamic> json) =>
      PotentialReason(
        key: _text(json['key']),
        points: _number(json['points']),
        value: _text(json['value']),
      );

  final String key;
  final int points;

  /// A count, or the answer (run, help, running) when [key] is "answered".
  final String value;
}

/// A product they open often, or one found by searching.
class PotentialProduct {
  const PotentialProduct({
    required this.id,
    required this.name,
    required this.sku,
    required this.opens,
    required this.isOrderable,
  });

  factory PotentialProduct.fromJson(Map<String, dynamic> json) =>
      PotentialProduct(
        id: _number(json['id']),
        name: _text(json['name']),
        sku: _text(json['sku']),
        opens: _number(json['opens']),
        isOrderable: json['is_orderable'] != false,
      );

  final int id;
  final String name;
  final String sku;
  final int opens;
  final bool isOrderable;
}

/// A product they were already invited to advertise. [answer] is empty until they answer.
class CampaignProduct {
  const CampaignProduct({
    required this.productId,
    required this.name,
    required this.answer,
  });

  factory CampaignProduct.fromJson(Map<String, dynamic> json) =>
      CampaignProduct(
        productId: _number(json['product_id']),
        name: _text(json['name']),
        answer: _text(json['answer']),
      );

  final int productId;
  final String name;
  final String answer;
}

/// Their newest Hire Experts request.
class HireRequest {
  const HireRequest({required this.title, required this.status});

  factory HireRequest.fromJson(Map<String, dynamic> json) =>
      HireRequest(title: _text(json['title']), status: _text(json['status']));

  final String title;
  final String status;
}

class PotentialPerson {
  const PotentialPerson({
    required this.id,
    required this.name,
    required this.phone,
    required this.score,
    required this.level,
    required this.stage,
    required this.track,
    required this.group,
    required this.status,
    this.joinedAt,
    this.marketingInvitedAt,
    this.hire,
    this.added = false,
    this.reasons = const [],
    this.lastOpenAt,
    this.products = const [],
    this.recommended = const [],
    this.orders = 0,
    this.ordersCompleted = 0,
    this.lastOrderAt,
    this.note = '',
    this.followUpOn,
    this.due = false,
    this.contactedAt,
    this.updatedBy = '',
  });

  factory PotentialPerson.fromJson(Map<String, dynamic> json) {
    final hire = json['hire'];
    return PotentialPerson(
      id: _number(json['id']),
      name: _text(json['name']),
      phone: _text(json['phone']),
      score: _number(json['score']),
      level: _text(json['level']),
      stage: _text(json['stage']),
      track: _text(json['track']),
      group: _text(json['group']),
      status: _text(json['status']),
      joinedAt: _date(json['joined_at']),
      marketingInvitedAt: _date(json['marketing_invited_at']),
      hire: hire is Map
          ? HireRequest.fromJson(Map<String, dynamic>.from(hire))
          : null,
      added: json['added'] == true,
      reasons: _list(json['reasons'], PotentialReason.fromJson),
      lastOpenAt: _date(json['last_open_at']),
      products: _list(json['products'], PotentialProduct.fromJson),
      recommended: _list(json['recommended'], CampaignProduct.fromJson),
      orders: _number(json['orders']),
      ordersCompleted: _number(json['orders_completed']),
      lastOrderAt: _date(json['last_order_at']),
      note: _text(json['note']),
      followUpOn: _date(json['follow_up_on']),
      due: json['due'] == true,
      contactedAt: _date(json['contacted_at']),
      updatedBy: _text(json['updated_by']),
    );
  }

  final int id;
  final String name;
  final String phone;
  final int score;

  /// hot | warm | low
  final String level;

  /// new | invited | agreed | running
  final String stage;

  /// campaign | marketing, empty while nothing was sent
  final String track;

  /// What they did, see `potentialGroups`.
  final String group;

  /// new | contacted | follow_up | ordered | not_interested | hidden
  final String status;
  final DateTime? joinedAt;
  final DateTime? marketingInvitedAt;
  final HireRequest? hire;

  /// Put on the list by the team, not by points.
  final bool added;
  final List<PotentialReason> reasons;
  final DateTime? lastOpenAt;
  final List<PotentialProduct> products;
  final List<CampaignProduct> recommended;
  final int orders;
  final int ordersCompleted;
  final DateTime? lastOrderAt;
  final String note;

  /// A plain calendar day, no time zone.
  final DateTime? followUpOn;
  final bool due;
  final DateTime? contactedAt;
  final String updatedBy;

  String get displayName => name.isEmpty ? '#$id' : name;

  /// Finished with, or put away: only shown when the admin picks that status.
  bool get isPutAway => status == 'not_interested' || status == 'hidden';
}

/// How the points are counted, for the explanation under the list.
class PotentialRules {
  const PotentialRules({
    required this.days,
    required this.hot,
    required this.warm,
    required this.restDays,
    required this.points,
  });

  factory PotentialRules.fromJson(Map<String, dynamic> json) {
    // The server gives the highest step first; people read from low to high.
    String steps(String key) => _list(
      json[key],
      (s) => '${_number(s['from'])}+ = ${_number(s['points'])}',
    ).reversed.join(', ');
    String one(String key) => '${_number(json[key])}';
    return PotentialRules(
      days: _number(json['days']),
      hot: _number(json['hot']),
      warm: _number(json['warm']),
      restDays: _number(json['rest_days']),
      points: [
        (
          'Said they will run ads, need help, or the ad is running',
          one('answered'),
        ),
        ('Opened Quick Order but did not order', one('quick_order')),
        ('Days they opened products', steps('days_back')),
        ('Times they opened products', steps('opens')),
        ('Took photos, text or video', one('material')),
        ('Made a landing page or sent the Take Care form', one('setup')),
        ('Ordered before', one('ordered_before')),
      ],
    );
  }

  final int days;
  final int hot;
  final int warm;
  final int restDays;

  /// What they did → its points.
  final List<(String, String)> points;
}

/// A search result of "Add dropshipper".
class DropshipperToAdd {
  const DropshipperToAdd({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory DropshipperToAdd.fromJson(Map<String, dynamic> json) =>
      DropshipperToAdd(
        id: _number(json['id']),
        name: _text(json['name']),
        phone: _text(json['phone']),
      );

  final int id;
  final String name;
  final String phone;

  String get displayName => name.isEmpty ? '#$id' : name;
}
