import 'package:dropship_flutter_app/app/modules/dropshipper_panel/common/bangla.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/home_dropshipper/controller/home_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/home_dropshipper/model/reseller_journey.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'dropshipper_test_app.dart';

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find<RootDropshipperController>();
  void panelTest(
    String name,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
    Map<String, dynamic> stored = const {},
  }) => appTest(
    name,
    body,
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
    prepare: prepare,
    stored: stored,
  );

  group('rules', () {
    test('Bangla numbers', () {
      expect(banglaNumber(1234567), '১২,৩৪,৫৬৭');
      expect(banglaTaka(999.6), '৳১,০০০');
      expect(groupDigits(0), '0');
    });
    test('leaderboard dates are Bangladesh days', () {
      final late = DateTime.utc(2026, 12, 28, 19); // already the 29th in Dhaka
      expect(HomeDropshipperController.leaderboardRange('week', now: late), {
        'start_date': '2026-12-23',
        'end_date': '2026-12-29',
      });
      expect(HomeDropshipperController.leaderboardRange('month', now: late), {
        'start_date': '2026-12-01',
        'end_date': '2026-12-29',
      });
      expect(HomeDropshipperController.leaderboardRange('all'), isEmpty);
    });
    test('take care card', () {
      final card = HomeDropshipperController.takeCareCard;
      expect(card(null, 2)?.path, '/app/take-care');
      expect(card(null, 5), isNull);
      expect(card({'stage': 'dropped'}, 0), isNull);
      final next = card({
        'stage': 'setup',
        'form_submitted': true,
        'tasks': [
          {'key': 'take_care_form', 'done': true},
          {'key': 'create_facebook_page', 'done': false},
        ],
      }, 9)!;
      expect(next.title, contains('সেটআপ'));
      expect(next.note, contains('ফেসবুক পেজ'));
      expect(
        card({'stage': 'setup', 'form_submitted': true, 'tasks': []}, 0)?.path,
        '/app/sale-guide-line',
      );
    });
    test('journey', () {
      final start = JourneyProgress(0);
      expect((start.done, start.next, start.left), (0, 1, 1));
      final seven = JourneyProgress(7);
      expect((seven.done, seven.current.id, seven.left), (2, 'security', 43));
      final end = JourneyProgress(9000);
      expect((end.next, end.done, end.total), (null, 8, 1.0));
    });
    test('notifications open only our own pages', () {
      final page = RootDropshipperController.notificationPage;
      expect(page({'link': '/app/order'}), '/app/order');
      expect(page({'link': 'https://evil.test/app/order'}), isNull);
      expect(
        page({
          'type': 'product_campaign',
          'subtitle': 'see https://x.test/products-detail-home/55',
        }),
        '/app/productdetails/55',
      );
    });
  });

  panelTest('homepage shows every block with its data', (tester, api) async {
    for (final text in [
      'এই সপ্তাহের প্রস্তাবিত পণ্য',
      '📣 আপনার জন্য ক্যাম্পেইন প্রোডাক্ট',
      '১২ দিন',
      'স্বাগতম, রিসেলার! 🚀',
      'প্রথম সেল করতে সাহায্য চান? — Take Care',
      'Winning Products',
      'আপনার ব্যবসার জন্য স্বয়ংক্রিয় ই-কমার্স',
      '📢 Notice Board',
      'Notice 3',
      '💡 Tips Board',
      '🏆 Product Leaderboard',
      'Rice Cooker',
      '1,234',
      '🏅 রিসেলার জার্নি',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Notice 4'), findsNothing);
    expect(
      find.textContaining('অর্ডার করেছেন'),
      findsNothing,
    ); // zero is left out
    expect(find.text('Desk Lamp 3'), findsNothing); // first two only
    await tester.tap(find.text('আরও ১টি দেখুন'));
    await settle(tester);
    expect(find.text('Desk Lamp 3'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(api.count('POST me/campaign-products/1/answer'), 1); // "seen", once
  });

  panelTest('campaign steps and answers', (tester, api) async {
    await tester.tap(find.text('আমি অ্যাড চালাব'));
    await settle(tester);
    expect(api.bodies['POST me/campaign-products/1/answer'], {'answer': 'run'});
    expect(find.textContaining('ধন্যবাদ!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.tap(find.text('ছবি ও ক্যাপশন নিন').first); // product 2 agreed
    await settle(tester);
    expect(root().path.value, '/app/productdetails/102');
    expect(GetStorage().read('campaign_content_2'), true);
  });

  panelTest(
    'no campaign, everything else failing: the page still stands',
    (tester, api) async {
      expect(find.textContaining('ক্যাম্পেইন প্রোডাক্ট'), findsNothing);
      expect(find.text('Failed to load notices.'), findsOneWidget);
      expect(find.text('Failed to load leaderboard data.'), findsOneWidget);
      expect(
        find.textContaining('ডেলিভারির সংখ্যা আনা যায়নি'),
        findsOneWidget,
      );
      api.answers.clear();
      await tester.tap(find.text('Retry').first);
      await settle(tester);
      expect(find.text('Notice 1'), findsOneWidget);
    },
    prepare: (api) {
      for (final key in api.defaults.keys.where((k) => !k.contains('users/'))) {
        api.answers[key] = (
          500,
          {'status': 'failed', 'message': 'Something went wrong'},
        );
      }
    },
  );

  panelTest('a new station is celebrated once', (tester, api) async {
    expect(find.textContaining('নতুন স্টেশন আনলক'), findsOneWidget);
    await tester.tap(find.text('ঠিক আছে'));
    await settle(tester);
    expect(find.textContaining('নতুন স্টেশন আনলক'), findsNothing);
    expect(GetStorage().read('journey_seen_milestones_9'), 2);
  }, stored: {'journey_seen_milestones_9': 1});

  panelTest('tabs, menu, back button and language', (tester, api) async {
    await tester.tap(find.text('Orders'));
    await settle(tester);
    expect(root().path.value, '/app/order');

    await tester.tap(find.byTooltip('Open navigation menu'));
    await settle(tester);
    await tester.tap(find.text('Transactions'));
    await settle(tester);
    await tester.tap(find.text('Payments'));
    await settle(tester);
    expect(root().path.value, '/app/billing/payments');
    // A page only the website has.
    root().open('/app/not-in-the-app');
    await settle(tester);
    await tester.tap(find.text('ওয়েবসাইটে খুলুন'));
    await settle(tester);
    expect(openedUrls.single, endsWith('/app/not-in-the-app'));
    root().goBack();
    await settle(tester);

    // An open menu closes first, then page → tab → Home → out of the app.
    await tester.tap(find.byTooltip('Open navigation menu'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(Drawer), findsNothing);
    expect(root().path.value, '/app/billing/payments');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(root().path.value, '/app/order');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(root().path.value, '/app/dashboard-new');
    expect(appClosed, isFalse);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(appClosed, isTrue);

    await tester.tap(find.text('বাং'));
    await settle(tester);
    expect(find.text('জয়ী পণ্য'), findsOneWidget);
    expect(GetStorage().read('dropshipper_language'), true);
  });

  panelTest('balance, bell and cart', (tester, api) async {
    expect(find.text('৳ ••••'), findsOneWidget);
    await tester.tap(find.text('Balance'));
    await settle(tester);
    expect(find.text('৳12,345.5'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifications'));
    await settle(tester);
    expect(find.text('120 unread'), findsOneWidget);
    await tester.tap(find.text('New product for you'));
    await settle(tester);
    expect(root().path.value, '/app/productdetails/101');
    expect(api.count('PATCH notifications/read-unread/1'), 1);

    await tester.tap(find.byTooltip('Cart'));
    await settle(tester);
    expect(root().path.value, '/app/cart');
    root().open('/app/dashboard-new');
    api.answers['GET carts/active/9'] = (200, FakeApi.data({'total_items': 0}));
    await tester.tap(find.byTooltip('Cart'));
    await settle(tester);
    expect(root().path.value, '/app/dashboard-new');
    expect(find.text('Your cart is empty!'), findsOneWidget);
  });

  panelTest('menu search and the scroll to the journey', (tester, api) async {
    await tester.enterText(find.byType(TextField), 'video');
    await settle(tester);
    expect(find.text('Learning Video'), findsOneWidget);
    expect(find.text('All Store'), findsNothing);
    tester.view.physicalSize = const Size(360, 700);
    await settle(tester);
    final button = find.textContaining('আমার জার্নি দেখুন');
    await tester.ensureVisible(button);
    await settle(tester);
    await tester.tap(button);
    await settle(tester);
    expect(tester.getTopLeft(find.text('🏅 রিসেলার জার্নি')).dy, lessThan(700));
  });
}
