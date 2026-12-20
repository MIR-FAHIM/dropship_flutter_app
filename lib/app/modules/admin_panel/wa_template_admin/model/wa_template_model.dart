/// WhatsApp message templates — the same templates the web admin panel uses
/// (`/admin/whatsapp/templates`). Placeholders like `{name}` are filled in by
/// the server for one person (`/render`).
library;

/// Who a template is for (same keys and Bangla labels as the web).
const waAudienceLabels = <String, String>{
  'general': 'সবার জন্য',
  'lead': 'লিড',
  'ecommerce_lead': 'ইকমার্স লিড',
  'dropshipper': 'ড্রপশিপার',
  'supplier': 'সাপ্লায়ার',
  'marketer': 'মার্কেটার',
  'nursing': 'Nursing (Take Care)',
};

String waAudienceLabel(String audience) =>
    waAudienceLabels[audience] ?? audience;

const waLanguageLabels = <String, String>{'bn': 'বাংলা', 'en': 'English'};

int _int(dynamic v, [int fallback = 0]) =>
    v is int ? v : int.tryParse(v?.toString() ?? '') ?? fallback;

bool _bool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';

class WaTemplateModel {
  const WaTemplateModel({
    required this.id,
    required this.name,
    required this.audience,
    required this.language,
    required this.body,
    required this.isActive,
    required this.sortOrder,
    required this.usageCount,
    this.lastUsedAt,
    this.creatorName,
  });

  factory WaTemplateModel.fromJson(Map<String, dynamic> json) {
    final creator = json['creator'];
    return WaTemplateModel(
      id: _int(json['id']),
      name: json['name']?.toString() ?? '',
      audience: json['audience']?.toString() ?? 'general',
      language: json['language']?.toString() ?? 'bn',
      body: json['body']?.toString() ?? '',
      isActive: _bool(json['is_active']),
      sortOrder: _int(json['sort_order']),
      usageCount: _int(json['usage_count']),
      lastUsedAt: DateTime.tryParse(json['last_used_at']?.toString() ?? ''),
      creatorName: creator is Map ? creator['name']?.toString() : null,
    );
  }

  final int id;
  final String name;
  final String audience;
  final String language;
  final String body;
  final bool isActive;
  final int sortOrder;
  final int usageCount;
  final DateTime? lastUsedAt;
  final String? creatorName;
}

class WaTemplateVariable {
  const WaTemplateVariable({
    required this.key,
    required this.label,
    required this.example,
  });

  factory WaTemplateVariable.fromJson(Map<String, dynamic> json) =>
      WaTemplateVariable(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        example: json['example']?.toString() ?? '',
      );

  final String key;
  final String label;
  final String example;
}

/// Placeholders, audiences and lead roles for the template editor.
class WaTemplateVariables {
  const WaTemplateVariables({
    this.variables = const [],
    this.audiences = const [],
    this.leadRoles = const [],
  });

  factory WaTemplateVariables.fromJson(Map<String, dynamic> json) =>
      WaTemplateVariables(
        variables: (json['variables'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => WaTemplateVariable.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        audiences: (json['audiences'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
        leadRoles: (json['lead_roles'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );

  final List<WaTemplateVariable> variables;
  final List<String> audiences;
  final List<String> leadRoles;

  /// Audiences a template can be saved for: the fixed ones plus lead roles.
  List<String> get allAudiences => {...audiences, ...leadRoles}.toList();
}

/// A template (or any text) filled in for one person.
class WaRenderResult {
  const WaRenderResult({
    this.text = '',
    this.missing = const [],
    this.phone,
    this.name,
    this.audiences = const [],
  });

  factory WaRenderResult.fromJson(Map<String, dynamic> json) => WaRenderResult(
    text: json['text']?.toString() ?? '',
    missing: (json['missing'] as List? ?? const [])
        .map((e) => e.toString())
        .toList(),
    phone: json['phone']?.toString(),
    name: json['name']?.toString(),
    audiences: (json['audiences'] as List? ?? const [])
        .map((e) => e.toString())
        .toList(),
  );

  final String text;
  final List<String> missing;
  final String? phone;
  final String? name;
  final List<String> audiences;
}

/// A message sent to someone before (shown as "আগে পাঠানো").
class WaTemplateSendModel {
  const WaTemplateSendModel({
    required this.id,
    this.templateName,
    this.senderName,
    this.channel,
    this.createdAt,
  });

  factory WaTemplateSendModel.fromJson(Map<String, dynamic> json) {
    final template = json['template'];
    final sender = json['sender'];
    return WaTemplateSendModel(
      id: _int(json['id']),
      templateName: template is Map ? template['name']?.toString() : null,
      senderName: sender is Map ? sender['name']?.toString() : null,
      channel: json['channel']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  final int id;
  final String? templateName;
  final String? senderName;
  final String? channel;
  final DateTime? createdAt;
}
