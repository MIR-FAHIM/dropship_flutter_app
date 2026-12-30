import 'package:dropship_flutter_app/app/modules/dropshipper_panel/checkout_dropshipper/controller/cart_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/checkout_dropshipper/controller/checkout_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/checkout_dropshipper/controller/customer_form.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/checkout_dropshipper/controller/quick_order_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/checkout_dropshipper/model/order_math.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'checkout_fakes.dart';
import 'dropshipper_test_app.dart';
import 'product_fakes.dart';

const _place = 'POST orders/checkout';
const _attempt = 'POST checkout-attempts';

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find();
  CheckoutController checkout() => Get.find();
  QuickOrderController quick() => Get.find();

  void orderTest(
    String name,
    String path,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
    Size size = const Size(360, 3200),
  }) => appTest(
    name,
    (tester, api) async {
      root().open(path);
      await settle(tester);
      await body(tester, api);
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
    size: size,
    prepare: (api) {
      addCheckoutAnswers(api);
      prepare?.call(api);
    },
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.tap(finder.first);
    await settle(tester);
  }

  Future<void> pick(WidgetTester tester, String field, String name) async {
    await tap(tester, find.text('$field সিলেক্ট করুন'));
    await tester.tap(find.widgetWithText(ListTile, name));
    await settle(tester);
  }

  /// Fills in the customer by hand, as a person would.
  Future<void> fill(WidgetTester tester, CustomerForm form) async {
    form.nameField.text = 'Karim Test';
    form.phoneField.text = '+880 1711-111111';
    form.addressField.text = 'House 12, Road 4';
    await pick(tester, 'বিভাগ', 'Dhaka');
    await pick(tester, 'জেলা', 'Gazipur');
    await pick(tester, 'থানা / উপজেলা', 'Kaliakair');
  }

  Future<void> toSummary(WidgetTester tester) async {
    await fill(tester, quick().customer);
    await tap(tester, find.text('পরের ধাপ'));
    expect(root().path.value, '/app/checkout?quick=1');
  }

  group('rules', () {
    test('profit keeps the paisa of the COD fee, as the server does', () {
      const math = QuickOrderMath(collection: 1240, cost: 900, charge: 130);
      expect(math.codFee, 12.4);
      expect(math.profit, 197.6);
      expect(signedTaka(-35.5), '−৳35.5');
    });

    test('address gets thana and district once', () {
      String full(String typed) => fullAddress(typed, 'Mirpur', 'Dhaka');
      expect(full('House 1'), 'House 1, Mirpur, Dhaka');
      expect(full('House 1, dhaka , '), 'House 1, Mirpur, Dhaka');
      expect(full('House 1, Mirpur'), 'House 1, Mirpur, Dhaka');
      expect(full('House 1, Mirpur, Dhaka'), 'House 1, Mirpur, Dhaka');
      expect(full('New Dhakaiya'), 'New Dhakaiya, Mirpur, Dhaka');
      expect(full('  '), '');
    });

    test('deposit: only the missing part', () {
      final rule = AdvanceRule.fromJson({
        'requires_advance': true,
        'available_wallet_balance': '50.25',
      });
      expect(rule.missing(130), 79.75);
      expect(rule.missing(50), 0);
    });
  });

  orderTest(
    'quick order: suggested price, checks, attempt record',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      expect(quick().collection.value, 990);
      await tap(tester, find.byTooltip('বাড়ান'));
      expect(quick().collection.value, 1980, reason: 'follows the quantity');
      await tester.enterText(find.byKey(const ValueKey('collection')), '1500');
      await tap(tester, find.byTooltip('কমান'));
      expect(quick().collection.value, 1500, reason: 'typed by hand stays');

      await tap(tester, find.text('পরের ধাপ'));
      expect(find.text('কাস্টমারের পুরো নাম লিখুন'), findsOneWidget);
      expect(api.bodies[_attempt]['outcome'], 'blocked');
      final uid = api.bodies[_attempt]['uid'];
      expect(
        uid,
        matches(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      );

      await fill(tester, quick().customer);
      expect(api.bodies['GET deliveries/delivery-charge'], {
        'customer_district_id': '41',
        'division_id': '3',
      });
      await tester.enterText(find.byKey(const ValueKey('collection')), '500');
      await tap(tester, find.text('পরের ধাপ'));
      expect(find.textContaining('যেন লাভ থাকে'), findsOneWidget);
      expect(root().path.value, '/app/productdetails/1?quick=1');

      await tester.enterText(find.byKey(const ValueKey('collection')), '990');
      await tap(tester, find.text('পরের ধাপ'));
      expect(api.bodies[_attempt]['outcome'], 'continued');
      expect(api.bodies[_attempt]['uid'], uid);
      expect(api.count(_place), 0, reason: 'nothing ordered before confirming');
      expect(find.text('+৳400.1'), findsOneWidget);

      // Back to the form: everything is still there.
      await tap(tester, find.text('তথ্য পরিবর্তন'));
      expect(quick().customer.name, 'Karim Test');
      expect(quick().collection.value, 990);
    },
  );

  orderTest(
    'quick order is placed once, pay later',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      await toSummary(tester);
      final uid = quick().attemptId;
      final button = find.text('অর্ডার নিশ্চিত করুন');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.tap(button);
      await settle(tester);
      expect(api.count(_place), 1);
      expect(api.bodies[_place], {
        'user_id': 9,
        'customer_name': 'Karim Test',
        'customer_phone': '01711111111',
        'shipping_address': 'House 12, Road 4, Kaliakair, Gazipur',
        'division': 'Dhaka',
        'district': 'Gazipur',
        'area': 'Kaliakair',
        'thana': 'Kaliakair',
        'zone': 'Outside District',
        'delivery_charge': 130,
        'customer_collection_amount': 990,
        'collection_amount': 990,
        'note': '',
        'checkout_attempt_uid': uid,
        'product_id': 1,
        'qty': 1,
        'attribute_id': 21,
        'items': [
          {'product_id': 1, 'qty': 1, 'attribute_id': 21},
        ],
        'advance_payment_method': 'pay_later',
        'pay_from_wallet': false,
        'advance_amount': 130,
      });
      expect(find.text('ORD-20261229-ABC123'), findsOneWidget);
      expect(find.textContaining('২৪ ঘণ্টার'), findsOneWidget);
      await tap(tester, find.text('অর্ডারের বিস্তারিত দেখুন'));
      expect(root().path.value, '/app/orders-details/321');
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(root().path.value, '/app/order');
      // Back does not lead to the finished form.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(root().path.value, '/app/dashboard-new');
      // A new order starts empty, with its own attempt.
      root().open('/app/productdetails/1?quick=1');
      await settle(tester);
      expect(quick().customer.name, '');
      expect(quick().attemptId, isNot(uid));
    },
  );

  orderTest('deposit from the wallet', '/app/productdetails/1?quick=1', (
    tester,
    api,
  ) async {
    await toSummary(tester);
    await tap(tester, find.text('এখনই ওয়ালেট থেকে'));
    await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
    expect(api.bodies[_place]['advance_payment_method'], 'wallet');
    expect(api.bodies[_place]['pay_from_wallet'], true);
    expect(find.textContaining('জমা রাখা হয়েছে'), findsOneWidget);
  });

  orderTest(
    'wallet can not be chosen when it is too little',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      await toSummary(tester);
      await tap(tester, find.text('এখনই ওয়ালেট থেকে'));
      expect(checkout().payFromWallet.value, isFalse);
      expect(find.textContaining('শুধু বাকি ৳80'), findsOneWidget);
    },
    prepare: (api) => api.answers['GET orders/check-advance-requirement'] = (
      200,
      FakeApi.data({'requires_advance': true, 'available_wallet_balance': 50}),
    ),
  );

  orderTest(
    'no order while the deposit rule is unknown',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      await toSummary(tester);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      expect(api.count(_place), 0);
      expect(find.textContaining('অর্ডারের নিয়ম আনা যায়নি'), findsOneWidget);
    },
    prepare: (api) =>
        api.answers['GET orders/check-advance-requirement'] = (500, {}),
  );

  orderTest(
    'a refused order says why and can be sent again',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      api.answers[_place] = (
        422,
        {'status': 'failed', 'message': 'Not enough'},
      );
      await toSummary(tester);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      expect(find.text('Not enough'), findsOneWidget);
      expect(checkout().unsure.value, isFalse);
      expect(api.count('GET orders/list/9'), 0);
      api.answers.remove(_place);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      expect(checkout().placed.value, isNotNull);
    },
  );

  orderTest(
    'lost answer: the order is found in the list',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      api.answers[_place] = (504, {});
      api.answers['GET orders/list/9'] = (
        200,
        FakeApi.data({
          'data': [
            fakeOrder(at: DateTime.now().subtract(const Duration(hours: 2))),
            {...fakeOrder(), 'id': 322, 'order_number': 'ORD-FOUND'},
          ],
        }),
      );
      await toSummary(tester);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      expect(find.text('ORD-FOUND'), findsOneWidget);
    },
  );

  orderTest(
    'lost answer: asks before sending it a second time',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      api.answers[_place] = (504, {});
      await toSummary(tester);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      expect(find.textContaining('নিশ্চিত নই'), findsOneWidget);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      await tester.tap(find.text('না'));
      await settle(tester);
      expect(api.count(_place), 1);
      api.answers.remove(_place);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      await tester.tap(find.text('আবার জমা দিন'));
      await settle(tester);
      expect(api.count(_place), 2);
      expect(checkout().placed.value, isNotNull);
    },
  );

  orderTest(
    'two kinds of variant: both are in the note',
    '/app/productdetails/1?quick=1',
    (tester, api) async {
      quick().customer.noteField.text = 'Call first';
      await toSummary(tester);
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      expect(
        api.bodies[_place]['note'],
        'Variant: Color: Red, Size: L\nCall first',
      );
      expect(api.bodies[_place]['attribute_id'], 21);
    },
    prepare: (api) {
      final product = fakeProduct(1);
      product['product_attributes'] = [
        ...product['product_attributes'] as List,
        {
          'id': 31,
          'stock': null,
          'attribute': {'name': 'Size'},
          'value': {'value': 'L'},
        },
      ];
      api.defaults['GET products/details/1'] = FakeApi.data(product);
    },
  );

  orderTest('add to cart from the product page', '/app/productdetails/1', (
    tester,
    api,
  ) async {
    await tap(tester, find.byTooltip('Add to Cart'));
    await tester.enterText(find.byType(TextField), '400');
    await tap(tester, find.text('কার্টে যোগ করুন'));
    expect(find.text('বিক্রয়মূল্য কমপক্ষে ৳450 হতে হবে'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '700');
    await tap(tester, find.text('কার্টে যোগ করুন'));
    expect(api.bodies['POST carts/items/add'], {
      'user_id': 9,
      'product_id': 1,
      'qty': 1,
      'reseller_price': 700,
      'attribute_id': 21,
    });
    expect(find.text('কার্টে যোগ করুন'), findsNothing);
  });

  orderTest('cart: sums, quantity, note, remove', '/app/cart', (
    tester,
    api,
  ) async {
    final cart = Get.find<CartController>();
    expect((cart.pieces, cart.cost, cart.subtotal), (3, 1350, 2400));
    expect(find.text('+৳1,050'), findsOneWidget);
    await tap(tester, find.byTooltip('বাড়ান'));
    expect(api.bodies['PUT carts/items/update/1'], {'qty': 3});
    await tester.enterText(find.byType(TextField).first, ' Fast ');
    await tap(tester, find.byTooltip('নোট সেভ করুন'));
    expect(api.bodies['PATCH carts/items/note/1'], {'note': 'Fast'});
    await tap(tester, find.byTooltip('কার্ট থেকে বাদ দিন'));
    expect(api.count('DELETE carts/items/delete/1'), 0);
    api.answers['GET carts/active/9'] = (200, fakeCart([]));
    await tester.tap(find.text('বাদ দিন'));
    await settle(tester);
    expect(api.count('DELETE carts/items/delete/1'), 1);
    expect(find.text('আপনার কার্টে কোনো পণ্য নেই।'), findsOneWidget);
    expect(root().cartCount.value, 0);
  });

  orderTest('cart checkout', '/app/checkout', (tester, api) async {
    await fill(tester, checkout().cartCustomer);
    expect(
      api.bodies['GET deliveries/delivery-charge']['vendor_district_id'],
      '47',
    );
    expect(checkout().total, 2530);
    expect(find.text('এখনই ওয়ালেট থেকে'), findsNothing);
    api.answers['GET carts/active/9'] = (200, fakeCart([]));
    await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
    final body = api.bodies[_place] as Map;
    expect(body['payment_method'], 'cod');
    expect(body['advance_payment_method'], 'pay_later');
    expect(body.containsKey('items'), isFalse, reason: 'server uses the cart');
    expect(body.containsKey('collection_amount'), isFalse);
    expect(find.text('ORD-20261229-ABC123'), findsOneWidget);
    expect(root().cartCount.value, 0);
  });

  orderTest(
    'cart checkout stops at a product that is off',
    '/app/checkout',
    (tester, api) async {
      await tap(tester, find.text('অর্ডার নিশ্চিত করুন'));
      expect(find.textContaining('কার্ট থেকে সরিয়ে আবার'), findsOneWidget);
      expect(api.count(_place), 0);
    },
    prepare: (api) => api.answers['GET carts/active/9'] = (
      200,
      fakeCart([fakeCartItem(1, on: false)]),
    ),
  );

  orderTest(
    'failed places can be loaded again',
    '/app/checkout',
    (tester, api) async {
      api.answers.remove('GET address/divisions');
      await tap(tester, find.textContaining('লোড হয়নি'));
      await pick(tester, 'বিভাগ', 'Khulna');
      expect(checkout().cartCustomer.division.name, 'Khulna');
    },
    prepare: (api) => api.answers['GET address/divisions'] = (500, {}),
  );
}
