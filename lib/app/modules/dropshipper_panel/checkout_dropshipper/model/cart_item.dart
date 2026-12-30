import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart';

class CartItem {
  CartItem.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      productId = asNumber(json['product_id']).toInt(),
      product = Product.fromJson(asMap(json['product'])),
      qty = asNumber(json['qty']).toInt(),
      variant = variantOf(asMap(json['product_attribute'])),
      note = '${json['note'] ?? ''}',
      shopDistrictId = int.tryParse(
        '${asMap(asMap(json['shop'])['district'])['id']}',
      ),
      _adminPrice = asNumber(json['admin_price']),
      _sellPrice = json['reseller_price'];

  final int id;
  final int productId;
  final Product product;
  final int qty;

  /// "Color: Red", or empty.
  final String variant;
  final String note;
  final int? shopDistrictId;
  final num _adminPrice;
  final dynamic _sellPrice;

  /// What the dropshipper pays for one.
  num get cost => _adminPrice > 0 ? _adminPrice : product.price;

  /// What the customer pays for one.
  num get price => _sellPrice == null ? cost : asNumber(_sellPrice);

  num get lineTotal => price * qty;
  num get profit => (price - cost) * qty;

  /// "Color: Red" of a chosen variant, or empty.
  static String variantOf(Map<String, dynamic> row) {
    final name = '${asMap(row['attribute'])['name'] ?? ''}';
    final value = '${asMap(row['value'])['value'] ?? ''}';
    return name.isEmpty || value.isEmpty ? '' : '$name: $value';
  }
}
