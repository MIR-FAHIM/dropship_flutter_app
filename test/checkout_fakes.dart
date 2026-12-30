import 'dropshipper_test_app.dart';
import 'product_fakes.dart';

/// An invented cart, places and orders for the checkout pages.
Map<String, dynamic> fakeCartItem(int id, {int qty = 2, bool on = true}) => {
  'id': id,
  'product_id': id,
  'product': {...fakeProduct(id), 'is_orderable': on},
  'qty': qty,
  'admin_price': 450,
  'reseller_price': 800,
  'note': id == 1 ? 'Red box' : null,
  'shop': {
    'district': {'id': 47, 'name': 'Dhaka'},
  },
  'product_attribute': {
    'attribute': {'name': 'Color'},
    'value': {'value': 'Red'},
  },
};

Map<String, dynamic> fakeCart(List<Map<String, dynamic>> items) =>
    FakeApi.data({
      'id': 5,
      'total_items': items.fold(0, (sum, item) => sum + (item['qty'] as int)),
      'items': items,
    });

Map<String, dynamic> fakeOrder({
  num total = 990,
  String? phone,
  DateTime? at,
}) => {
  'id': 321,
  'order_number': 'ORD-20261229-ABC123',
  'total': total,
  'customer_phone': phone ?? '01711111111',
  'created_at': (at ?? DateTime.now()).toUtc().toIso8601String(),
};

void addCheckoutAnswers(FakeApi api) {
  addProductAnswers(api);
  api.defaults.addAll({
    'GET carts/active/9': fakeCart([fakeCartItem(1), fakeCartItem(3, qty: 1)]),
    'GET address/divisions': FakeApi.data([
      {'id': 3, 'name': 'Dhaka'},
      {'id': 6, 'name': 'Khulna'},
    ]),
    'GET address/districts/3': FakeApi.data([
      {'id': 47, 'division_id': 3, 'name': 'Dhaka'},
      {'id': 41, 'division_id': 3, 'name': 'Gazipur'},
    ]),
    'GET address/upazilas/41': FakeApi.data([
      {'id': 401, 'district_id': 41, 'name': 'Kaliakair'},
      {'id': 402, 'district_id': 41, 'name': 'Sreepur'},
    ]),
    'GET deliveries/delivery-charge': FakeApi.data({
      'charge': 130,
      'zone': 'Outside District',
    }),
    'GET orders/check-advance-requirement': FakeApi.data({
      'requires_advance': true,
      'completed_orders_count': 2,
      'min_orders_threshold': 5,
      'available_wallet_balance': 200,
    }),
    'POST orders/checkout': FakeApi.data(fakeOrder()),
    'GET orders/list/9': FakeApi.data({'data': <Object>[]}),
  });
}
