import 'package:flutter/material.dart';

/// A labelled option with light-fill / dark-text colours, mirroring
/// `leadConstants.js` on the web (values match LeadController / Lead model).
class LeadOption {
  const LeadOption(
    this.value,
    this.label, {
    required this.fill,
    required this.text,
    this.short = '',
  });

  final String value;
  final String label;
  final Color fill;
  final Color text;
  final String short;
}

class LeadOptions {
  LeadOptions._();

  static const statuses = <LeadOption>[
    LeadOption(
      'new',
      '⚡ New',
      fill: Color(0xFFEFF6FF),
      text: Color(0xFF1D4ED8),
    ),
    LeadOption(
      'contacted',
      '💬 Contacted',
      fill: Color(0xFFFFFBEB),
      text: Color(0xFF92400E),
    ),
    LeadOption(
      'converted',
      '✅ Converted',
      fill: Color(0xFFECFDF5),
      text: Color(0xFF047857),
    ),
    LeadOption(
      'cancelled',
      '❌ Cancelled',
      fill: Color(0xFFFEF2F2),
      text: Color(0xFFB91C1C),
    ),
  ];

  static const followups = <LeadOption>[
    LeadOption(
      'phone_off',
      '📵 Phone off',
      fill: Color(0xFFF3F4F6),
      text: Color(0xFF374151),
    ),
    LeadOption(
      'no_answer',
      '🔕 No answer',
      fill: Color(0xFFF1F5F9),
      text: Color(0xFF334155),
    ),
    LeadOption(
      'call_later',
      '⏳ Call later / busy',
      fill: Color(0xFFFFFBEB),
      text: Color(0xFF92400E),
    ),
    LeadOption(
      'messaged',
      '💬 Message sent',
      fill: Color(0xFFF0F9FF),
      text: Color(0xFF0369A1),
    ),
    LeadOption(
      'interested',
      '🤝 Interested',
      fill: Color(0xFFECFDF5),
      text: Color(0xFF047857),
    ),
    LeadOption(
      'not_interested',
      '❌ Not interested',
      fill: Color(0xFFFEF2F2),
      text: Color(0xFFB91C1C),
    ),
  ];

  static const roles = <LeadOption>[
    LeadOption(
      'dropshipper',
      'Dropshipper (D)',
      short: 'D',
      fill: Color(0xFFEEF2FF),
      text: Color(0xFF4338CA),
    ),
    LeadOption(
      'supplier',
      'Supplier (S)',
      short: 'S',
      fill: Color(0xFFFAF5FF),
      text: Color(0xFF7E22CE),
    ),
  ];

  /// Extra follow-up filter values that map to `schedule=` instead of
  /// `followup_tag=`.
  static const scheduleFilters = <(String, String)>[
    ('scheduled', '⏰ Call scheduled'),
    ('today', "⚠️ Today's schedule"),
  ];

  static const sources = <(String, String)>[
    ('manual', 'Added manually'),
    ('dropshipper', 'From dropshippers'),
  ];

  static const activityLabels = <String, String>{
    'created': 'Lead created',
    'updated': 'Details edited',
    'status_changed': 'Status changed',
    'followup_changed': 'Follow-up tag',
    'note': 'Note added',
    'call': 'Called',
    'whatsapp': 'WhatsApp opened',
    'scheduled': 'Next call set',
    'converted': 'Converted',
  };

  static LeadOption? find(List<LeadOption> list, String? value) {
    if (value == null || value.isEmpty) return null;
    for (final option in list) {
      if (option.value == value) return option;
    }
    return null;
  }
}

class LeadTagModel {
  const LeadTagModel({required this.id, required this.name});

  factory LeadTagModel.fromJson(Map<String, dynamic> json) =>
      LeadTagModel(id: _int(json['id']), name: _string(json['name']));

  final int id;
  final String name;
}

/// Dropshipper account linked to a lead (`user:id,name,phone,banned`).
class LeadUserModel {
  const LeadUserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.banned,
  });

  factory LeadUserModel.fromJson(Map<String, dynamic> json) => LeadUserModel(
    id: _int(json['id']),
    name: _string(json['name']),
    phone: _string(json['phone']),
    banned: _bool(json['banned']),
  );

  final int id;
  final String name;
  final String phone;
  final bool banned;
}

