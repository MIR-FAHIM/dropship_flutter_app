import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

/// An order a customer left on the dropshipper's own landing page.
class StoreOrder {
  StoreOrder.fromJson(this.json)
    : id = asNumber(json['id']).toInt(),
      code = '${json['tracking_code'] ?? ''}',
      customer = '${json['customer_name'] ?? ''}',
      phone = '${json['customer_phone'] ?? ''}',
      address = '${json['customer_address'] ?? ''}',
      quantity = asNumber(json['quantity'] ?? 1).toInt(),
      price = asNumber(json['selling_price']),
      delivery = asNumber(json['delivery_charge']),
      total = asNumber(json['total_amount']),
      status = '${json['status'] ?? 'pending'}',
      orderId = int.tryParse('${json['order_id'] ?? json['main_order_id']}'),
      fromFacebook =
          json['from_facebook_ad'] == true || json['from_facebook_ad'] == 1;

  static const passedStatus = 'passed_to_reseller_brain';
  static const statuses = {
    'pending': 'Pending',
    passedStatus: 'Passed to ResellerBrain',
    'cancelled': 'Cancelled',
  };

  final Map<String, dynamic> json;
  final int id;
  final String code;
  final String customer;
  final String phone;
  final String address;
  final int quantity;
  final num price;
  final num delivery;
  final num total;
  final String status;

  /// The real order made of it, or null.
  final int? orderId;
  final bool fromFacebook;

  bool get passed => orderId != null || status == passedStatus;

  String get statusName => statuses[status] ?? status;

  Map<String, dynamic> get _page => asMap(json['reseller_product_page']);

  String get product {
    final name =
        asMap(json['product'])['name'] ??
        asMap(_page['product'])['name'] ??
        json['product_name'];
    return '${name ?? '-'}';
  }

  String get pageTitle =>
      '${_page['custom_title'] ?? json['reseller_product_page_id'] ?? '-'}';

  /// upazila, district or division
  String place(String kind) => '${asMap(json[kind])['name'] ?? '-'}';

  /// Which advert brought the customer, or empty.
  String get advert {
    final source = '${json['utm_source'] ?? ''}';
    if (!fromFacebook && source.isEmpty) return '';
    final campaign = '${json['utm_campaign'] ?? ''}';
    final ad = '${json['utm_content'] ?? ''}';
    return [
      fromFacebook ? 'Facebook / Instagram ad' : source,
      if (campaign.isNotEmpty) 'campaign: $campaign',
      if (ad.isNotEmpty) 'ad: $ad',
    ].join(' · ');
  }

  /// What our server told Facebook about the order, or empty.
  String get sentToFacebook {
    final bought = json['meta_purchase_sent_at'];
    final delivered = json['meta_delivered_sent_at'];
    final error = '${json['meta_last_error'] ?? ''}';
    if (bought == null && delivered == null && error.isEmpty) return '';
    return [
      'Purchase ${bought == null ? '—' : '✓'} · '
          'Delivered ${delivered == null ? '—' : '✓'}',
      if (error.isNotEmpty) error,
    ].join('\n');
  }
}
