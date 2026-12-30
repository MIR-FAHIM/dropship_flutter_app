import '../../../../api_providers/json_api.dart';

/// One line of a timeline.
typedef TrackingStep = ({
  String title,
  String text,
  dynamic time,
  StepTone tone,
});

enum StepTone { normal, good, problem }

/// What the courier reported for one of the dropshipper's own orders.
class CourierReport {
  CourierReport.fromJson(Map<String, dynamic> json)
    : consignment = '${json['consignment_id'] ?? ''}',
      now = asMap(json['tracking']),
      steps = [
        for (final event in asRows(json['events']).reversed)
          (
            title: '${event['label'] ?? event['event']}',
            text: [
              for (final value in [event['reason'], event['remarks']])
                if ('${value ?? ''}'.isNotEmpty) '$value',
              if (event['attempt'] != null) 'attempt ${event['attempt']}',
              if (event['collected_amount'] != null)
                'collected ৳${event['collected_amount']}',
            ].join(' · '),
            time: event['time'],
            tone: _tone('${event['event']}'),
          ),
      ];

  final String consignment;

  /// {stage_label, stage_at, attempt, rider_name, rider_phone, issue_flag,
  /// issue_reason, needs_review, review_reason, collected_amount}
  final Map<String, dynamic> now;

  /// Newest first.
  final List<TrackingStep> steps;

  bool get isEmpty => consignment.isEmpty && steps.isEmpty;

  String text(String key) => '${now[key] ?? ''}'.trim();

  String get issue => switch (text('issue_flag')) {
    'delivery' => 'Delivery problem',
    'pickup' => 'Pickup problem',
    'create_failed' => 'CarryBee could not create the consignment',
    final other => other,
  };

  static StepTone _tone(String event) =>
      event == 'order.delivered' || event == 'order.paid'
      ? StepTone.good
      : RegExp('failed|on-hold|return|cancelled').hasMatch(event)
      ? StepTone.problem
      : StepTone.normal;
}

/// A parcel looked up by its number.
class ParcelTracking {
  ParcelTracking._(this._parcel, this._local) {
    status = _words(
      _parcel['transfer_status'] ??
          _parcel['current_status'] ??
          _parcel['status'],
    );
    final history =
        _parcel['tracking_history'] ?? _parcel['history'] ?? _parcel['events'];
    steps = [
      for (final event in asRows(history))
        if (_words(event['status'] ?? event['title'] ?? event['name'])
            case final title when title.isNotEmpty)
          (
            title: title,
            text: [
              _name(event['description'] ?? event['message'] ?? event['note']),
              _name(event['location']),
            ].where((text) => text.isNotEmpty).join(' · '),
            time: event['created_at'] ?? event['timestamp'] ?? event['date'],
            tone: StepTone.normal,
          ),
    ];
    if (steps.isEmpty) {
      // Mostly the courier gives only the first and the latest moment.
      final created = _parcel['created_at'] ?? _local['created_at'];
      if (created != null) {
        steps.add((
          title: 'Created',
          text: 'Shipment registered with the courier.',
          time: created,
          tone: StepTone.normal,
        ));
      }
      if (status.isNotEmpty) {
        steps.add((
          title: status,
          text: 'Latest reported shipment status.',
          time: updatedAt,
          tone: tone,
        ));
      }
    }
    DateTime? at(TrackingStep step) => DateTime.tryParse('${step.time}');
    steps.sort((a, b) {
      final (first, second) = (at(a), at(b));
      return first == null || second == null ? 0 : second.compareTo(first);
    });
  }

  /// Null when the courier does not know the parcel.
  static ParcelTracking? parse(Map<String, dynamic> data) {
    final parcel = asMap(data['data']);
    return _name(parcel['consignment_id']).isEmpty
        ? null
        : ParcelTracking._(parcel, asMap(data['local_delivery_info']));
  }

  final Map<String, dynamic> _parcel;
  final Map<String, dynamic> _local;
  late final String status;

  /// Newest first.
  late final List<TrackingStep> steps;

  String get consignment => _name(_parcel['consignment_id']);
  String get orderNumber =>
      _name(_local['order_number'] ?? _parcel['merchant_order_id']);
  String get destination =>
      _name(_parcel['recipient_address'] ?? _local['recipient_address']);
  String get receiver =>
      _name(_parcel['recipient_name'] ?? _local['recipient_name']);
  String get sender =>
      _name(_parcel['sender_name'] ?? asMap(_parcel['sender'])['name']);
  String get senderPhone =>
      _name(_parcel['sender_phone'] ?? asMap(_parcel['sender'])['phone']);
  num? get amount => num.tryParse(
    '${_parcel['collectable_amount'] ?? _local['collectable_amount']}',
  );
  dynamic get updatedAt => _parcel['updated_at'];
  dynamic get expectedAt =>
      _parcel['estimated_delivery'] ??
      _parcel['estimated_delivery_date'] ??
      _parcel['expected_delivery_date'];

  StepTone get tone {
    final text = status.toLowerCase();
    if (RegExp('cancel|return|fail|reject').hasMatch(text)) {
      return StepTone.problem;
    }
    return text == 'delivered' || text == 'completed'
        ? StepTone.good
        : StepTone.normal;
  }

  static String _name(dynamic value) => value is Map
      ? '${value['name'] ?? value['label'] ?? ''}'
      : '${value ?? ''}'.trim();

  static String _words(dynamic value) =>
      _name(value).replaceAll(RegExp('[_-]+'), ' ');
}
