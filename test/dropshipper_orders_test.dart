import 'package:dropship_flutter_app/app/modules/dropshipper_panel/orders_dropshipper/controller/order_details_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/orders_dropshipper/controller/order_list_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/orders_dropshipper/model/courier_tracking.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/orders_dropshipper/model/dropship_order.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'dropshipper_test_app.dart';
import 'order_fakes.dart';

const _list = 'GET orders/list/9';
const _pay = 'POST orders/1/pay-advance';
const _track = 'GET delivery-companies/carrybee/track/CB-1001';

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find();
  OrderListController list() => Get.find();

  void orderTest(
    String name,
    String path,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
    Size size = const Size(360, 2600),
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
      addOrderAnswers(api);
      prepare?.call(api);
    },
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  void answer(FakeApi api, Map<String, dynamic> order) =>
      api.answers['GET orders/details/1'] = (200, FakeApi.data(order));

  group('rules', () {
    test('money lines add up to the profit', () {
      final order = DropshipOrder.fromJson(fakeListOrder(1));
      expect((order.cod, order.codFee, order.cost), (990, 9.9, 450));
      expect(
        order.cod - order.cost - order.deliveryCharge - order.codFee,
        closeTo(order.profit, 0.001),
      );
      expect(order.stage, 'At Sorting');
      expect(
        DropshipOrder.fromJson({
          ...fakeListOrder(1),
          'status': {'id': 1, 'name': 'pending'},
          'journey': 'new.pending',
        }).stage,
        '',
      );
    });

    test('deposit: due, rejected, waiting, never for a closed order', () {
      DropshipOrder of(Map<String, dynamic> json) =>
          DropshipOrder.fromJson(json);
      expect(of(fakeDetails()).isDepositDue, isTrue);
      expect(of(fakeDetails(statusId: 7)).isDepositDue, isFalse);
      final rejected = of(fakeDetails(deposit: 'rejected', trx: 'OLD'));
      expect(rejected.isDepositDue, isTrue);
      expect(rejected.waiting, isNull);
      expect(of(fakeDetails(trx: 'NEW')).waiting?.trx, 'NEW');
      expect(of(fakeDetails(deposit: 'approved')).isDepositHeld, isTrue);
    });

    test('parcel: full history or first and latest moment', () {
      expect(ParcelTracking.parse({'data': <String, dynamic>{}}), isNull);
      final parcel = ParcelTracking.parse({
        'data': {
          'consignment_id': 'X1',
          'status': {'name': 'Delivered'},
          'events': [
            {'status': 'picked_up', 'date': '2026-12-01T00:00:00Z'},
            {'status': 'delivered', 'date': '2026-12-03T00:00:00Z'},
          ],
        },
      })!;
      expect(parcel.steps.map((s) => s.title), ['delivered', 'picked up']);
      expect(parcel.tone, StepTone.good);
    });
  });

  orderTest(
    'list: more while scrolling, Back keeps the place',
    '/app/order',
    (tester, api) async {
      expect(list().orders.length, 15);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -4600));
      await settle(tester);
      expect(list().orders.length, 20, reason: 'page 2, repeated one once');
      final place = list().scroll.offset;
      root().open('/app/orders-details/1');
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(list().scroll.offset, place);
      expect(api.count(_list), 2);
      // From another page the list is asked for again.
      root().open('/app/dashboard-new');
      await settle(tester);
      root().open('/app/order');
      await settle(tester);
      expect(api.count(_list), 3);
    },
    size: const Size(360, 800),
  );

  orderTest('list: sections, status, dates and search together', '/app/order', (
    tester,
    api,
  ) async {
    Map<String, dynamic> sent() =>
        {...api.bodies[_list] as Map}
          ..removeWhere((k, _) => k.contains('page'));
    expect(sent(), isEmpty);
    await tap(tester, find.text('Active 17'));
    await tap(tester, find.text('At Sorting 12'));
    expect(sent(), {'section': 'active', 'stage': 'at_sorting'});
    await tap(tester, find.text('Order Status ▾'));
    await tester.tap(find.widgetWithText(ListTile, 'Out for Delivery'));
    await settle(tester);
    await tap(tester, find.text('Yesterday'));
    await tester.enterText(find.byType(TextField), ' ০১৭১১১১ ');
    await tester.pump(const Duration(milliseconds: 450));
    await settle(tester);
    expect(sent(), {
      'section': 'active',
      'stage': 'at_sorting',
      'status': '5',
      'period': 'yesterday',
      'search': '0171111',
    });
    list().choosePeriod(
      OrderPeriod.custom,
      DateTimeRange(start: DateTime(2026, 12, 1), end: DateTime(2026, 12, 9)),
    );
    await settle(tester);
    expect(sent()['period'], 'custom');
    expect(sent()['date_from'], '2026-12-01');
    expect(sent()['date_to'], '2026-12-09');
    await tap(tester, find.text('✕ Clear'));
    expect(sent(), isEmpty);
    expect(find.text('০১৭১১১১'), findsNothing);
  });

  orderTest('list: date range picker opens', '/app/order', (tester, _) async {
    await tap(tester, find.text('Date range'));
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(list().period.value, OrderPeriod.all);
  }, size: const Size(800, 900));

  orderTest('list: card buttons open their own page', '/app/order', (
    tester,
    api,
  ) async {
    expect(find.text('−৳20'), findsOneWidget);
    await tap(tester, find.text('Profit payout · Paid'));
    expect(root().path.value, '/app/billing/payout-invoices?invoice=PAY+7');
    root().goBack();
    await settle(tester);
    await tap(tester, find.text('01711111111'));
    expect(openedUrls.single, 'tel:01711111111');
    list().scroll.jumpTo(0);
    await settle(tester);
    await tap(tester, find.text('Live Track'));
    expect(root().path.value, '/app/track-order?consignment_id=CB-1001');
    expect(find.text('In Transit'), findsWidgets);
    root().goBack();
    await settle(tester);
    await tap(tester, find.text('ORD-TEST-1'));
    expect(root().path.value, '/app/orders-details/1');
  });

  orderTest(
    'list: failed, then empty',
    '/app/order',
    (tester, api) async {
      expect(find.text('আবার চেষ্টা করুন'), findsOneWidget);
      api.answers[_list] = (200, orderPage([]));
      await tap(tester, find.text('আবার চেষ্টা করুন'));
      expect(find.text('আপনার এখনো কোনো অর্ডার নেই।'), findsOneWidget);
      await tap(tester, find.text('Today'));
      expect(find.text('No orders match these filters.'), findsOneWidget);
    },
    prepare: (api) => api.answers[_list] = (500, {}),
  );

  orderTest(
    'details: customer, items, courier problem',
    '/app/orders-details/1',
    (tester, api) async {
      for (final text in [
        'ORD-TEST-1',
        'House 12, Kaliakair, Gazipur',
        'Note: Call first',
        'Color: Red',
        '× 2',
        'Rider: Rider Test',
        'Delivery problem',
        'Customer did not answer',
        'Picked up',
        'Status History',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      expect(find.textContaining('২/৫'), findsOneWidget);
    },
  );

  orderTest(
    'details: another person\'s order',
    '/app/orders-details/1',
    (tester, api) async {
      expect(
        find.text('You are not allowed to view this order'),
        findsOneWidget,
      );
      expect(Get.find<AuthService>().currentUser.value.id, 9);
    },
    prepare: (api) => api.answers['GET orders/details/1'] = (
      403,
      {'status': 'failed', 'message': 'You are not allowed to view this order'},
    ),
  );

  orderTest(
    'deposit: recharge of the missing part, sent once',
    '/app/orders-details/1',
    (tester, api) async {
      await tap(tester, find.text('৳80 রিচার্জ করে নিশ্চিত করুন'));
      final pay = find.text('পেমেন্ট নিশ্চিত করুন');
      await tap(tester, pay);
      expect(find.text('Trx ID দিন'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, ' BKL1 ');
      await tap(tester, find.text('Nagad'));
      api.answers[_pay] = (
        200,
        FakeApi.data({
          'advance_status': 'pending',
          'recharge': {'amount': 80},
        }),
      );
      answer(
        api,
        fakeDetails(
          recharge: {'amount': 80, 'payment_method': 'nagad', 'trx_id': 'BKL1'},
        ),
      );
      await tester.tap(pay);
      await tester.tap(pay);
      await settle(tester);
      expect(api.count(_pay), 1);
      expect(api.bodies[_pay], {
        'amount': 130,
        'payment_method': 'nagad',
        'trx_id': 'BKL1',
        'sender_phone': '',
      });
      expect(pay, findsNothing, reason: 'closed');
      expect(find.text('যাচাই চলছে'), findsOneWidget);
      expect(find.textContaining('রিচার্জ করে নিশ্চিত'), findsNothing);
    },
  );

  orderTest('deposit: refused, and a lost answer', '/app/orders-details/1', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('৳80 রিচার্জ করে নিশ্চিত করুন'));
    await tester.enterText(find.byType(TextField).last, 'BKL1');
    api.answers[_pay] = (
      422,
      {
        'status': 'failed',
        'message': 'Validation failed',
        'errors': {
          'trx_id': ['This transaction ID was already used.'],
        },
      },
    );
    await tap(tester, find.text('পেমেন্ট নিশ্চিত করুন'));
    expect(find.text('This transaction ID was already used.'), findsOneWidget);
    // Saved, but the answer never came.
    api.answers[_pay] = (504, {});
    answer(
      api,
      fakeDetails(
        recharge: {'amount': 80, 'payment_method': 'bkash', 'trx_id': 'BKL1'},
      ),
    );
    await tap(tester, find.text('পেমেন্ট নিশ্চিত করুন'));
    expect(find.text('পেমেন্ট নিশ্চিত করুন'), findsNothing);
    expect(find.text('যাচাই চলছে'), findsOneWidget);
  });

  orderTest(
    'deposit: from the wallet',
    '/app/orders-details/1',
    (tester, api) async {
      await tap(tester, find.text('ওয়ালেট থেকে নিশ্চিত করুন'));
      api.answers[_pay] = (200, FakeApi.data({'advance_status': 'approved'}));
      answer(api, fakeDetails(deposit: 'approved'));
      await tap(tester, find.text('পেমেন্ট নিশ্চিত করুন'));
      expect(api.bodies[_pay], {'amount': 130, 'pay_from_wallet': true});
      expect(
        find.textContaining('নিশ্চিত হয়েছে: ৳130 (WALLET)'),
        findsOneWidget,
      );
    },
    prepare: (api) => answer(api, fakeDetails(wallet: 500)),
  );

  orderTest(
    'deposit: nothing to pay for a cancelled order',
    '/app/orders-details/1',
    (tester, api) async {
      expect(Get.find<OrderDetailsController>().order.value, isNotNull);
      expect(find.text('রিলায়েবিলিটি ব্যালেন্স'), findsNothing);
    },
    prepare: (api) => answer(api, fakeDetails(statusId: 7)),
  );

  orderTest('track: checks, result, not found', '/app/track-order', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('Track Now'));
    expect(find.textContaining('Enter a Consignment ID'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'a b');
    await tap(tester, find.text('Track Now'));
    expect(find.textContaining('Use only letters'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' #cb-1001 ');
    await tap(tester, find.text('Track Now'));
    expect(api.count(_track), 1);
    expect(find.text('In Transit'), findsWidgets);
    expect(find.text('Created'), findsOneWidget);
    expect(find.text('ORD-TEST-1'), findsOneWidget);

    // The courier's own refusal must not end the login.
    api.answers[_track] = (
      401,
      {'status': 'failed', 'message': 'Unauthenticated.'},
    );
    await tap(tester, find.text('Track Now'));
    expect(find.textContaining('কুরিয়ারের তথ্য আনা যায়নি'), findsOneWidget);
    expect(Get.find<AuthService>().currentUser.value.id, 9);
    api.answers[_track] = (404, {'status': 'failed'});
    await tap(tester, find.text('আবার চেষ্টা করুন'));
    expect(find.textContaining('কোনো পার্সেল পাওয়া যায়নি'), findsOneWidget);
  });
}
