import 'package:dropship_flutter_app/app/modules/dropshipper_panel/facebook_dropshipper/controller/facebook_choose_controller.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/modules/root/model/outside_page.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:dropship_flutter_app/app/services/outside_link_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'dropshipper_test_app.dart';
import 'shop_fakes.dart';

const _fb = '/app/facebook-pages';
const _pending = 'facebook/connect/pending/Key123';

/// Tapped push messages and links from the website.
void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find();
  OutsideLinkService links() => Get.find();
  Uri back(String query) => Uri.parse('https://resellerbrain.com$_fb?$query');

  test('push data of the API opens the right page', () {
    for (final (data, page) in [
      (
        {'type': 'order_created', 'order_id': '31', 'order_number': 'RB-31'},
        '/app/orders-details/31',
      ),
      (
        {
          'type': 'product_campaign',
          'product_id': '7',
          'url': 'https://resellerbrain.com/products-detail-home/7',
        },
        '/app/productdetails/7',
      ),
      (
        {
          'type': 'freelance',
          'url': 'https://resellerbrain.com/app/hire-experts',
        },
        '/app/hire-experts',
      ),
      ({'type': 'support_ticket', 'ticket_id': '4'}, null),
      ({'type': 'x', 'url': 'https://evil.test/app/order'}, null),
      ({'type': 'x', 'url': 'http://resellerbrain.com/app/order'}, null),
      (<String, String>{}, null),
    ]) {
      expect(OutsidePage.ofPush(data), page, reason: '$data');
    }
  });

  test('links keep only what the app knows', () {
    String? of(String link) => OutsidePage.ofLink(Uri.parse(link));
    const site = 'https://resellerbrain.com';
    expect(of('$site$_fb?connect=Ab12'), '$_fb?connect=Ab12');
    expect(of('$site$_fb?fb_error=no_pages'), '$_fb?fb_error=no_pages');
    expect(of('$site$_fb?connect=../../users'), _fb);
    expect(of('$site/app/my-hires?open=5&x=1'), '/app/my-hires?open=5');
    expect(of('$site/products-detail-home/494'), '/app/productdetails/494');
    expect(of('$site/about-us'), isNull);
  });

  appTest(
    'push: a tap opens the page and closes what lies over it',
    (tester, api) async {
      Get.dialog<void>(const AlertDialog(content: Text('Over it')));
      await settle(tester);
      expect(find.text('Over it'), findsOneWidget);
      links().openPush({'type': 'order_created', 'order_id': '31'});
      await settle(tester);
      expect(root().path.value, '/app/orders-details/31');
      expect(find.text('Over it'), findsNothing);
      expect(root().goBack(), isTrue);
      expect(root().path.value, '/app/dashboard-new');

      final before = api.count('GET notifications/user/9');
      links().pushArrived();
      await settle(tester);
      expect(api.count('GET notifications/user/9'), before + 1);
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
  );

  appTest(
    'push: tapped while the app starts, the page waits',
    (tester, api) async {
      links().openPush({'type': 'order_created', 'order_id': '31'});
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);
      expect(Get.currentRoute, Routes.ROOT_DROPSHIPPER);
      expect(root().path.value, '/app/orders-details/31');
    },
    route: Routes.SPLASHSCREEN,
    session: FakeApi.user,
  );

  appTest(
    'push: an admin gets no dropshipper page',
    (tester, api) async {
      links().openPush({'type': 'order_created', 'order_id': '31'});
      expect(links().attach(open: (_) {}, news: () {}), isNull);
    },
    session: {...FakeApi.user, 'user_type': 'admin'},
  );

  void facebookTest(
    String name,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
    Size size = const Size(360, 1600),
  }) => appTest(
    name,
    body,
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
    size: size,
    prepare: (api) {
      addShopAnswers(api);
      api.answers['GET $_pending'] = (
        200,
        FakeApi.data([
          for (final (id, can, had) in const [
            ('p1', true, false),
            ('p2', true, true),
            ('p3', false, false),
          ])
            {
              'page_id': id,
              'name': 'Page $id',
              'category': 'Shop',
              'picture_url': '',
              'can_post': can,
              'already_connected': had,
            },
        ]),
      );
      prepare?.call(api);
    },
  );

  // 320 wide: the smallest phones
  facebookTest(
    'facebook: back from the login, pages are chosen here',
    (tester, api) async {
      outsideLinks.add(back('connect=Key123'));
      await settle(tester);
      expect(find.text('ধাপ ২: কোন পেজ কানেক্ট করবেন?'), findsOneWidget);
      expect(find.text('২টি পেজ কানেক্ট করুন'), findsOneWidget);
      await tester.tap(find.text('Page p3')); // no permission: stays unticked
      await tester.tap(find.text('Page p2'));
      await settle(tester);
      final lists = api.count('GET facebook/my-pages');
      await tester.tap(find.text('১টি পেজ কানেক্ট করুন'));
      await settle(tester);
      expect(api.bodies['POST $_pending'], {
        'page_ids': ['p1'],
      });
      expect(root().path.value, _fb);
      expect(find.text('ধাপ ২: কোন পেজ কানেক্ট করবেন?'), findsNothing);
      expect(api.count('GET facebook/my-pages'), greaterThan(lists));
    },
    size: const Size(320, 1600),
  );

  facebookTest('facebook: a refused or late login says why', (
    tester,
    api,
  ) async {
    outsideLinks.add(back('fb_error=cancelled'));
    await settle(tester);
    expect(find.textContaining('অনুমতি দেননি'), findsOneWidget);
    await tester.tap(find.text('ঠিক আছে'));
    await settle(tester);
    expect(find.textContaining('অনুমতি দেননি'), findsNothing);

    api.answers['GET $_pending'] = (
      410,
      {'status': 'failed', 'message': 'This connection has expired.'},
    );
    outsideLinks.add(back('connect=Key123'));
    await settle(tester);
    expect(find.textContaining('সময় শেষ'), findsOneWidget);
    expect(Get.find<FacebookChooseController>().choices, isEmpty);
  });
}
