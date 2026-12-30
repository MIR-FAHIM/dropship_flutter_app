import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import 'product.dart';

class ProductCategory {
  ProductCategory.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = '${json['name'] ?? ''}',
      icon = uploadUrl(json['icon']),
      products = asNumber(
        json['total_products_count'] ?? json['products_count'],
      ).toInt(),
      children = asRows(
        json['children'],
      ).map(ProductCategory.fromJson).toList();

  final int id;
  final String name;
  final String? icon;

  /// Its own and those of the categories below it.
  final int products;
  final List<ProductCategory> children;
}
