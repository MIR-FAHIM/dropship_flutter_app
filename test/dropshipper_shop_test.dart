import 'package:dropship_flutter_app/app/modules/dropshipper_panel/facebook_dropshipper/controller/facebook_post_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/my_store_dropshipper/controller/page_design_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/my_store_dropshipper/controller/store_orders_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/my_store_dropshipper/controller/store_page_form_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/my_store_dropshipper/controller/store_profile_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/website_dropshipper/controller/ecommerce_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/website_dropshipper/controller/website_controller.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'dropshipper_test_app.dart';
import 'product_fakes.dart';
import 'shop_fakes.dart';

const _store = '/app/store-profile';
const _fb = '/app/facebook-pages';

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find();

  void shopTest(
    String name,
    String path,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
  }) => appTest(
    name,
    (tester, api) async {
      root().open(path);
      await settle(tester);
      await body(tester, api);
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
    prepare: (api) {
      addShopAnswers(api);
      prepare?.call(api);
    },
  );
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  Future<void> messagesClose(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await settle(tester, 14);
  }

  Finder field(TextEditingController controller) => find.byWidgetPredicate(
    (widget) => widget is TextField && widget.controller == controller,
  );

  Future<List<String>> events(WidgetTester tester, FakeApi api) async {
    root().tracker.flush();
    await settle(tester);
    return api.events;
  }

  /// Another app in front, then ours again.
  Future<void> comeBack(WidgetTester tester) async {
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
  }

  Map<String, dynamic> body(FakeApi api, String key) =>
      Map<String, dynamic>.from(api.bodies[key] as Map);

  /* ---------------------------------------------------------- my store */

  shopTest('store: saves the shop, a wrong pixel is stopped', _store, (
    tester,
    api,
  ) async {
    const save = 'POST reseller-store-profiles/update/3';
    final shop = Get.find<StoreProfileController>();
    expect(find.text('Profile #3'), findsOneWidget);
    expect(find.text('Pixel connected'), findsOneWidget);
    await tester.enterText(field(shop.fields['facebook_pixel_id']!), '12ab');
    await tap(tester, find.text('Update Store Profile'));
    expect(api.count(save), 0);
    await messagesClose(tester);
    await tester.enterText(
      field(shop.fields['facebook_pixel_id']!),
      '১২৩৪৫ 6789012',
    );
    await tester.enterText(field(shop.fields['shop_name']!), 'New Name');
    await tap(tester, find.text('Update Store Profile'));
    final sent = body(api, save);
    expect(sent['shop_name'], 'New Name');
    expect(sent['facebook_pixel_id'], '123456789012');
    expect(sent.containsKey('facebook_capi_token'), isFalse);
    expect(await events(tester, api), contains('store.profile_save update'));
  });

  shopTest(
    'store: no shop yet makes a new one',
    _store,
    (tester, api) async {
      final shop = Get.find<StoreProfileController>();
      await tester.enterText(field(shop.fields['shop_name']!), 'First');
      await tap(tester, find.text('Create Store Profile'));
      expect(api.count('POST reseller-store-profiles/add'), 1);
    },
    prepare: (api) => api.answers['GET reseller-store-profiles/reseller/9'] = (
      404,
      {'status': 'failed', 'message': 'not found'},
    ),
  );

  shopTest('store: pages change, are edited and deleted', _store, (
    tester,
    api,
  ) async {
    const update = 'PUT reseller-product-pages/update/1';
    await tap(tester, find.text('Product Pages'));
    expect(find.text('My lamp 1'), findsOneWidget);
    await tap(tester, find.byType(Switch));
    expect(body(api, update)['published_status'], 'draft');
    expect(find.text('Draft'), findsNWidgets(2));
    await messagesClose(tester);

    await tap(tester, find.byTooltip('Edit'));
    final form = Get.find<StorePageFormController>();
    await tester.enterText(field(form.priceField), '100');
    await tap(tester, find.text('Save Product Page'));
    expect(find.textContaining('Minimum admin/base price'), findsOneWidget);
    await tester.enterText(field(form.priceField), '800');
    await tap(tester, find.text('Save Product Page'));
    final sent = body(api, update);
    expect(sent['selling_price'], 800);
    expect(sent['custom_description'], '<p><b>Bright</b> lamp</p>');
    expect(find.textContaining('800'), findsOneWidget);
    await messagesClose(tester);

    await tap(tester, find.byTooltip('Copy link'));
    await messagesClose(tester);
    await tap(tester, find.byTooltip('Delete'));
    await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
    expect(api.count('DELETE reseller-product-pages/remove/1'), 1);
    expect(find.text('My lamp 1'), findsNothing);
    // A tab is no step of its own for Back.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(root().path.value, '/app/dashboard-new');
  });

  shopTest('store: design of a page', '$_store?tab=product-pages', (
    tester,
    api,
  ) async {
    await tap(tester, find.byTooltip('Design'));
    final design = Get.find<PageDesignController>();
    await tester.enterText(field(design.badgeField), 'Eid <b>offer');
    await settle(tester);
    await tap(tester, find.text('Save Design'));
    final sent = body(api, 'PUT reseller-product-pages/design/1');
    expect(sent['template_id'], 'default');
    expect(sent['design_settings']['hero']['badge_text'], 'Eid boffer');
  });

  shopTest('store: orders are changed and passed', '$_store?tab=orders', (
    tester,
    api,
  ) async {
    const list = 'GET landing-page-orders/list';
    const pass = 'POST landing-page-orders/pass-order-to-reseller-brain/1';
    expect(find.text('Buyer 1'), findsOneWidget);
    expect(find.text('Facebook Ad'), findsOneWidget);
    expect(find.text('Passed'), findsOneWidget);
    await tap(tester, find.text('Pending').first);
    expect(body(api, list)['status'], 'pending');

    await tap(tester, find.byTooltip('Edit'));
    final orders = Get.find<StoreOrdersController>();
    await tester.enterText(field(orders.quantityField), '3');
    await settle(tester);
    await tap(tester, find.text('Save Order'));
    expect(body(api, 'PUT landing-page-orders/update/1')['total_amount'], 2200);
    await messagesClose(tester);

    await tap(tester, find.byTooltip('View details'));
    expect(find.text('Order Details'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);

    await tap(tester, find.text('ResellerBrain-এ পাঠান'));
    await tap(tester, find.text('না'));
    expect(api.count(pass), 0);
    await tap(tester, find.text('ResellerBrain-এ পাঠান'));
    await tap(tester, find.text('Continue'));
    expect(api.count(pass), 1);
  });

  /* --------------------------------------------------- product details */

  shopTest('product: makes its landing page', '/app/productdetails/1', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('Make Product Page'));
    api.defaults['GET products/details/1'] = FakeApi.data({
      ...fakeProduct(1),
      'reseller_product_page': fakeStorePage(1)..remove('product'),
    });
    final form = Get.find<StorePageFormController>();
    await tester.enterText(field(form.priceField), '700');
    await tap(tester, find.text('Save Product Page'));
    final sent = body(api, 'POST reseller-product-pages/add');
    expect((sent['reseller_id'], sent['product_id']), (9, 1));
    await messagesClose(tester);
    expect(find.text('Edit Product Page'), findsOneWidget);
    expect(find.textContaining('/store/product/lamp-1'), findsOneWidget);
    await tap(tester, find.text('View Public Page'));
    expect(openedUrls.single, endsWith('/store/product/lamp-1'));
  });

  shopTest(
    'product: without a shop it leads to the shop',
    '/app/productdetails/1',
    (tester, api) async {
      await tap(tester, find.text('Setup your own shop'));
      expect(root().path.value, _store);
    },
    prepare: (api) => api.defaults['GET reseller-store-profiles/reseller/9'] =
        FakeApi.data(null),
  );

  /* ---------------------------------------------------------- facebook */

  shopTest(
    'facebook: first page is connected outside, then shown',
    _fb,
    (tester, api) async {
      expect(find.text('মাত্র ৩ ধাপে কানেক্ট করুন'), findsOneWidget);
      expect(find.text('পোস্ট হিস্টোরি'), findsNothing);
      await tap(tester, find.text('Facebook দিয়ে কানেক্ট করুন'));
      expect(openedUrls.single, startsWith('https://facebook.test/login'));
      api.answers.clear();
      await comeBack(tester);
      expect(find.text('Test Page 1'), findsOneWidget);
      expect(find.text('পেজ কানেক্ট হয়েছে'), findsOneWidget);
      expect(await events(tester, api), contains('fbpage.connect_start'));
    },
    prepare: (api) => api.answers['GET facebook/my-pages'] = (
      200,
      FakeApi.data({'configured': true, 'pages': <Object>[]}),
    ),
  );

  shopTest('facebook: check, reconnect, disconnect', _fb, (tester, api) async {
    expect(find.textContaining('Test Page 2 পেজে এখন পোস্ট'), findsOneWidget);
    api.answers['POST facebook/my-pages/1/check'] = (
      200,
      FakeApi.data({'status': 'connected'}),
    );
    await tap(tester, find.text('কানেকশন চেক'));
    expect(find.text('কানেকশন ঠিক আছে ✓'), findsOneWidget);
    await messagesClose(tester);
    await tap(tester, find.text('ডিসকানেক্ট').first);
    await tap(tester, find.widgetWithText(FilledButton, 'ডিসকানেক্ট'));
    expect(api.count('DELETE facebook/my-pages/1'), 1);
    expect(find.text('Test Page 1'), findsNothing);
    await messagesClose(tester);
    await tap(tester, find.text('আবার কানেক্ট করুন'));
    expect(openedUrls, hasLength(1));
    expect(
      await events(tester, api),
      containsAll([
        'fbpage.disconnect Test Page 1',
        'fbpage.reconnect Test Page 2',
      ]),
    );
  });

  shopTest(
    'facebook: not ready on the server',
    _fb,
    (tester, api) async {
      expect(find.textContaining('এখনো চালু হয়নি'), findsOneWidget);
      await tap(tester, find.text('Facebook দিয়ে কানেক্ট করুন'));
      expect(api.count('GET facebook/connect/start'), 0);
    },
    prepare: (api) => api.defaults['GET facebook/my-pages'] = FakeApi.data({
      'configured': false,
      'pages': <Object>[],
    }),
  );

  shopTest('facebook: history, filters and cancel', '$_fb?tab=history', (
    tester,
    api,
  ) async {
    const list = 'GET facebook/my-posts';
    expect(find.text('Lamp of post 1'), findsOneWidget);
    expect(find.text('Photo was refused'), findsOneWidget);
    expect(find.text('ব্যর্থ (১)'), findsOneWidget);
    expect(api.count('POST facebook/my-posts/refresh-stats'), 1);
    await tap(tester, find.text('ব্যর্থ (১)'));
    expect(body(api, list)['status'], 'failed');
    await tap(tester, find.text('Facebook-এ দেখুন'));
    expect(openedUrls.single, 'https://facebook.test/p1');
    api.answers['DELETE facebook/my-posts/2'] = (
      409,
      {'status': 'failed', 'message': 'reconnect'},
    );
    await tap(tester, find.text('বাতিল করুন'));
    await tap(tester, find.text('হ্যাঁ, বাতিল করুন'));
    expect(find.textContaining('আগে পেজটি আবার কানেক্ট'), findsOneWidget);
    await messagesClose(tester);
    await tap(tester, find.text('Lamp of post 1'));
    expect(root().path.value, '/app/productdetails/1');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(root().path.value, '$_fb?tab=history');
  });

  const publish = 'POST facebook/products/1/publish';

  shopTest('facebook: posts a product now', '/app/productdetails/1', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('Facebook-এ পোস্ট করুন'));
    final post = Get.find<FacebookPostController>();
    expect(post.chosenPages, {1, 3});
    expect(post.chosenPhotos, [0, 1, 2, 3]);
    expect(post.captionField.text, contains('দাম: ৳৭০০'));
    await tester.enterText(field(post.priceField), '৮৫০');
    await settle(tester);
    expect(post.captionField.text, contains('দাম: ৳৮৫০'));
    await tester.enterText(field(post.captionField), 'My words');
    await tester.enterText(field(post.priceField), '900');
    await settle(tester);
    expect(post.captionField.text, 'My words');
    await tap(tester, find.bySemanticsLabel('ছবি ৫'));
    await tap(tester, find.bySemanticsLabel('ছবি ৬'));
    expect(find.text('সর্বোচ্চ ৫টি ছবি'), findsOneWidget);
    await messagesClose(tester);
    await tap(tester, find.text('২টি পেজে পোস্ট করুন'));
    final sent = body(api, publish);
    expect(sent['page_ids'], [1, 3]);
    expect(sent['caption'], 'My words');
    expect(sent['image_indexes'], [0, 1, 2, 3, 4]);
    expect(sent.containsKey('scheduled_at'), isFalse);
    expect(find.text('পোস্ট হয়েছে ✓'), findsOneWidget);
    expect(find.text('এখানে কানেক্ট করুন'), findsOneWidget);
    await messagesClose(tester);
    await tap(tester, find.text('শেষ'));
    expect(find.text('Desk Lamp 1'), findsWidgets);
    expect(
      await events(tester, api),
      containsAll(['facebook.post_open 1', 'facebook.post_publish 2 pages']),
    );
  });

  shopTest('facebook: plans a product for later', '/app/productdetails/1', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('Facebook-এ পোস্ট করুন'));
    final post = Get.find<FacebookPostController>();
    await tap(tester, find.text('✓ Test Page 3'));
    await tap(tester, find.text('সময় ঠিক করুন'));
    post.time.value = DateTime.now().add(const Duration(minutes: 5));
    await settle(tester);
    await tap(tester, find.text('পোস্ট শিডিউল করুন'));
    expect(find.text('অন্তত ১৫ মিনিট পরের সময় দিন'), findsOneWidget);
    expect(api.count(publish), 0);
    await messagesClose(tester);
    post.time.value = DateTime.now().add(const Duration(hours: 3));
    await settle(tester);
    await tap(tester, find.text('পোস্ট শিডিউল করুন'));
    final sent = body(api, publish);
    expect(sent['page_ids'], [1]);
    expect(sent['scheduled_at'], endsWith('Z'));
  });

  shopTest(
    'facebook: without a page the form leads to the pages',
    '/app/productdetails/1',
    (tester, api) async {
      await tap(tester, find.text('Facebook-এ পোস্ট করুন'));
      await tap(tester, find.text('Facebook পেজ কানেক্ট করুন'));
      expect(root().path.value, _fb);
    },
    prepare: (api) => api.defaults['GET facebook/products/1/draft'] =
        FakeApi.data({'pages': <Object>[], 'images': <Object>[]}),
  );

  shopTest(
    'facebook: a failed post still tells about each page',
    '/app/productdetails/1',
    (tester, api) async {
      await tap(tester, find.text('Facebook-এ পোস্ট করুন'));
      await tap(tester, find.text('২টি পেজে পোস্ট করুন'));
      expect(find.text('Facebook পোস্টটি নেয়নি: Too big'), findsOneWidget);
      expect(
        await events(tester, api),
        isNot(contains(startsWith('facebook.post_publish'))),
      );
    },
    prepare: (api) => api.answers[publish] = (
      502,
      {
        'status': 'failed',
        'message': 'x',
        'data': {
          'results': [
            {'page_name': 'Test Page 1', 'ok': false, 'message': 'Too big'},
          ],
        },
      },
    ),
  );

  /* ----------------------------------------------------------- website */

  shopTest('website: keys, save, new secret, webhook', '/app/my-website', (
    tester,
    api,
  ) async {
    expect(find.text('KEY-FAKE'), findsOneWidget);
    expect(find.text('SECRET-FAKE'), findsNothing);
    await tap(tester, find.byTooltip('দেখান'));
    expect(find.text('SECRET-FAKE'), findsOneWidget);
    await tap(tester, find.byTooltip('API Secret কপি করুন'));
    await messagesClose(tester);

    final site = Get.find<WebsiteController>();
    await tester.enterText(field(site.nameField), '');
    await tap(tester, find.text('সেটিংস আপডেট করুন'));
    expect(api.count('POST partner/store/save'), 0);
    await tester.enterText(field(site.nameField), 'Rahim Shop');
    await tester.enterText(field(site.domainField), ' Shop.Rahim.TEST ');
    await tap(tester, find.text('সেটিংস আপডেট করুন'));
    expect(
      body(api, 'POST partner/store/save')['store_domain'],
      'shop.rahim.test',
    );
    await messagesClose(tester);

    await tap(tester, find.text('টেস্ট পিং পাঠান'));
    expect(find.textContaining('Webhook টেস্ট সফল'), findsOneWidget);
    await messagesClose(tester);

    await tap(tester, find.text('নতুন API Secret তৈরি করুন'));
    await tap(tester, find.text('না'));
    expect(api.count('POST partner/store/regenerate-secret'), 0);
    await tap(tester, find.text('নতুন API Secret তৈরি করুন'));
    await tap(tester, find.text('হ্যাঁ, নতুন তৈরি করুন'));
    expect(api.count('POST partner/store/regenerate-secret'), 1);

    final seen = await events(tester, api);
    expect(seen, contains('website.copy_key API Secret'));
    expect('$seen', isNot(contains('SECRET-FAKE')));
  });

  shopTest(
    'website: a refused webhook key does not log out',
    '/app/my-website',
    (tester, api) async {
      await tap(tester, find.text('টেস্ট পিং পাঠান'));
      expect(find.text('Invalid API credentials'), findsOneWidget);
      expect(Get.currentRoute, Routes.ROOT_DROPSHIPPER);
    },
    prepare: (api) => api.answers['POST partner/v1/webhook/test'] = (
      401,
      {'status': 'failed', 'message': 'Invalid API credentials'},
    ),
  );

  shopTest(
    'website: first save makes the keys',
    '/app/my-website',
    (tester, api) async {
      expect(find.textContaining('এখনও কোনো কী তৈরি'), findsOneWidget);
      api.answers.clear();
      await tester.enterText(
        field(Get.find<WebsiteController>().nameField),
        'Rahim Shop',
      );
      await tap(tester, find.text('API কী তৈরি ও সেভ করুন'));
      expect(find.text('KEY-FAKE'), findsOneWidget);
    },
    prepare: (api) => api.answers['GET partner/store'] = (
      200,
      FakeApi.data({'has_store': false, 'store': null}),
    ),
  );

  shopTest('ecommerce: interest, question, demo', '/app/ecommerce-website', (
    tester,
    api,
  ) async {
    const lead = 'POST ecommerce-website-leads';
    await tap(tester, find.text('আগ্রহী — পরে কথা বলব'));
    expect(body(api, lead), {'lead_type': 'interested_later'});
    await messagesClose(tester);
    await tap(tester, find.text('আমার প্রশ্ন আছে'));
    await tap(tester, find.text('প্রশ্ন পাঠান'));
    expect(api.count(lead), 1);
    await messagesClose(tester);
    await tester.enterText(
      field(Get.find<EcommerceController>().questionField),
      'How much?',
    );
    await settle(tester);
    await tap(tester, find.text('প্রশ্ন পাঠান'));
    expect(body(api, lead), {'lead_type': 'question', 'message': 'How much?'});
    await messagesClose(tester);
    await tap(tester, find.text('আগে ডেমো দেখি'));
    expect(openedUrls.single, startsWith('https://jashorebro.'));
    await tap(tester, find.text('আগেই ওয়েবসাইট আছে?'));
    expect(root().path.value, '/app/my-website');
  });

  /* ------------------------------------------------------------ claude */

  shopTest(
    'claude: steps, then connected when they come back',
    '/app/claude-ai',
    (tester, api) async {
      expect(find.text('Connectors-এ যান'), findsOneWidget);
      await tap(tester, find.text('কপি করুন'));
      await messagesClose(tester);
      await tap(tester, find.text('কম্পিউটার / ব্রাউজার'));
      await tap(tester, find.text('Claude খুলুন'));
      expect(openedUrls.single, 'https://claude.ai/customize/connectors');
      api.answers.clear();
      await comeBack(tester);
      expect(find.text('Claude যুক্ত আছে'), findsOneWidget);
    },
    prepare: (api) => api.answers['GET connector/claude'] = (200, fakeClaude()),
  );

  shopTest('claude: asks a question and disconnects', '/app/claude-ai', (
    tester,
    api,
  ) async {
    await tap(tester, find.textContaining('আমার ব্যালেন্স কত'));
    expect(openedUrls.single, startsWith('https://claude.ai/new?q='));
    await messagesClose(tester);
    await tap(tester, find.text('সংযোগ বন্ধ করুন'));
    api.answers['GET connector/claude'] = (200, fakeClaude());
    await tap(tester, find.widgetWithText(FilledButton, 'সংযোগ বন্ধ করুন'));
    expect(api.count('DELETE connector/claude'), 1);
    expect(find.text('যেভাবে যুক্ত করবেন'), findsOneWidget);
  });

  shopTest(
    'claude: not for this account',
    '/app/claude-ai',
    (tester, api) async =>
        expect(find.textContaining('শুধু চালু থাকা ড্রপশিপার'), findsOneWidget),
    prepare: (api) =>
        api.answers['GET connector/claude'] = (200, fakeClaude(can: false)),
  );
}
