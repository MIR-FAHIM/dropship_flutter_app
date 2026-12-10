/// A vendor or dropshipper the admin can pick as a list filter.
class OrderFilterOptionModel {
  const OrderFilterOptionModel({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.searchText = '',
  });

  factory OrderFilterOptionModel.fromVendorJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : const <String, dynamic>{};
    final id = _int(json['id']);
    final shop = _string(json['shop_name']);
    final owner = _string(json['owner_name']).isNotEmpty
        ? _string(json['owner_name'])
        : _string(user['name']);
    final phone = _string(user['phone']);
    return OrderFilterOptionModel(
      id: id,
      title: shop.isEmpty ? 'Vendor #$id' : shop,
      subtitle: [owner, phone, '#$id'].where((v) => v.isNotEmpty).join(' · '),
      searchText: '$shop $owner $phone $id'.toLowerCase(),
    );
  }

  factory OrderFilterOptionModel.fromDropshipperJson(
    Map<String, dynamic> json,
  ) {
    final id = _int(json['id']);
    final name = _string(json['name']);
    final phone = _string(json['phone']);
    return OrderFilterOptionModel(
      id: id,
      title: name.isEmpty ? 'Dropshipper #$id' : name,
      subtitle: [phone, '#$id'].where((v) => v.isNotEmpty).join(' · '),
      searchText: '$name $phone $id'.toLowerCase(),
    );
  }

  final int id;
  final String title;
  final String subtitle;
  final String searchText;
}

/// Pulls a list out of `data` or `data.data`.
List<Map<String, dynamic>> extractDataList(dynamic response) {
  if (response is! Map) return const [];
  dynamic data = response['data'];
  if (data is Map) data = data['data'];
  if (data is! List) return const [];
  return data.whereType<Map>().map(Map<String, dynamic>.from).toList();
}

String _string(dynamic value) => value?.toString() ?? '';

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;
