import '../../common/bangla.dart';

/// A vendor's store. Dropshippers see its code only, never who the vendor is.
class VendorStore {
  VendorStore.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      code = _text(json['code']).isEmpty
          ? 's${asNumber(json['id'])}'
          : _text(json['code']),
      type = _text(json['vendortype']),
      district = _text(json['district']),
      zone = _text(json['zone']),
      banner = _picture(json['banner']),
      logo = _picture(json['logo']),
      products = asNumber(json['total_products']).toInt(),
      fulfilment = _text(json['fulfilment_rate']);

  final int id;
  final String code;

  /// Wholesaler, Importer… or empty.
  final String type;
  final String district;
  final String zone;
  final String? banner;
  final String? logo;
  final int products;

  /// As the server writes it, e.g. 98%.
  final String fulfilment;

  bool matches(String search) =>
      [code, type, district, zone].join(' ').toLowerCase().contains(search);

  static String _text(dynamic value) {
    final text = '${value ?? ''}'.trim();
    return text == 'N/A' ? '' : text;
  }

  static String? _picture(dynamic value) {
    final url = _text(value);
    return url.startsWith(RegExp('https?://')) ? url : null;
  }
}
