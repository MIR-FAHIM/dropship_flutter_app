class OrderStatusSummaryAdminModel {
  const OrderStatusSummaryAdminModel({
    required this.id,
    required this.name,
    required this.type,
    required this.isActive,
    required this.ordersCount,
  });

  factory OrderStatusSummaryAdminModel.fromJson(Map<String, dynamic> json) {
    final active = json['is_active'];
    return OrderStatusSummaryAdminModel(
      id: _int(json['id']),
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      isActive:
          active == null || active == true || active == 1 || active == '1',
      ordersCount: _int(json['orders_count']),
    );
  }

  final int id;
  final String name;
  final String type;
  final bool isActive;
  final int ordersCount;
}

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
