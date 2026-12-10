import '../../../../api_providers/api_url.dart';

class OrderAdminModel {
  const OrderAdminModel({
    required this.id,
    required this.userId,
    required this.orderNumber,
    required this.status,
    required this.paymentStatus,
    required this.customerName,
    required this.customerPhone,
    required this.shippingAddress,
    required this.total,
    required this.resellerProfit,
    required this.createdAt,
    required this.items,
    required this.paymentProgress,
    required this.hasConsignment,
    required this.advance,
    this.user,
    this.vendor,
    this.deliveryInformation = const {},
    this.district,
    this.area,
    this.zone,
  });

  factory OrderAdminModel.fromJson(Map<String, dynamic> json) {
    return OrderAdminModel(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      orderNumber: _string(json['order_number']),
      status: OrderStatusAdminModel.fromJson(_map(json['status'])),
      paymentStatus: _string(json['payment_status']),
      customerName: _string(json['customer_name']),
      customerPhone: _string(json['customer_phone']),
      shippingAddress: _string(json['shipping_address']),
      total: _double(json['total']),
      resellerProfit: _double(json['reseller_profit']),
      createdAt: _string(json['created_at']),
      district: _string(json['district']),
      area: _string(json['area']),
      zone: _string(json['zone']),
      user: _map(json['user']).isEmpty
          ? null
          : OrderUserAdminModel.fromJson(_map(json['user'])),
      vendor: _map(json['vendor']).isEmpty
          ? null
          : OrderVendorAdminModel.fromJson(_map(json['vendor'])),
      deliveryInformation: _map(json['delivery_information']),
      items: _list(
        json['items'],
      ).map(OrderItemAdminModel.fromJson).toList(growable: false),
      paymentProgress: OrderPaymentProgressAdminModel.fromJson(
        _map(json['payment_progress']),
      ),
      hasConsignment:
          _bool(json['has_consignment']) ||
          _string(json['consignment_id']).isNotEmpty ||
          _string(
            _map(json['delivery_information'])['consignment_id'],
          ).isNotEmpty,
      advance: OrderAdvanceAdminModel.fromJson(json),
    );
  }

  final int id;
  final int userId;
  final String orderNumber;
  final OrderStatusAdminModel status;
  final String paymentStatus;
  final String customerName;
  final String customerPhone;
  final String shippingAddress;
  final double total;
  final double resellerProfit;
  final String createdAt;
  final String? district;
  final String? area;
  final String? zone;
  final OrderUserAdminModel? user;
  final OrderVendorAdminModel? vendor;
  final Map<String, dynamic> deliveryInformation;
  final List<OrderItemAdminModel> items;
  final OrderPaymentProgressAdminModel paymentProgress;
  final bool hasConsignment;
  final OrderAdvanceAdminModel advance;

  bool get hasCourierIssue =>
      _bool(deliveryInformation['issue_flag']) ||
      _bool(deliveryInformation['needs_review']);

  String get courierIssueReason {
    final reasons = [
      if (_bool(deliveryInformation['issue_flag']))
        _string(deliveryInformation['issue_reason']),
      if (_bool(deliveryInformation['needs_review']))
        _string(deliveryInformation['review_reason']),
    ].where((reason) => reason.trim().isNotEmpty).toList();
    if (reasons.isNotEmpty) return reasons.join(' · ');
    return _bool(deliveryInformation['needs_review'])
        ? 'Needs review'
        : 'Courier issue';
  }
}

class OrderStatusAdminModel {
  const OrderStatusAdminModel({
    this.id,
    this.name = '',
    this.type = '',
    this.isActive = true,
  });

  factory OrderStatusAdminModel.fromJson(Map<String, dynamic> json) =>
      OrderStatusAdminModel(
        id: _nullableInt(json['id']),
        name: _string(json['name']),
        type: _string(json['type']),
        isActive: _bool(json['is_active'], defaultValue: true),
      );

  final int? id;
  final String name;
  final String type;
  final bool isActive;
}

class OrderUserAdminModel {
  const OrderUserAdminModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.completedOrderCount,
  });

  factory OrderUserAdminModel.fromJson(Map<String, dynamic> json) =>
      OrderUserAdminModel(
        id: _int(json['id']),
        name: _string(json['name']),
        phone: _string(json['phone']),
        completedOrderCount: _nullableInt(json['completed_order_count']),
      );

  final int id;
  final String name;
  final String phone;
  final int? completedOrderCount;
}

class OrderVendorAdminModel {
  const OrderVendorAdminModel({
    required this.id,
    required this.shopName,
    required this.ownerName,
    required this.phone,
  });

  factory OrderVendorAdminModel.fromJson(Map<String, dynamic> json) =>
      OrderVendorAdminModel(
        id: _int(json['id']),
        shopName: _string(json['shop_name']),
        ownerName: _string(json['owner_name']),
        phone: _string(json['whatsapp'] ?? json['emergency_contact']),
      );

  final int id;
  final String shopName;
  final String ownerName;
  final String phone;
}