class LeadAdminModel {
  const LeadAdminModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.phoneNormalized,
    required this.role,
    required this.status,
    required this.followupTag,
    required this.pageLink,
    required this.productTagId,
    required this.productTagName,
    required this.note,
    required this.nextCallAt,
    required this.source,
    required this.userId,
    required this.user,
    required this.createdAt,
  });

  factory LeadAdminModel.fromJson(Map<String, dynamic> json) {
    final tag = _map(json['product_tag']);
    final user = _map(json['user']);
    return LeadAdminModel(
      id: _int(json['id']),
      name: _string(json['name']),
      phone: _string(json['phone']),
      phoneNormalized: _string(json['phone_normalized']),
      role: _string(json['role']).isEmpty
          ? 'dropshipper'
          : _string(json['role']),
      status: _string(json['status']).isEmpty ? 'new' : _string(json['status']),
      followupTag: _string(json['followup_tag']),
      pageLink: _string(json['page_link']),
      productTagId: _nullableInt(json['product_tag_id']),
      productTagName: _string(tag['name']),
      note: _string(json['note']),
      nextCallAt: _date(json['next_call_at']),
      source: _string(json['source']),
      userId: _nullableInt(json['user_id']),
      user: user.isEmpty ? null : LeadUserModel.fromJson(user),
      createdAt: _date(json['created_at']),
    );
  }

  final int id;
  final String name;
  final String phone;
  final String phoneNormalized;
  final String role;
  final String status;
  final String followupTag;
  final String pageLink;
  final int? productTagId;
  final String productTagName;
  final String note;
  final DateTime? nextCallAt;
  final String source;
  final int? userId;
  final LeadUserModel? user;
  final DateTime? createdAt;

  String get displayName => name.isNotEmpty ? name : phone;

  /// Same as the web `isOverdue`: a next call that's due on an open lead.
  bool get isOverdue =>
      nextCallAt != null &&
      status != 'converted' &&
      status != 'cancelled' &&
      !nextCallAt!.isAfter(DateTime.now());
}

class LeadActivityModel {
  const LeadActivityModel({
    required this.id,
    required this.type,
    required this.fromValue,
    required this.toValue,
    required this.note,
    required this.adminName,
    required this.createdAt,
  });

  factory LeadActivityModel.fromJson(Map<String, dynamic> json) =>
      LeadActivityModel(
        id: _int(json['id']),
        type: _string(json['type']),
        fromValue: _string(json['from_value']),
        toValue: _string(json['to_value']),
        note: _string(json['note']),
        adminName: _string(_map(json['admin'])['name']),
        createdAt: _date(json['created_at']),
      );

  final int id;
  final String type;
  final String fromValue;
  final String toValue;
  final String note;
  final String adminName;
  final DateTime? createdAt;
}

class LeadStatsModel {
  const LeadStatsModel({
    this.total = 0,
    this.newCount = 0,
    this.contacted = 0,
    this.converted = 0,
    this.cancelled = 0,
    this.todayCreated = 0,
    this.todayContacted = 0,
    this.scheduledToday = 0,
  });

  factory LeadStatsModel.fromJson(Map<String, dynamic> json) => LeadStatsModel(
    total: _int(json['total']),
    newCount: _int(json['new']),
    contacted: _int(json['contacted']),
    converted: _int(json['converted']),
    cancelled: _int(json['cancelled']),
    todayCreated: _int(json['today_created']),
    todayContacted: _int(json['today_contacted']),
    scheduledToday: _int(json['scheduled_today']),
  );

  final int total;
  final int newCount;
  final int contacted;
  final int converted;
  final int cancelled;
  final int todayCreated;
  final int todayContacted;
  final int scheduledToday;

  int countFor(String? status) => switch (status) {
    'new' => newCount,
    'contacted' => contacted,
    'converted' => converted,
    'cancelled' => cancelled,
    _ => total,
  };
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

String _string(dynamic value) => value?.toString() ?? '';

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

int? _nullableInt(dynamic value) => value == null || value == ''
    ? null
    : (value is num ? value.toInt() : int.tryParse('$value'));

bool _bool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  return value?.toString() == '1' || value?.toString().toLowerCase() == 'true';
}

/// API dates are UTC: ISO with `Z`, or `Y-m-d H:i:s` in activity values.
DateTime? _date(dynamic value) => parseLeadDate(value?.toString());

DateTime? parseLeadDate(String? value) {
  if (value == null || value.isEmpty) return null;
  var text = value.trim();
  if (!text.contains('T')) text = text.replaceFirst(' ', 'T');
  if (!RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(text)) text = '${text}Z';
  return DateTime.tryParse(text)?.toUtc();
}
