import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

class SupportTicket {
  SupportTicket.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      orderId = int.tryParse('${json['order_id']}'),
      type = '${json['support_type'] ?? ''}',
      title = '${json['title'] ?? ''}',
      description = '${json['description'] ?? ''}',
      status = '${json['status'] ?? ''}'.toLowerCase().replaceAll('_', ' '),
      adminNote = '${json['admin_note'] ?? ''}'.trim(),
      createdAt = json['created_at'];

  static List<SupportTicket> list(dynamic data) =>
      asRows(data).map(SupportTicket.fromJson).toList();

  static const types = {
    'order': 'Order Issue',
    'payment': 'Payment Issue',
    'product': 'Product Issue',
    'other': 'Other',
  };

  static const statuses = {
    '': 'All',
    'open': 'Open',
    'in progress': 'In Progress',
    'resolved': 'Resolved',
    'closed': 'Closed',
  };

  final int id;
  final int? orderId;
  final String type;
  final String title;
  final String description;
  final String status;

  /// The team's answer.
  final String adminNote;
  final dynamic createdAt;

  String get typeLabel => types[type] ?? type;
  String get statusLabel => statuses[status] ?? status;

  /// Its text may still be changed.
  bool get isActive => status == 'open' || status == 'in progress';
}
