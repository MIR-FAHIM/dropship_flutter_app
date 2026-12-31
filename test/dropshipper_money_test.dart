import 'package:dropship_flutter_app/app/modules/dropshipper_panel/common/bangla.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/money_dropshipper/controller/payments_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/money_dropshipper/model/pay_method.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/money_dropshipper/model/payout_invoice.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/money_dropshipper/model/wallet.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/model/product.dart'
    show taka;
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'dropshipper_test_app.dart';
import 'money_fakes.dart';

const _history = 'GET withdraws/user/9';
const _withdraw = 'POST withdraws/add';
const _wallet = 'GET transactions/reseller';
const _recharge = 'POST wallet/topup';
const _recharges = 'GET wallet/topup/my-history';
const _methods = 'GET wallet/topup/methods';
const _invoices = 'GET dropshipper-payouts';
const _done = 'GET orders/completed/9';

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find();

  void moneyTest(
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
      addMoneyAnswers(api);
      prepare?.call(api);
    },
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  group('rules', () {
    test('typed amounts', () {
      expect(typedTaka(' ১,৫০০.৫ '), 1500.5);
      expect(typedTaka('৳99'), 99);
      for (final wrong in ['', '-5', '1.234', 'abc', '1e5', '.5']) {
        expect(typedTaka(wrong), isNull, reason: wrong);
      }
    });

    test('taka keeps the sign and never shows 100 paisa', () {
      expect(taka(-0.5), '−৳0.5');
      expect(taka(-1250), '−৳1,250');
      expect(taka(399.99999999), '৳400');
    });

    test('a withdraw paid by hand has no bank', () {
      WithdrawRequest of(String method) =>
          WithdrawRequest.fromJson({'id': 1, 'payment_method': method});
      expect(of('bkash').bank, 'bkash');
      expect(of('3').bank, 'Bank');
    });

    test('invoice page to print: names are made safe', () {
      final html = PayoutInvoice.fromJson(fakeInvoiceDetails()).toHtml();
      expect(html, contains('করিম &lt;Test&gt;'));
      expect(html, isNot(contains('<Test>')));
      expect(html, contains('Return &lt;charge&gt;'));
      expect(html, contains('−৳20'));
      expect(html, contains('Trx: BK7'));
      expect(html, contains('by Admin Test'));
    });
  });

  moneyTest('withdraw: checks, question, request', '/app/withdraw', (
    tester,
    api,
  ) async {
    expect(find.text('৳1,500.5'), findsOneWidget);
    expect(find.text('Reference: REF-2'), findsOneWidget);
    expect(find.text('Wrong number'), findsOneWidget);
    final send = find.text('উইথড্র নিশ্চিত করুন');
    for (final (text, problem) in [
      ('', 'সঠিক অ্যামাউন্ট'),
      ('0.5', 'সঠিক অ্যামাউন্ট'),
      ('1500.51', 'ব্যালেন্সের বেশি'),
    ]) {
      await tester.enterText(find.byType(TextField), text);
      await tap(tester, send);
      expect(find.textContaining(problem), findsOneWidget, reason: text);
    }
    await tap(tester, find.text('সব টাকা'));
    expect(find.text('1500.5'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '৫০০');
    await tap(tester, send);
    expect(find.text('টাকা যাবে: bKash (01700000008)'), findsOneWidget);
    await tap(tester, find.text('না'));
    expect(api.count(_withdraw), 0);

    await tap(tester, send);
    api.answers[_withdraw] = (201, {'success': true, 'data': fakeRequest(4)});
    await tap(tester, find.text('হ্যাঁ, পাঠান'));
    expect(api.count(_withdraw), 1);
    expect(api.bodies[_withdraw], {'user_id': 9, 'amount': 500, 'bank_id': 5});
    expect(find.textContaining('পাঠানো হয়েছে'), findsOneWidget);
    expect(find.text('৫০০'), findsNothing, reason: 'the box is empty again');
    expect(api.count(_history), 2);
  });

  moneyTest('withdraw: a lost answer is looked up', '/app/withdraw', (
    tester,
    api,
  ) async {
    Future<void> send() async {
      await tester.enterText(find.byType(TextField), '500');
      await tap(tester, find.text('উইথড্র নিশ্চিত করুন'));
      await tap(tester, find.text('হ্যাঁ, পাঠান'));
    }

    // Not there: the old request of ৳500 is not taken for this one.
    api.answers[_withdraw] = (504, {});
    await send();
    expect(find.text('উইথড্র রিকোয়েস্ট ব্যর্থ হয়েছে।'), findsOneWidget);
    // Nobody can tell.
    api.answers[_history] = (504, {});
    await send();
    expect(find.textContaining('উত্তর আসেনি'), findsOneWidget);
    // It is there.
    api.answers[_history] = (
      200,
      {
        'success': true,
        'data': [fakeRequest(4), fakeRequest(3)],
      },
    );
    await send();
    expect(find.textContaining('পাঠানো হয়েছে'), findsOneWidget);
    expect(find.text('#4 · bKash'), findsOneWidget);
  });

  moneyTest('withdraw: refused by the server', '/app/withdraw', (
    tester,
    api,
  ) async {
    api.answers[_withdraw] = (
      422,
      {
        'success': false,
        'message': 'Insufficient available balance.',
        'errors': {
          'amount': ['Insufficient available balance.'],
        },
      },
    );
    await tester.enterText(find.byType(TextField), '500');
    await tap(tester, find.text('উইথড্র নিশ্চিত করুন'));
    await tap(tester, find.text('হ্যাঁ, পাঠান'));
    expect(find.text('Insufficient available balance.'), findsOneWidget);
  });

  moneyTest(
    'withdraw: no account, no money, failed',
    '/app/withdraw',
    (tester, api) async {
      expect(find.text('কোনো সেভ করা অ্যাকাউন্ট নেই।'), findsOneWidget);
      expect(find.textContaining('অ্যাড জবের জন্য লক: ৳200'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '10');
      await tap(tester, find.text('উইথড্র নিশ্চিত করুন'));
      expect(find.byType(AlertDialog), findsNothing, reason: 'button is off');
      await tap(tester, find.text('+ নতুন অ্যাকাউন্ট'));
      expect(root().path.value, '/app/add-payment-account');
      api.answers[_wallet] = (500, {});
      root().goBack();
      await settle(tester);
      expect(find.text('ব্যালেন্স আনা যায়নি।'), findsOneWidget);
    },
    prepare: (api) {
      api.answers['GET paymentmethods/get-user-bank-accounts/9'] = (
        200,
        FakeApi.data(<dynamic>[]),
      );
      api.answers[_wallet] = (200, fakeWallet([], available: 0, locked: 200));
    },
  );

  moneyTest(
    'payments: statement, more rows, order link',
    '/app/billing/payments',
    (tester, api) async {
      expect(find.text('৳9,000'), findsOneWidget);
      expect(find.text('−৳130'), findsOneWidget);
      expect(find.text('অগ্রিম ডেলিভারি ফি'), findsOneWidget);
      final rows = Get.find<PaymentsController>().transactions;
      expect(rows.items.length, 20);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -9000));
      await settle(tester);
      expect(rows.items.length, 25, reason: 'the repeated one only once');
      rows.scroll.jumpTo(0);
      await settle(tester);
      await tap(tester, find.text('Order ORD-TEST-1'));
      expect(root().path.value, '/app/orders-details/1');
      final asked = api.count(_wallet);
      root().goBack();
      await settle(tester);
      expect(api.count(_wallet), asked, reason: 'Back keeps the list');
      rows.scroll.jumpTo(0);
      await settle(tester);
      await tap(tester, find.text('প্রফিট পেআউট ইনভয়েস'));
      expect(root().path.value, '/app/billing/payout-invoices');
    },
    size: const Size(360, 900),
  );

  moneyTest('recharge: checks, sent once, waiting card', '/app/billing', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('ব্যালেন্স রিচার্জ'));
    final send = find.text('রিচার্জ নিশ্চিত করুন');
    await tester.enterText(find.byType(TextField).first, '49');
    await tap(tester, send);
    expect(find.text('ন্যূনতম রিচার্জ পরিমাণ ৳50'), findsOneWidget);
    await tap(tester, find.text('৳2,000'));
    expect(find.textContaining('৳2,000 পেমেন্ট করুন'), findsOneWidget);
    await tap(tester, send);
    expect(find.text('অনুগ্রহ করে Trx ID দিন'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, ' BKL1 ');

    api.answers[_recharge] = (
      422,
      {
        'status': 'failed',
        'message': 'This transaction ID was already submitted.',
      },
    );
    await tap(tester, send);
    expect(find.textContaining('already submitted'), findsOneWidget);

    // Saved, but the answer never came.
    api.answers[_recharge] = (504, {});
    api.answers[_recharges] = (
      200,
      FakeApi.data({
        'data': [
          {
            'id': 1,
            'amount': 2000,
            'payment_method': 'bkash',
            'trx_id': 'BKL1',
            'status': 'pending',
          },
        ],
      }),
    );
    await tester.tap(send);
    await tester.tap(send);
    await settle(tester);
    expect(api.count(_recharge), 2);
    expect(api.bodies[_recharge], {
      'user_id': 9,
      'amount': 2000,
      'payment_method': 'bkash',
      'trx_id': 'BKL1',
      'sender_phone': '',
    });
    expect(send, findsNothing, reason: 'closed');
    expect(find.textContaining('৳2,000 রিচার্জ যাচাই চলছে'), findsOneWidget);
  });

  test('the charge is the same sum as on the server', () {
    PayMethod method(String type, num value) =>
        PayMethod.fromJson({'method': 'x', 'type': type, 'value': value});
    expect(method('percent', 2).chargeOf(10000), 200);
    expect(method('percent', 2).chargeOf(616), 12.32);
    expect(method('percent', 1.85).chargeOf(500), 9.25);
    expect(method('percent', 1.85).percent, '1.85%');
    expect(method('percent', 10).percent, '10%');
    expect(method('fixed', 15).chargeOf(10000), 15);
    expect(method('percent', 0).chargeOf(10000), 0);
  });

  moneyTest(
    'recharge: the charge comes on top, a bank has its own account',
    '/app/billing',
    (tester, api) async {
      await tap(tester, find.text('ব্যালেন্স রিচার্জ'));
      await tap(tester, find.text('৳2,000'));
      expect(find.text('পেমেন্ট চার্জ (2%)'), findsOneWidget);
      expect(find.text('৳40'), findsOneWidget);
      expect(find.textContaining('৳2,040 পেমেন্ট করুন'), findsOneWidget);
      expect(find.text('Rocket'), findsNothing, reason: 'turned off');

      await tap(tester, find.text('Nagad'));
      expect(find.text('মোট পাঠাবেন'), findsNothing, reason: 'no charge');

      await tap(tester, find.text('Bank transfer (NPSB)'));
      expect(find.text('City Bank\n123456'), findsOneWidget);
      expect(find.text('01941606310'), findsNothing);
      expect(find.textContaining('Send Money'), findsNothing);
      expect(find.text('৳2,015'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'NP1');
      final asked = api.count(_methods);
      api.answers[_recharge] = (422, {'message': 'The charge has changed.'});
      await tap(tester, find.text('রিচার্জ নিশ্চিত করুন'));
      expect(find.textContaining('charge has changed'), findsOneWidget);
      expect(api.count(_methods), asked + 1);
      expect(api.bodies[_recharge], {
        'user_id': 9,
        'amount': 2000,
        'payment_method': 'bank_npsb',
        'trx_id': 'NP1',
        'sender_phone': '',
        'charge': 15,
      });
    },
    prepare: (api) => api.defaults[_methods] = FakeApi.data([
      {'method': 'bkash', 'name': 'bKash', 'type': 'percent', 'value': 2},
      {'method': 'nagad', 'name': 'Nagad', 'type': 'percent', 'value': 0},
      {
        'method': 'bank_npsb',
        'name': 'Bank transfer (NPSB)',
        'type': 'fixed',
        'value': 15,
        'pay_to': 'City Bank\n123456',
      },
    ]),
  );

  moneyTest('payouts: filters, invoice, Back', '/app/billing/payout-invoices', (
    tester,
    api,
  ) async {
    expect(find.text('Unpaid'), findsOneWidget);
    await tap(tester, find.text('পরিশোধিত'));
    await tester.enterText(find.byType(TextField), ' PAY-৭ ');
    await tester.pump(const Duration(milliseconds: 450));
    await settle(tester);
    expect(api.bodies[_invoices], {
      'page': '1',
      'status': 'paid',
      'search': 'PAY-7',
    });
    final asked = api.count(_invoices);
    await tap(tester, find.text('PAY-TEST-7'));
    expect(root().path.value, '/app/billing/payout-invoices?invoice=7');
    expect(find.text('Trx: BK7'), findsOneWidget);
    expect(find.text('Reason: Return <charge>'), findsOneWidget);
    expect(find.text('−৳20'), findsOneWidget);
    expect(find.text('Print / Save PDF'), findsOneWidget);
    await tap(tester, find.text('ORD-TEST-2'));
    expect(root().path.value, '/app/orders-details/2');
    root().goBack();
    root().goBack();
    await settle(tester);
    expect(api.count(_invoices), asked, reason: 'Back keeps the list');

    api.answers[_invoices] = (
      200,
      FakeApi.data({
        'invoices': {'data': <dynamic>[], 'total': 0},
        'summary': <String, dynamic>{},
      }),
    );
    await tap(tester, find.text('বাতিল'));
    await tap(tester, find.text('ফিল্টার মুছুন'));
    expect(api.bodies[_invoices], {'page': '1'});
    expect(find.text('এখনো কোনো পেআউট ইনভয়েস নেই।'), findsOneWidget);
  });

  moneyTest(
    'payouts: someone else\'s invoice',
    '/app/billing/payout-invoices?invoice=5',
    (tester, api) async {
      expect(
        find.text('You are not allowed to view this invoice.'),
        findsOneWidget,
      );
    },
    prepare: (api) => api.answers['GET dropshipper-payouts/5'] = (
      403,
      {
        'status': 'failed',
        'message': 'You are not allowed to view this invoice.',
      },
    ),
  );

  moneyTest('sales: totals of all pages', '/app/saleandprofit', (
    tester,
    api,
  ) async {
    expect(api.count(_done), 2);
    expect(find.text('৳3,000'), findsOneWidget);
    expect(find.text('৳751.5'), findsOneWidget);
    expect(find.text('Completed Orders: 3'), findsOneWidget);
    expect(find.textContaining('25.05%'), findsNWidgets(3));
    // No half totals when a page is missing.
    api.answers[_done] = (500, {});
    root().open('/app/order');
    root().open('/app/saleandprofit');
    await settle(tester);
    expect(find.text('৳3,000'), findsNothing);
    expect(find.text('বিক্রয়ের হিসাব আনা যায়নি।'), findsOneWidget);
    api.answers.remove(_done);
    await tap(tester, find.text('আবার চেষ্টা করুন'));
    expect(find.text('৳3,000'), findsOneWidget);
    await tap(tester, find.text('ORD-DONE-3'));
    expect(root().path.value, '/app/orders-details/3');
  });
}