class OrderItemAdminModel {
  const OrderItemAdminModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.shopName,
    required this.quantity,
    required this.lineTotal,
    required this.imageUrl,
  });

  factory OrderItemAdminModel.fromJson(Map<String, dynamic> json) {
    final product = _map(json['product']);
    final primaryImage = _map(product['primary_image']);
    final externalImage = _string(primaryImage['external_link']);
    final imageUrl = _string(primaryImage['url']);
    final fileName = _string(primaryImage['file_name']);
    final image = externalImage.isNotEmpty
        ? externalImage
        : imageUrl.isNotEmpty
        ? imageUrl
        : fileName.isEmpty
        ? ''
        : fileName.startsWith('http')
        ? fileName
        : '${Uri.parse(ApiClient.baseUrl).origin}/storage/app/public/${fileName.replaceFirst(RegExp(r'^/+'), '')}';
    return OrderItemAdminModel(
      id: _int(json['id']),
      productId: _int(json['product_id']),
      productName: _string(json['product_name']),
      shopName: _string(_map(json['shop'])['shop_name']),
      quantity: _int(json['qty']),
      lineTotal: _double(json['line_total']),
      imageUrl: image,
    );
  }

  final int id;
  final int productId;
  final String productName;
  final String shopName;
  final int quantity;
  final double lineTotal;
  final String imageUrl;
}

class OrderAdvanceAdminModel {
  const OrderAdvanceAdminModel({
    required this.status,
    required this.amount,
    required this.method,
    required this.adminNote,
    required this.isRefunded,
  });

  factory OrderAdvanceAdminModel.fromJson(Map<String, dynamic> json) =>
      OrderAdvanceAdminModel(
        status: _string(json['advance_status']).isEmpty
            ? 'none'
            : _string(json['advance_status']),
        amount: _double(json['advance_amount']),
        method: _string(json['advance_payment_method']),
        adminNote: _string(json['advance_admin_note']),
        isRefunded: _map(json['advance_refund_transaction']).isNotEmpty,
      );

  final String status;
  final double amount;
  final String method;
  final String adminNote;
  final bool isRefunded;

  String get displayStatus {
    if (isRefunded || status == 'released' || status == 'refunded') {
      return 'Released / refunded';
    }
    if (amount <= 0 || status == 'none') return 'No advance';
    return switch (status) {
      'pending' || 'submitted' => 'Pending verification',
      'approved' => 'Advance approved',
      'rejected' => 'Rejected',
      _ => status,
    };
  }
}

class OrderPaymentProgressAdminModel {
  const OrderPaymentProgressAdminModel({
    required this.stage,
    required this.carrybee,
    required this.dropshipper,
    required this.supplier,
  });

  factory OrderPaymentProgressAdminModel.fromJson(Map<String, dynamic> json) =>
      OrderPaymentProgressAdminModel(
        stage: _string(json['stage']),
        carrybee: PaymentStepAdminModel.fromJson(_map(json['carrybee'])),
        dropshipper: PaymentStepAdminModel.fromJson(_map(json['dropshipper'])),
        supplier: PaymentStepAdminModel.fromJson(_map(json['supplier'])),
      );

  final String stage;
  final PaymentStepAdminModel carrybee;
  final PaymentStepAdminModel dropshipper;
  final PaymentStepAdminModel supplier;

  String get label => switch (stage) {
    'cancelled' => 'Cancelled',
    'returning' => 'Returning',
    'not_delivered' => 'Not delivered',
    'carrybee_pending' => 'CarryBee pending',
    'both_pending' => 'Dropshipper + Supplier pending',
    'dropshipper_pending' => 'Dropshipper pending',
    'supplier_pending' => 'Supplier pending',
    'completed' => '✓ Completed',
    _ => 'Payment progress',
  };
}

class PaymentStepAdminModel {
  const PaymentStepAdminModel({
    required this.applicable,
    required this.paid,
    required this.amount,
    this.invoiceId,
    this.paidTo,
    this.paidAt = '',
    this.direction = '',
  });

  factory PaymentStepAdminModel.fromJson(Map<String, dynamic> json) =>
      PaymentStepAdminModel(
        applicable: _bool(json['applicable']),
        paid: _bool(json['paid']),
        amount: _double(json['amount']),
        invoiceId: json['invoice_id']?.toString(),
        paidTo: json['paid_to']?.toString(),
        paidAt: _string(json['paid_at']),
        direction: _string(json['direction']),
      );

  final bool applicable;
  final bool paid;
  final double amount;
  final String? invoiceId;
  final String? paidTo;
  final String paidAt;
  final String direction;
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

int? _nullableInt(dynamic value) => value == null
    ? null
    : (value is num ? value.toInt() : int.tryParse('$value'));

double _double(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

bool _bool(dynamic value, {bool defaultValue = false}) {
  if (value == null) return defaultValue;
  if (value is bool) return value;
  if (value is num) return value != 0;
  return value.toString() == '1' || value.toString().toLowerCase() == 'true';
}
