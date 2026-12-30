import 'package:dropship_flutter_app/app/modules/dropshipper_panel/profile_dropshipper/controller/payment_accounts_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/profile_dropshipper/controller/profile_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/profile_dropshipper/model/bd_phone.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/profile_dropshipper/model/profile_step.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'dropshipper_test_app.dart';

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find<RootDropshipperController>();
  void profileTest(
    String name,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
  }) => appTest(
    name,
    (tester, api) async {
      root().open('/app/profile');
      await settle(tester);
      await body(tester, api);
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
    prepare: prepare,
    size: const Size(360, 2400),
  );

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.textContaining(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextField),
  );

  test('phone numbers are cleaned', () {
    expect(cleanBdPhone('+880 1700-000009'), '01700000009');
    expect(cleanBdPhone('০১৭০০০০০০০৯'), '01700000009');
    expect(isBdPhone('01200000009'), isFalse);
  });

  test('steps: an unknown payment account is left out, not guessed', () {
    expect(profileSteps(const {}, hasPaymentAccount: null).length, 4);
    expect(
      profileSteps(const {
        'address': ' ',
      }, hasPaymentAccount: true).where((s) => s.done).length,
      1,
    );
  });

  profileTest('overview: who, what is missing, code, version', (
    tester,
    api,
  ) async {
    for (final text in [
      'Rahim Shop',
      'প্রোফাইল ৬০% সম্পূর্ণ',
      'সাপোর্ট নাম্বার দিন',
      'ঠিকানা দিন',
      'RS-TEST01',
      'ResellerBrain v1.0.3 (3)',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('2 Nov 2026'), findsOneWidget);
    expect(find.text('WhatsApp নাম্বার দিন'), findsNothing); // already there
    expect(find.bySemanticsLabel(RegExp('Verified')), findsOneWidget);
    await tester.tap(find.text('ঠিকানা দিন'));
    await settle(tester);
    expect(root().path.value, '/app/profile?tab=info');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(root().path.value, '/app/profile');
  });

  profileTest('info is checked, saved and shown in the menu', (
    tester,
    api,
  ) async {
    await tester.tap(find.text('ব্যক্তিগত তথ্য'));
    await settle(tester);
    await tester.enterText(field('শপ বা পেইজ নাম').at(1), ' ');
    await tester.tap(find.text('সেভ করুন'));
    await settle(tester);
    expect(find.text('শপ বা পেইজ নাম দিন।'), findsOneWidget);
    expect(api.count('PUT me/profile/info'), 0);

    final controller = Get.find<ProfileDropshipperController>();
    controller.businessName.text = 'New Shop';
    controller.address.text = 'Road 1';
    api.answers['PUT me/profile/info'] = (
      200,
      FakeApi.data({
        ...FakeApi.user,
        'business_name': 'New Shop',
        'address': 'Road 1',
      }),
    );
    final asked = api.count('GET users/details/9');
    await tester.tap(find.text('সেভ করুন'));
    await settle(tester);
    expect(api.bodies['PUT me/profile/info'], {
      'name': 'Rahim Test',
      'business_name': 'New Shop',
      'address': 'Road 1',
    });
    expect(controller.profile['business_name'], 'New Shop');
    expect(api.count('GET users/details/9'), asked + 1);
  });

  profileTest('contact: invoice needs a support number', (tester, api) async {
    root().open('/app/profile?tab=contact');
    await settle(tester);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.text('সেভ করুন'));
    await settle(tester);
    expect(
      find.text('ইনভয়েসে দেখাতে চাইলে সাপোর্ট নাম্বার দিন।'),
      findsOneWidget,
    );
    await tester.tap(find.text('মেইন নাম্বার দিন').first);
    await tester.tap(find.text('সেভ করুন'));
    await settle(tester);
    expect(api.bodies['PUT me/profile/contact'], {
      'support_phone': '01700000009',
      'whatsapp_number': '01700000009',
      'show_support_on_invoice': true,
    });
  });

  profileTest(
    'a profile that did not load can not be saved empty',
    (tester, api) async {
      expect(find.text('প্রোফাইল তথ্য লোড করা যায়নি।'), findsOneWidget);
      root().open('/app/profile?tab=info');
      await settle(tester);
      expect(find.text('সেভ করুন'), findsNothing);
    },
    prepare: (api) => api.answers['GET me/profile'] = (500, {'message': 'x'}),
  );

  profileTest('payment accounts: list, add, server refusal, remove', (
    tester,
    api,
  ) async {
    root().open('/app/add-payment-account');
    await settle(tester);
    expect(find.text('01700000008'), findsOneWidget);
    expect(Get.find<PaymentAccountsController>().accounts.length, 1);

    await tester.tap(find.text('নতুন অ্যাকাউন্ট যোগ করুন'));
    await settle(tester);
    expect(find.text('Old Pay'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'bKash'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '123');
    await tester.tap(find.text('সেভ করুন'));
    await settle(tester);
    expect(
      find.textContaining('সঠিক ১১ ডিজিটের bKash নম্বর দিন'),
      findsOneWidget,
    );

    api.answers['POST paymentmethods/add-user-bank-account'] = (
      422,
      {
        'status': 'failed',
        'message': 'এই অ্যাকাউন্টটি আগেই যোগ করা আছে।',
        'errors': null,
      },
    );
    await tester.enterText(find.byType(TextField).first, '+8801700000008');
    await tester.tap(find.text('সেভ করুন'));
    await settle(tester);
    expect(find.text('এই অ্যাকাউন্টটি আগেই যোগ করা আছে।'), findsOneWidget);
    api.answers.clear();
    await tester.tap(find.text('সেভ করুন'));
    await settle(tester);
    expect(api.bodies['POST paymentmethods/add-user-bank-account'], {
      'payment_method_id': 1,
      'account_no': '01700000008',
      'acc_name': '',
    });
    expect(find.byType(BottomSheet), findsNothing);

    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    await tester.tap(find.byTooltip('Remove'));
    await settle(tester);
    expect(api.count('DELETE paymentmethods/delete-user-bank-account/5'), 0);
    await tester.tap(find.text('মুছে ফেলুন'));
    await settle(tester);
    expect(api.count('DELETE paymentmethods/delete-user-bank-account/5'), 1);
  });

  profileTest('change password: checks, wrong password, saved', (
    tester,
    api,
  ) async {
    await tester.tap(find.text('পাসওয়ার্ড পরিবর্তন'));
    await settle(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'old-one');
    await tester.enterText(fields.at(1), 'abc');
    await tester.enterText(fields.at(2), 'abcd');
    await tester.tap(find.text('পাসওয়ার্ড পরিবর্তন করুন'));
    await settle(tester);
    expect(find.text('দুটি পাসওয়ার্ড মিলছে না।'), findsOneWidget);
    expect(api.count('POST users/change-password'), 0);
    await tester.enterText(fields.at(1), 'new-one');
    await tester.enterText(fields.at(2), 'new-one');
    api.answers['POST users/change-password'] = (
      422,
      {
        'status': 'failed',
        'message': 'Validation failed',
        'errors': {
          'current_password': ['Current password is incorrect.'],
        },
      },
    );
    await tester.tap(find.text('পাসওয়ার্ড পরিবর্তন করুন'));
    await settle(tester);
    expect(find.text('Current password is incorrect.'), findsOneWidget);
    api.answers.clear();
    await tester.tap(find.text('পাসওয়ার্ড পরিবর্তন করুন'));
    await settle(tester);
    expect(find.text('পাসওয়ার্ড পরিবর্তন হয়েছে'), findsOneWidget);
    expect(tester.widget<TextField>(fields.at(0)).controller!.text, isEmpty);
  });

  profileTest('copy code and check for update', (tester, api) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData')
          copied = '${(call.arguments as Map)['text']}';
        return null;
      },
    );
    await tester.tap(find.text('লিংক কপি'));
    await settle(tester);
    expect(copied, 'https://resellerbrain.com/register?ref=RS-TEST01');
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);
    await tester.tap(find.text('অ্যাপ আপডেট দেখুন'));
    await settle(tester);
    expect(find.text('আপনার অ্যাপটি আপডেট আছে'), findsOneWidget);
  });
}
