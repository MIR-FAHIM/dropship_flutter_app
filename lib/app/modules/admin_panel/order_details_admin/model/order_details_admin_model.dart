class OrderDetailsAdminModel {
  OrderDetailsAdminModel.fromJson(Map<String, dynamic> json)
    : _json = Map.unmodifiable(json);

  final Map<String, dynamic> _json;

  int get id => _int(_json['id']);
  String get orderNumber => _string(_json['order_number']);
  String get paymentStatus => _string(_json['payment_status']);
  String get customerName => _string(_json['customer_name']);
  String get customerPhone => _string(_json['customer_phone']);
  String get shippingAddress => _string(_json['shipping_address']);
  String get zone => _string(_json['zone']);
  String get district => _string(_json['district']);
  String get area => _string(_json['area']);
  String get note => _string(_json['note']);
  String get adminNote => _string(_json['admin_note']);
  String get advanceStatus => _string(_json['advance_status']);
  String get advancePaymentMethod => _string(_json['advance_payment_method']);
  String get advanceTransactionId => _string(_json['advance_trx_id']);
  String get advanceSenderPhone => _string(_json['advance_sender_phone']);
  String get courierAccountOwner => _string(_json['courier_account_owner']);
  String get courierPayoutStatus => _string(_json['courier_payout_status']);
  String get createdAt => _string(_json['created_at']);
  String get statusName => _string(status['name']);
  String get statusType => _string(status['type']);
  String get vendorName => _string(vendor['shop_name']);
  String get vendorContact => _string(vendor['contact_person']);
  String get resellerName => _string(user['name']);
  String get resellerPhone => _string(user['phone']);
  String get resellerEmail => _string(user['email']);

  double get subtotal => _double(_json['subtotal']);
  double get resellerPrice => _double(_json['reseller_price']);
  double get shippingFee => _double(_json['shipping_fee']);
  double get advanceAmount => _double(_json['advance_amount']);
  double get discount => _double(_json['discount']);
  double get total => _double(_json['total']);
  double get resellerProfit => _double(_json['reseller_profit']);
  double get remainingCod => _double(_json['remaining_cod']);
  double? get actualCourierFee => _nullableDouble(_json['actual_courier_fee']);
  double? get actualCodFee => _nullableDouble(_json['actual_cod_fee']);
  double? get actualCourierCost =>
      _nullableDouble(_json['actual_courier_cost']);
  double? get courierNetPayout => _nullableDouble(_json['courier_net_payout']);

  bool get courierCostConfirmed => _bool(_json['courier_cost_confirmed']);
  bool get hasConsignment => _bool(_json['has_consignment']);
  bool get isEditable => _bool(_json['is_editable']);
  bool get isCarrybeePaid => _bool(_json['is_carrybee_paid']);

  Map<String, dynamic> get status => _map(_json['status']);
  Map<String, dynamic> get user => _map(_json['user']);
  Map<String, dynamic> get vendor => _map(_json['vendor']);
  Map<String, dynamic> get deliveryMan => _map(_json['delivery_man']);
  Map<String, dynamic> get deliveryInformation =>
      _map(_json['delivery_information']);
  Map<String, dynamic> get advanceTransaction =>
      _map(_json['advance_transaction']);
  Map<String, dynamic> get advanceRefundTransaction =>
      _map(_json['advance_refund_transaction']);
  Map<String, dynamic> get carryBeeDraft => _map(_json['carry_bee_draft']);

  List<OrderDetailsItemAdminModel> get items => _list(
    _json['items'],
  ).map(OrderDetailsItemAdminModel.fromJson).toList(growable: false);

  List<OrderStatusHistoryAdminModel> get statusHistory => _list(
    _json['status_history'],
  ).map(OrderStatusHistoryAdminModel.fromJson).toList(growable: false);

  List<Map<String, dynamic>> get settlements => _list(_json['settlements']);
}

class OrderDetailsItemAdminModel {
  OrderDetailsItemAdminModel.fromJson(Map<String, dynamic> json) : _json = json;

  final Map<String, dynamic> _json;

  String get productName => _string(_json['product_name']);
  String get sku => _string(_json['sku']);
  String get note => _string(_json['note']);
  int get quantity => _int(_json['qty']);
  double get unitPrice => _double(_json['unit_price']);
  double get adminPrice => _double(_json['admin_price']);
  double get resellerPrice => _double(_json['reseller_price']);
  double get lineTotal => _double(_json['line_total']);
  double get resellerProfit => _double(_json['line_total_reseller_profit']);
  String get shopName => _string(_map(_json['shop'])['shop_name']);
  String get productImageUrl =>
      _string(_map(_map(_json['product'])['primary_image'])['url']);

  Map<String, dynamic> get attribute => _map(_json['product_attribute']);
}

class OrderStatusHistoryAdminModel {
  OrderStatusHistoryAdminModel.fromJson(Map<String, dynamic> json)
    : _json = json;

  final Map<String, dynamic> _json;

  String get note => _string(_json['note']);
  String get source => _string(_json['source']);
  String get createdAt => _string(_json['created_at']);
  String get statusName => _string(_map(_json['status'])['name']);
}

Map<String, dynamic> _map(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

List<Map<String, dynamic>> _list(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
}

String _string(dynamic value) => value?.toString() ?? '';

int _int(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

double? _nullableDouble(dynamic value) => value == null
    ? null
    : (value is num ? value.toDouble() : double.tryParse('$value'));

bool _bool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  return value?.toString() == '1' || value?.toString().toLowerCase() == 'true';
}
