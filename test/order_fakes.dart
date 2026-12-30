import 'dropshipper_test_app.dart';

/// Invented orders for the order pages.
Map<String, dynamic> fakeListOrder(int id) => {
  'id': id,
  'order_number': 'ORD-TEST-$id',
  'status': {'id': 4, 'name': 'Shipped'},
  'journey': 'active.at_sorting',
  'payment_status': id == 2 ? 'paid' : 'unpaid',
  'customer_name': 'Karim Test',
  'customer_phone': '01711111111',
  'total': 990,
  'shipping_fee': 130,
  'reseller_profit': id == 3 ? -20 : 400.1,
  'created_at': '2026-12-28T04:00:00Z',
  'delivery_information': id == 1
      ? {'collectable_amount': 990, 'consignment_id': 'CB-1001'}
      : null,
  'items': [
    {'id': 1, 'product_name': 'Desk Lamp', 'qty': 1, 'product': null},
  ],
  'invoices': {
    'dropshipper': id == 2
        ? {'invoice_number': 'PAY 7', 'status': 'paid'}
        : null,
  },
};

Map<String, dynamic> orderPage(Iterable<int> ids, {int pages = 1}) =>
    FakeApi.data({
      'data': [for (final id in ids) fakeListOrder(id)],
      'last_page': pages,
      'total': 20,
      'journey_counts': {
        'sections': {'all': 20, 'new': 3, 'active': 17},
        'stages': {'active.at_sorting': 12, 'active.in_transit': 5},
      },
    });

Map<String, dynamic> fakeDetails({
  int statusId = 1,
  String deposit = 'pending',
  num wallet = 50,
  Map<String, dynamic>? recharge,
  String? trx,
}) => {
  ...fakeListOrder(1),
  'status': {'id': statusId, 'name': statusId == 7 ? 'Cancelled' : 'Pending'},
  'shipping_address': 'House 12, Kaliakair, Gazipur',
  'zone': 'Outside District',
  'note': 'Call first',
  'items': [
    {
      'id': 1,
      'product_name': 'Desk Lamp',
      'sku': 'p1v3',
      'qty': 2,
      'product_attribute': {
        'attribute': {'name': 'Color'},
        'value': {'value': 'Red'},
      },
    },
  ],
  'status_history': [
    {
      'status': {'name': 'Pending'},
      'note': 'Order placed',
      'created_at': '2026-12-28T04:00:00Z',
    },
  ],
  'advance_status': deposit,
  'advance_amount': 130,
  'advance_trx_id': trx,
  'advance_payment_method': deposit == 'approved' ? 'wallet' : null,
  'advance_shortfall': deposit == 'approved'
      ? null
      : {
          'available_wallet_balance': wallet,
          'recharge_needed': wallet >= 130 ? 0 : 130 - wallet,
          'pending_recharge': recharge,
        },
};

void addOrderAnswers(FakeApi api) => api
  ..defaults.addAll({
    'GET orders/list/9': orderPage([
      for (var id = 1; id <= 15; id++) id,
    ], pages: 2),
    'GET orders/details/1': FakeApi.data(fakeDetails()),
    'GET orders/1/courier-events': FakeApi.data({
      'consignment_id': 'CB-1001',
      'tracking': {
        'stage_label': 'Delivery on hold',
        'attempt': 1,
        'rider_name': 'Rider Test',
        'rider_phone': '01722222222',
        'issue_flag': 'delivery',
        'issue_reason': 'Customer did not answer',
        'needs_review': false,
        'collected_amount': null,
      },
      'events': [
        {
          'id': 1,
          'event': 'order.picked',
          'label': 'Picked up',
          'time': '2026-12-28T05:00:00Z',
        },
        {
          'id': 2,
          'event': 'order.delivery-on-hold',
          'label': 'Delivery on hold',
          'time': '2026-12-29T05:00:00Z',
          'reason': 'No answer',
          'attempt': 1,
        },
      ],
    }),
    'GET orders/check-advance-requirement': FakeApi.data({
      'requires_advance': true,
      'completed_orders_count': 2,
      'min_orders_threshold': 5,
    }),
    'GET delivery-companies/carrybee/track/CB-1001': FakeApi.data({
      'data': {
        'consignment_id': 'CB-1001',
        'transfer_status': 'In_Transit',
        'collectable_amount': 990,
        'created_at': '2026-12-28T04:00:00Z',
        'updated_at': '2026-12-29T04:00:00Z',
        'recipient_name': 'Karim Test',
        'recipient_address': 'House 12',
      },
      'local_delivery_info': {'order_number': 'ORD-TEST-1'},
    }),
  })
  ..secondPage['GET orders/list/9'] = orderPage([
    for (var id = 15; id <= 20; id++) id,
  ], pages: 2);
