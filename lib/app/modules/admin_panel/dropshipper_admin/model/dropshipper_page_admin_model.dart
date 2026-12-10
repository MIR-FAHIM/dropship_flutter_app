import 'dropshipper_admin_model.dart';

class DropshipperPageAdminModel {
  const DropshipperPageAdminModel({
    required this.dropshippers,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory DropshipperPageAdminModel.fromJson(Map<String, dynamic> response) {
    final page = _asMap(response['data']);
    final users = page['data'];
    return DropshipperPageAdminModel(
      dropshippers: users is List
          ? users
                .whereType<Map>()
                .map(
                  (item) => DropshipperAdminModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList(growable: false)
          : const [],
      currentPage: _int(page['current_page'], fallback: 1),
      lastPage: _int(page['last_page'], fallback: 1),
      perPage: _int(page['per_page']),
      total: _int(page['total']),
    );
  }

  final List<DropshipperAdminModel> dropshippers;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

int _int(dynamic value, {int fallback = 0}) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? fallback;
