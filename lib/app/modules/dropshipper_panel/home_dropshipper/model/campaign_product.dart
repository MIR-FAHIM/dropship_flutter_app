import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

/// A product the team asked this dropshipper to advertise.
class CampaignProduct {
  CampaignProduct.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      productId = asNumber(json['product_id']).toInt(),
      name = '${json['name'] ?? ''}',
      image = json['image']?.toString(),
      yourPrice = asNumber(json['your_price']),
      sellingPrice = json['selling_price'] == null
          ? null
          : asNumber(json['selling_price']),
      profit = json['profit'] is Map
          ? (
              outsideDhaka: asNumber(asMap(json['profit'])['outside_dhaka']),
              insideDhaka: asNumber(asMap(json['profit'])['inside_dhaka']),
            )
          : null,
      inStock = json['in_stock'] == true,
      status = '${json['status'] ?? ''}',
      answer = json['answer']?.toString(),
      seen = json['seen'] == true,
      yourViews = asNumber(json['your_views']).toInt();

  final int id;
  final int productId;
  final String name;
  final String? image;
  final num yourPrice;
  final num? sellingPrice;
  final ({num outsideDhaka, num insideDhaka})? profit;
  final bool inStock;

  /// invited, agreed or running.
  final String status;
  final String? answer;
  final bool seen;
  final int yourViews;

  /// 0 agree → 1 take photos → 2 switch the ad on → 3 bring orders.
  int step({required bool contentOpened}) => switch (status) {
    'running' => 3,
    'agreed' => contentOpened ? 2 : 1,
    _ => 0,
  };
}
