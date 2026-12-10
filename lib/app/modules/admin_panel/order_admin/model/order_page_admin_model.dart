import 'order_admin_model.dart';

class OrderPageAdminModel {
  const OrderPageAdminModel({
    required this.orders,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    required this.from,
    required this.to,
  });

  factory OrderPageAdminModel.fromJson(Map<String, dynamic> response) {
    final page = _map(response['data']);
    final orderList = page['data'];
    return OrderPageAdminModel(
      orders: orderList is List
          ? orderList
                .whereType<Map>()
                .map(
                  (json) =>
                      OrderAdminModel.fromJson(Map<String, dynamic>.from(json)),
                )
                .toList(growable: false)
          : const [],
      currentPage: _int(page['current_page'], fallback: 1),
      lastPage: _int(page['last_page'], fallback: 1),
      total: _int(page['total']),
      perPage: _int(page['per_page']),
      from: _int(page['from']),
      to: _int(page['to']),
    );
  }

  final List<OrderAdminModel> orders;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final int from;
  final int to;
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

int _int(dynamic value, {int fallback = 0}) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
