import '../../../../api_providers/json_api.dart';
import '../../checkout_dropshipper/model/cart_item.dart';
import '../../checkout_dropshipper/model/order_math.dart' show toPaisa;
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart' show uploadUrl;
import 'order_stage.dart';

class OrderItem {
  OrderItem.fromJson(Map<String, dynamic> json)
    : name = '${json['product_name'] ?? '—'}',
      sku = '${json['sku'] ?? ''}',
      qty = asNumber(json['qty']).toInt(),
      image = uploadUrl(asMap(json['product'])['primary_image']),
      variant = CartItem.variantOf(asMap(json['product_attribute']));

  final String name;
  final String sku;
  final int qty;
  final String? image;
  final String variant;
}

/// One order, from the list or (with more in it) the details.
class DropshipOrder {
  DropshipOrder.fromJson(this.json)
    : id = asNumber(json['id']).toInt(),
      status = _status(json['status']),
      statusId = asNumber(asMap(json['status'])['id']).toInt(),
      items = asRows(json['items']).map(OrderItem.fromJson).toList(),
      history = asRows(json['status_history']);

  final Map<String, dynamic> json;
  final int id;
  final String status;
  final int statusId;
  final List<OrderItem> items;

  /// Newest first: {status: {name}, note, created_at}.
  final List<Map<String, dynamic>> history;

  static String _status(dynamic value) =>
      (value is Map ? '${value['name'] ?? ''}' : '${value ?? ''}').trim();

  String _text(String key) => '${json[key] ?? ''}'.trim();

  String get number =>
      _text('order_number').isEmpty ? '#$id' : _text('order_number');
  String get customer => _text('customer_name');
  String get phone => _text('customer_phone');
  String get address => _text('shipping_address');
  String get zone => _text('zone');
  String get note => _text('note');
  String get paymentMethod => _text('payment_method');
  dynamic get createdAt => json['created_at'];

  /// The courier's stage, unless it says the same as [status].
  String get stage {
    final label = OrderSection.stageLabel(_text('journey'));
    return label.toLowerCase() == status.toLowerCase() ? '' : label;
  }

  /// The customer's cash was collected. Not the payout of the profit.
  bool get isCollected => _text('payment_status').toLowerCase() == 'paid';

  /* ------------------------------------------------------------- money */

  Map<String, dynamic> get _delivery => asMap(json['delivery_information']);

  num get total => asNumber(json['grand_total'] ?? json['total']);
  num get profit => asNumber(json['reseller_profit']);
  num get deliveryCharge => asNumber(json['shipping_fee']);

  /// What the courier collects from the customer.
  num get cod => asNumber(
    _delivery['collectable_amount'] ?? json['remaining_cod'] ?? total,
  );

  /// With its paisa, as the server counts it.
  num get codFee => toPaisa(cod * 0.01);

  /// What the products cost the dropshipper, so that the lines add up.
  num get cost => toPaisa(cod - deliveryCharge - codFee - profit);

  num get margin => total > 0 ? profit / total * 100 : 0;

  /// The invoice that pays this order's profit.
  ({String number, String status})? get payout {
    final invoice = asMap(asMap(json['invoices'])['dropshipper']);
    final number = '${invoice['invoice_number'] ?? ''}';
    if (number.isEmpty) return null;
    return (number: number, status: '${invoice['status'] ?? ''}');
  }

  /* ----------------------------------------------------------- courier */

  /// The courier's number of the parcel, or empty.
  String get consignment {
    for (final value in [
      _delivery['consignment_id'],
      json['consignment_id'],
      asMap(json['carry_bee_draft'])['consignment_id'],
      json['tracking_number'],
      json['tracking_code'],
      _delivery['tracking_number'],
    ]) {
      final text = '${value ?? ''}'.trim();
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  /* ----------------------------------------------------------- deposit */

  String get _depositStatus => _text('advance_status');

  /// Completed, cancelled, returned or lost: nothing is paid for it any more.
  bool get isClosed => const {7, 8, 9, 10, 11, 12}.contains(statusId);

  bool get isDepositDue =>
      !isClosed && const {'pending', 'rejected'}.contains(_depositStatus);
  bool get isDepositRejected => _depositStatus == 'rejected';
  bool get isDepositHeld =>
      _depositStatus == 'approved' && asNumber(json['advance_amount']) > 0;

  num get deposit {
    final amount = asNumber(json['advance_amount']);
    return amount > 0 ? amount : 130;
  }

  String get depositMethod => _text('advance_payment_method').toUpperCase();
  String get depositTrx => _text('advance_trx_id');

  Map<String, dynamic> get _shortfall => asMap(json['advance_shortfall']);
  num get wallet => asNumber(_shortfall['available_wallet_balance']);
  num get fromWallet => wallet.clamp(0, deposit);
  num get toRecharge =>
      _shortfall.isEmpty ? deposit : asNumber(_shortfall['recharge_needed']);

  /// A payment that waits for the admin: {amount, method, trx}.
  ({num? amount, String method, String trx})? get waiting {
    final recharge = asMap(_shortfall['pending_recharge']);
    if (recharge.isNotEmpty) {
      return (
        amount: asNumber(recharge['amount']),
        method: '${recharge['payment_method'] ?? ''}'.toUpperCase(),
        trx: '${recharge['trx_id'] ?? ''}',
      );
    }
    if (isDepositRejected || depositTrx.isEmpty) return null;
    return (amount: null, method: depositMethod, trx: depositTrx);
  }
}
