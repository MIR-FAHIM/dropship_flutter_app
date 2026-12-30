import 'package:dropship_flutter_app/app/modules/dropshipper_panel/common/photo_picker.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/content_dropshipper/controller/content_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/experts_dropshipper/controller/hire_details_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/experts_dropshipper/controller/hire_form_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/experts_dropshipper/model/ad_expert.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/partnership_dropshipper/controller/partnership_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/service/product_files.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/sourcing_dropshipper/controller/sourcing_form_controller.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'dropshipper_test_app.dart';
import 'growth_fakes.dart';
import 'product_fakes.dart';

class _Picker extends PhotoPicker {
  Uint8List? photo;

  @override
  Future<Uint8List?> pick() async => photo;
}

class _Files extends ProductFiles {
  final saved = <String>[];

  @override
  Future<SaveResult> save(List<String> urls, {bool video = false}) async {
    saved.addAll(urls);
    return SaveResult.saved;
  }
}

/// The smallest real PNG: one pixel.
final _png = Uint8List.fromList([
  137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, //
  0, 0, 0, 1, 8, 6, 0, 0, 0, 31, 21, 196, 137, 0, 0, 0, 13, 73, 68, 65, 84, //
  120, 156, 99, 248, 255, 255, 255, 127, 0, 9, 251, 3, 253, 5, 67, 69, 202, //
  0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130,
]);

const _sourcing = 'GET dropshipper/sourcing-requests';
const _addSourcing = 'POST dropshipper/sourcing-requests';
const _job = 'GET $experts/hires/31';
const _hires = 'POST $experts/hires';

void main() {
  setUpAll(setUpDevice);

  final picker = _Picker();
  final files = _Files();
  RootDropshipperController root() => Get.find();

  void growthTest(
    String name,
    String path,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
    Size size = const Size(360, 6000),
  }) => appTest(
    name,
    (tester, api) async {
      root().open(path);
      await settle(tester);
      await body(tester, api);
      root().open('/app/dashboard-new'); // stops asking every 30 seconds
      await settle(tester);
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
    size: size,
    prepare: (api) {
      Get.put<PhotoPicker>(picker..photo = null);
      Get.put<ProductFiles>(files..saved.clear());
      addGrowthAnswers(api);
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
    final body = api.bodies['POST activity/events'] as Map?;
    return [
      for (final event in body?['events'] as List? ?? const [])
        '${event['e']} ${event['v'] ?? event['s'] ?? ''}'.trim(),
    ];
  }

  /* -------------------------------------------------------------- team */

  growthTest('team: code, progress, levels and members', '/app/my-team', (
    tester,
    api,
  ) async {
    expect(find.text('RS-TEST01'), findsWidgets);
    expect(find.textContaining('Karim Test'), findsOneWidget);
    expect(find.text('মোট টিম: ৩ জন'), findsOneWidget);
    expect(find.text('Seller 1'), findsOneWidget);
    expect(find.text('অ্যাক্টিভেশন বাকি'), findsOneWidget);
    await tap(tester, find.text('২য় লেভেল'));
    expect((api.bodies['GET seller-team/members'] as Map)['level'], '2');
    await tap(tester, find.textContaining('প্যাসিভ ইনকাম কীভাবে'));
    expect(root().path.value, '/app/passive-income');
    expect(find.text('৪ লেভেল'), findsOneWidget);
  });

  growthTest(
    'team: a problem is not shown as an empty team',
    '/app/my-team',
    (tester, api) async {
      expect(find.textContaining('টিমের তথ্য আনা যায়নি'), findsWidgets);
      expect(find.text('RS-TEST01'), findsNothing);
    },
    prepare: (api) => api.answers.addAll({
      'GET seller-team/summary': (500, {'message': ''}),
      'GET seller-team/members': (500, {'message': ''}),
    }),
  );

  /* ------------------------------------------------------------ stores */

  growthTest(
    'stores: type, search, then the products of one',
    '/app/all-store',
    (tester, api) async {
      expect(find.text('2 Verified Stores'), findsOneWidget);
      await tap(tester, find.text('Wholesaler (1)'));
      expect(find.text('v03'), findsNothing);
      expect(find.text('v04'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'dhaka');
      await settle(tester);
      expect(find.textContaining('"dhaka" এর সাথে'), findsOneWidget);
      await tap(tester, find.text('ফিল্টার রিসেট করুন'));
      await tap(tester, find.text('v03'));
      expect(root().path.value, '/app/store-products/3');
      expect(find.text('Desk Lamp 1'), findsOneWidget);

      // Searching a store looks at its other pages too.
      await tester.enterText(find.byType(TextField).first, 'Lamp 8');
      await settle(tester);
      expect(find.text('Desk Lamp 8'), findsOneWidget);
      expect(find.text('Desk Lamp 1'), findsNothing);
      await tap(tester, find.text('Desk Lamp 8'));
      expect(root().path.value, '/app/productdetails/8');
    },
    prepare: (api) {
      api.defaults['GET vendors/products/3'] = productPage([1, 2], pages: 2);
      api.secondPage['GET vendors/products/3'] = productPage([8], pages: 2);
    },
  );

  /* ---------------------------------------------------------- sourcing */

  Future<void> fillSourcing(WidgetTester tester) async {
    final form = Get.find<SourcingFormController>();
    await tester.enterText(field(form.nameField), 'New Fan');
    await tester.enterText(field(form.budgetField), '৫০');
    picker.photo = _png;
    await tester.runAsync(form.choosePhoto);
    await settle(tester);
    expect(form.photo.value?.type, contains('png'));
  }

  growthTest(
    'sourcing: checks, then sends the photo and the fields',
    '/app/sourcing-request',
    (tester, api) async {
      await tap(tester, find.text('Submit Request'));
      expect(api.count(_addSourcing), 0);
      expect(find.text('Write the product name.'), findsOneWidget);
      expect(find.text('Add a product photo.'), findsOneWidget);
      await messagesClose(tester);

      picker.photo = Uint8List.fromList([1, 2, 3]);
      await tester.runAsync(Get.find<SourcingFormController>().choosePhoto);
      await settle(tester);
      expect(find.text('Use a JPG, PNG or WEBP photo.'), findsOneWidget);

      await fillSourcing(tester);
      await tap(tester, find.text('Submit Request'));
      expect(api.count(_addSourcing), 1);
      final body = '${api.bodies[_addSourcing]}';
      expect(body, contains('name="product_image"'));
      expect(body, contains('New Fan'));
      expect(body, matches(RegExp(r'name="daily_budget"\s+50\s')));
      expect(body, matches(RegExp(r'name="confirmation_deadline"\s+24h\s')));
      expect(find.textContaining('requirement submitted'), findsOneWidget);
      expect(Get.find<SourcingFormController>().nameField.text, isEmpty);
      expect(await events(tester, api), contains('sourcing.submit'));
    },
  );

  growthTest(
    'sourcing: server errors stay at their field',
    '/app/sourcing-request',
    (tester, api) async {
      await fillSourcing(tester);
      await tap(tester, find.text('Submit Request'));
      expect(find.text('Name is not allowed.'), findsOneWidget);
      expect(Get.find<SourcingFormController>().nameField.text, 'New Fan');
    },
    prepare: (api) => api.answers[_addSourcing] = (
      422,
      {
        'message': 'x',
        'errors': {
          'product_name': ['Name is not allowed.'],
        },
      },
    ),
  );

  growthTest(
    'sourcing: list, answers, withdraw, and new answers by itself',
    '/app/sourcing-request',
    (tester, api) async {
      expect(find.textContaining('৳350'), findsOneWidget);
      expect(find.text('💬 Two colors'), findsOneWidget);
      await tap(tester, find.text('Withdraw'));
      await tap(tester, find.text('না'));
      expect(api.count('DELETE dropshipper/sourcing-requests/1'), 0);
      await tap(tester, find.text('Withdraw'));
      await tap(tester, find.widgetWithText(FilledButton, 'Withdraw'));
      expect(api.count('DELETE dropshipper/sourcing-requests/1'), 1);
      await messagesClose(tester);

      api.defaults[_sourcing] = fakeSourcingList([
        fakeSourcing(1, status: 'rejected', more: {'admin_note': 'No stock'}),
      ]);
      await tester.pump(const Duration(seconds: 30));
      await settle(tester);
      expect(find.text('💬 No stock'), findsOneWidget);

      root().open('/app/dashboard-new');
      await settle(tester);
      final asked = api.count(_sourcing);
      await tester.pump(const Duration(seconds: 61));
      await settle(tester);
      expect(api.count(_sourcing), asked, reason: 'the page is closed');
    },
  );

  /* ----------------------------------------------------------- content */

  growthTest('content: text, photos, copy, save and product', '/app/post', (
    tester,
    api,
  ) async {
    expect((api.bodies['GET feed-posts'] as Map)['user_id'], '9');
    expect(find.text('+2'), findsOneWidget, reason: 'seven photos');
    expect(find.text('See less'), findsNothing);
    await tap(tester, find.text('See more'));
    expect(find.text('See less'), findsOneWidget);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tap(tester, find.text('Copy'));
    expect(copied, startsWith('Bright lamp #ডেস্ক_ল্যাম্প'));
    await messagesClose(tester);
    await tap(tester, find.text('Images'));
    expect(files.saved, hasLength(7));
    await messagesClose(tester);
    await tap(tester, find.text('Desk Lamp'));
    expect(root().path.value, '/app/productdetails/101');
  });

  growthTest('content: like, change and a refused reaction', '/app/post', (
    tester,
    api,
  ) async {
    final posts = Get.find<ContentController>().posts.items;
    expect(find.text('❤️ Love'), findsOneWidget);
    await tap(tester, find.text('👍 Like'));
    expect(api.bodies['POST feed-posts/1/react'], {
      'type': 'like',
      'user_id': 9,
    });
    expect(posts[0].likes.value, 5);

    api.answers['POST feed-posts/2/react'] = (500, {'message': 'Not now'});
    await tap(tester, find.byTooltip('Other reactions').at(1));
    await tap(tester, find.text('😮'));
    expect((api.bodies['POST feed-posts/2/react'] as Map)['type'], 'wow');
    expect(posts[1].reaction.value?.name, 'love', reason: 'put back');
    expect(posts[1].likes.value, 4);
  });

  growthTest('content: search', '/app/post', (tester, api) async {
    api.defaults['GET feed-posts'] = FakeApi.data(fakePage([]));
    await tester.enterText(find.byType(TextField).first, 'fan');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect((api.bodies['GET feed-posts'] as Map)['search'], 'fan');
    expect(find.textContaining('"fan" এর জন্য'), findsOneWidget);
    expect(await events(tester, api), contains('content.search fan'));
    await tap(tester, find.text('সব পোস্ট দেখুন'));
    expect((api.bodies['GET feed-posts'] as Map)['search'], isNull);
  });

  growthTest(
    'content: comments, reply and delete only my own',
    '/app/post',
    (tester, api) async {
      await tap(tester, find.text('Comment'));
      expect(find.text('Ask here'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.byTooltip('Delete comment'), findsOneWidget);
      expect(find.text('Reply'), findsNWidgets(2), reason: 'not on a reply');
      await tap(tester, find.text('Reply'));
      await tester.enterText(find.byType(TextField).last, ' Thanks ');
      await tap(tester, find.byTooltip('Post Comment'));
      expect(api.bodies['POST feed-posts/1/comments'], {
        'comment': 'Thanks',
        'user_id': 9,
        'parent_id': 11,
      });
      await tap(tester, find.byTooltip('Delete comment'));
      await tap(tester, find.text('মুছে ফেলুন'));
      expect(api.count('DELETE feed-posts/comments/12'), 1);
      Navigator.pop(tester.element(find.text('Comments')));
      await settle(tester);
    },
    size: const Size(360, 1400),
  );

  growthTest('content: share to my page', '/app/post', (tester, api) async {
    const share = 'POST feed-posts/2/share-to-page';
    await tap(tester, find.text('Share').at(1));
    await tap(tester, find.text('Post Now'));
    expect(api.count(share), 0, reason: 'two pages, none chosen');
    await tap(tester, find.byType(DropdownButton<int>));
    await tap(tester, find.text('Second Shop').last);
    api.answers[share] = (409, {'message': 'Connect the page again.'});
    await tap(tester, find.text('Post Now'));
    expect(find.text('Connect the page again.'), findsOneWidget);
    api.answers.remove(share);
    await tap(tester, find.text('Post Now'));
    expect(api.bodies[share], {
      'facebook_page_id': 72,
      'custom_caption': 'Short 2',
    });
    expect(find.text('Post Now'), findsNothing);
    await messagesClose(tester);

    api.defaults['GET facebook/pages'] = FakeApi.data(fakePage([]));
    await tap(tester, find.text('Share').at(1));
    await tap(tester, find.text('Connect Facebook Page'));
    expect(root().path.value, '/app/facebook-pages');
  }, size: const Size(360, 3000));

  /* ----------------------------------------------------------- experts */

  test('estimate: the same sum as the server', () {
    final price = ExpertPrice.from(fakePrice)!;
    expect(price.estimate(10, 5)!.total, 6775 + 1000);
    expect(price.estimate(10, 5.1)!.fee, 2000);
    expect(price.estimate(0.1, 3)!.ads, 41); // 40.65 goes up
    expect(price.estimate(0, 5), isNull);
    expect(price.range(1), r'$৫০-এর বেশি');
  });

  growthTest('experts: list, filters and details', '/app/hire-experts', (
    tester,
    api,
  ) async {
    expect(find.text('Nadim'), findsOneWidget);
    expect(find.text('৳১,০০০ থেকে'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, 'গুগল'));
    expect(find.text('Nadim'), findsNothing);
    await tap(tester, find.widgetWithText(ChoiceChip, 'সব প্ল্যাটফর্ম'));
    await tap(tester, find.text('Nadim'));
    expect(find.text('✓ ফানেল'), findsOneWidget);
    expect(find.textContaining('Toy ads'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, 'হোম ডেকর ও কিচেন'));
    expect(find.textContaining('Toy ads'), findsNothing);
    Navigator.pop(tester.element(find.text('✓ ফানেল')));
    await settle(tester);
    await tap(
      tester,
      find.widgetWithText(ChoiceChip, ExpertWords.skills['video_editor']!),
    );
    expect(
      (api.bodies['GET $experts/services'] as Map)['skill'],
      'video_editor',
    );
    expect(find.text('Nadim'), findsNothing);
    expect(await events(tester, api), contains('experts.profile_open 5'));
  });

  growthTest(
    'experts: the three parts, a server error and sending',
    '/app/hire-experts',
    (tester, api) async {
      await tap(tester, find.text('হায়ার করতে যোগাযোগ করুন'));
      final form = Get.find<HireFormController>();
      await tap(tester, find.text('পরের ধাপ'));
      expect(find.text('আপনার পেজের লিংক দিন।'), findsOneWidget);
      await tester.enterText(
        field(form.texts['page_link']!),
        'facebook.com/test',
      );
      await tap(tester, find.widgetWithText(ChoiceChip, 'টিকটক'));
      await tap(tester, find.text('পরের ধাপ'));
      expect(form.part.value, 1);

      await tester.pump(const Duration(seconds: 1));
      await tap(tester, find.text('পরের ধাপ'));
      expect(find.text('একটি প্রোডাক্ট বাছাই করুন।'), findsOneWidget);
      await tap(tester, find.byType(DropdownButton<String>));
      await tap(tester, find.text('কিডস ও টয়স').last);
      await tap(tester, find.text('Desk Lamp'));
      expect(form.picked['video'], 'product', reason: 'it has one');
      await tap(tester, find.text('পরের ধাপ'));
      expect(form.part.value, 2);

      // The budget of the expert, 7 days: $35 is the first step.
      expect(find.text('৳৫,৭৪৩'), findsOneWidget);
      await tester.enterText(field(form.texts['daily_budget_usd']!), '3');
      await tester.enterText(field(form.texts['brief']!), 'Ten orders a day');
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, find.text('রিকোয়েস্ট পাঠান'));
      expect(find.textContaining(r'কমপক্ষে $৫ দিন'), findsOneWidget);
      expect(api.count(_hires), 0);
      await tester.enterText(field(form.texts['daily_budget_usd']!), '১০');

      api.answers[_hires] = (
        422,
        {
          'message': 'x',
          'errors': {
            'page_link': ['The page link is not correct.'],
          },
        },
      );
      await tap(tester, find.text('রিকোয়েস্ট পাঠান'));
      expect(form.part.value, 0);
      expect(find.text('The page link is not correct.'), findsOneWidget);
      await messagesClose(tester);

      // Closing loses nothing.
      Navigator.pop(tester.element(find.text('পরের ধাপ')));
      await settle(tester);
      await tap(tester, find.text('হায়ার করতে যোগাযোগ করুন'));
      expect(form.texts['page_link']!.text, 'facebook.com/test');
      expect(form.product.value?.id, 101);
      for (var i = 0; i < 2; i++) {
        await tester.pump(const Duration(seconds: 1));
        await tap(tester, find.text('পরের ধাপ'));
      }
      api.answers.remove(_hires);
      api.defaults['GET $experts/experts'] = FakeApi.data({
        'experts': [fakeExpert(request: 31)],
      });
      await tester.pump(const Duration(seconds: 1));
      await tap(tester, find.text('রিকোয়েস্ট পাঠান'));
      expect(api.bodies[_hires], {
        'expert_id': 5,
        'brief': 'Ten orders a day',
        'preferred_time': HireFormController.times.first,
        'details': {
          'platform': 'tiktok',
          'campaign': 'message',
          'category': 'kids_toys',
          'video': 'product',
          'experience': 'none',
          'page_link': 'facebook.com/test',
          'product_id': 101,
          'daily_budget_usd': 10,
          'days': 7,
        },
      });
      expect(find.text('✅ আপনার রিকোয়েস্ট পাঠানো হয়েছে'), findsOneWidget);
      expect(await events(tester, api), contains('experts.hire_request 5'));
      await messagesClose(tester);
      await tap(tester, find.text('রিকোয়েস্ট ও মেসেজ দেখুন'));
      expect(root().path.value, '/app/my-hires?open=31');
      expect(find.text('Ten orders a day'), findsOneWidget);
    },
  );

  growthTest(
    'experts: a service has the short form, an ad service the full one',
    '/app/hire-experts',
    (tester, api) async {
      await tap(tester, find.text('Service 2'));
      await tap(tester, find.text('হায়ার করতে যোগাযোগ করুন').last);
      expect(find.text('পরের ধাপ'), findsOneWidget);
      Navigator.pop(tester.element(find.text('পরের ধাপ')));
      await settle(tester);
      await tap(tester, find.text('Service 1'));
      await tap(tester, find.text('হায়ার করতে যোগাযোগ করুন').last);
      final form = Get.find<HireFormController>();
      await tap(tester, find.text('রিকোয়েস্ট পাঠান'));
      expect(find.text('আপনার কী দরকার, একটু লিখুন।'), findsOneWidget);
      await tester.enterText(field(form.texts['brief']!), 'Five banners');
      await tap(tester, find.text('রিকোয়েস্ট পাঠান'));
      expect(api.bodies[_hires], {
        'service_id': 1,
        'brief': 'Five banners',
        'preferred_time': HireFormController.times.first,
      });
      Navigator.pop(tester.element(find.text('রিকোয়েস্ট ও মেসেজ দেখুন')));
      await settle(tester);
    },
  );

  /* ---------------------------------------------------------- my hires */

  growthTest('hires: list, message with a link, cancel', '/app/my-hires', (
    tester,
    api,
  ) async {
    expect(find.text('চলমান · ১'), findsOneWidget);
    await tap(tester, find.text('Ad expert: Nadim'));
    expect(root().path.value, '/app/my-hires?open=31');
    expect(find.textContaining('এক্সপার্ট ঠিক করছে'), findsOneWidget);
    expect(find.text('We will call you'), findsOneWidget);
    expect(find.text(r'$১০ × ৭ দিন = $৭০'), findsOneWidget);

    final job = Get.find<HireDetailsController>();
    const post = 'POST $experts/hires/31/updates';
    await tester.enterText(field(job.messageField), 'Call after 5');
    await tester.enterText(field(job.linkField), 'not a link');
    await tap(tester, find.text('পাঠান'));
    expect(api.count(post), 0);
    expect(find.text('লিংকটি ঠিক নেই।'), findsOneWidget);
    await tester.enterText(field(job.linkField), 'drive.test/a');
    api.defaults[post] = FakeApi.data(fakeHire());
    await tap(tester, find.text('পাঠান'));
    expect(api.bodies[post], {
      'body': 'Call after 5',
      'link': 'https://drive.test/a',
    });
    expect(job.messageField.text, isEmpty);

    const cancel = 'POST $experts/hires/31/cancel';
    await tap(tester, find.text('বাতিল করুন'));
    await tap(tester, find.text('না, থাক'));
    expect(api.count(cancel), 0);
    await tap(tester, find.text('বাতিল করুন'));
    await tap(tester, find.text('বাজেট নেই'));
    api.defaults[cancel] = FakeApi.data(
      fakeHire(status: 'cancelled', key: 'cancelled', step: '', who: ''),
    );
    await tap(tester, find.text('হ্যাঁ, বাতিল করুন'));
    expect(api.bodies[cancel], {'reason': 'বাজেট নেই'});
    expect(find.text('রিকোয়েস্টটি বাতিল হয়েছে'), findsOneWidget);
    expect(find.text('পাঠান'), findsNothing);
    expect(
      await events(tester, api),
      containsAll(['hires.message_send 31', 'hires.status_change cancel']),
    );
  });

  Map<String, dynamic> toAgree({num shortBy = 0}) => fakeHire(
    status: 'contacted',
    key: 'agree_total',
    step: 'money',
    who: 'dropshipper',
    more: {
      'money': {
        'status': null,
        'to_agree': {
          'usd': 70,
          'dollar_rate': 135.5,
          'ads': 9485,
          'fee': 2000,
          'total': 11485,
        },
        'available': 12345.5,
        'short_by': shortBy,
      },
    },
  );

  growthTest(
    'hires: agree to the total, then stop with a reason',
    '/app/my-hires?open=31',
    (tester, api) async {
      const money = 'POST $experts/hires/31/money';
      final locked = {
        'status': 'locked',
        'to_agree': null,
        'locked_ads': 9485,
        'locked_fee': 2000,
        'spent_usd': 10,
        'spent': 1355,
      };
      api.defaults[money] = FakeApi.data(
        fakeHire(
          status: 'active',
          key: 'work',
          step: 'work',
          who: 'expert',
          more: {'money': locked},
        ),
      );
      final balance = api.count('GET users/getBalance/9');
      await tap(tester, find.text('রাজি আছি, ৳১১,৪৮৫ লক করুন'));
      expect(api.bodies[money], {'total': 11485});
      expect(find.text('ওয়ালেটে লক আছে'), findsOneWidget);
      expect(find.text('কাজ সম্পন্ন'), findsNothing, reason: 'money is locked');
      expect(api.count('GET users/getBalance/9'), greaterThan(balance));
      await messagesClose(tester);

      const cancel = 'POST $experts/hires/31/cancel';
      await tap(tester, find.text('কাজ বন্ধ করুন'));
      expect(find.textContaining('শেষ খরচ যাচাই করে'), findsOneWidget);
      await tap(tester, find.text('হ্যাঁ, কাজ বন্ধ করুন'));
      expect(api.count(cancel), 0, reason: 'a reason is needed');
      api.defaults[cancel] = FakeApi.data(
        fakeHire(
          status: 'active',
          key: 'stop',
          step: 'finish',
          more: {
            'money': {...locked, 'stop_requested_at': '2026-12-22T04:00:00Z'},
          },
        ),
      );
      await tap(tester, find.text('স্টক শেষ'));
      await tap(tester, find.text('হ্যাঁ, কাজ বন্ধ করুন'));
      expect(api.count(cancel), 1);
      expect(find.text('কাজ বন্ধ করা হচ্ছে'), findsOneWidget);
      expect(find.text('কাজ বন্ধ করুন'), findsNothing);
    },
    prepare: (api) => api.defaults[_job] = FakeApi.data(toAgree()),
  );

  growthTest(
    'hires: too little balance leads to recharge',
    '/app/my-hires?open=31',
    (tester, api) async {
      expect(find.textContaining('৳৫০০ রিচার্জ করুন'), findsOneWidget);
      expect(find.textContaining('লক করুন'), findsNothing);
      await tap(tester, find.text('রিচার্জ করুন'));
      expect(root().path.value, '/app/billing/payments');
    },
    prepare: (api) => api.defaults[_job] = FakeApi.data(toAgree(shortBy: 500)),
  );

  growthTest(
    'hires: another price is answered, a finished job is rated',
    '/app/my-hires?open=31',
    (tester, api) async {
      expect(find.text('নতুন এক্সপার্ট: Sadia'), findsOneWidget);
      const price = 'POST $experts/hires/31/price';
      api.defaults[price] = FakeApi.data(
        fakeHire(
          status: 'completed',
          key: 'rate',
          step: 'finish',
          who: 'dropshipper',
        ),
      );
      await tap(tester, find.text('না, অন্য কাউকে দিন'));
      expect(api.bodies[price], {'agree': false});
      await messagesClose(tester);
      const review = 'POST $experts/hires/31/review';
      api.defaults[review] = FakeApi.data(
        fakeHire(
          status: 'completed',
          key: 'done',
          step: 'finish',
          who: '',
          more: {'rating': 4, 'review': 'Good'},
        ),
      );
      await tap(tester, find.byTooltip('৪/৫'));
      await tester.enterText(
        field(Get.find<HireDetailsController>().reviewField),
        'Good',
      );
      await tap(tester, find.text('রিভিউ দিন'));
      expect(api.bodies[review], {'rating': 4, 'review': 'Good'});
      expect(find.text('⭐ ৪/৫ — “Good”'), findsOneWidget);
    },
    prepare: (api) => api.defaults[_job] = FakeApi.data(
      fakeHire(
        status: 'contacted',
        key: 'price',
        who: 'dropshipper',
        more: {
          'price_offer': {
            'title': 'Ad expert: Sadia',
            'quote': fakePrice,
            'estimate': {'usd': 70, 'ad_cost': 9485, 'fee': 2000},
          },
        },
      ),
    ),
  );

  growthTest(
    'hires: a lost job, and new messages by itself',
    '/app/my-hires?open=31',
    (tester, api) async {
      expect(find.text('এই কাজটি পাওয়া যায়নি।'), findsOneWidget);
      api.answers.remove(_job);
      await tester.pump(const Duration(seconds: 30));
      await settle(tester);
      expect(find.text('We will call you'), findsOneWidget);
    },
    prepare: (api) => api.answers[_job] = (404, {'message': 'Hire not found'}),
  );

  /* ------------------------------------------------------- partnership */

  growthTest(
    'partnership: code from a link, consent, end',
    '/app/marketer-partnership?ref=RB-TEST12',
    (tester, api) async {
      const accept = 'POST marketer-client/referral/accept';
      expect(api.bodies['POST marketer-client/referral/preview'], {
        'ref_code': 'RB-TEST12',
      });
      expect(find.text('Sumi Test'), findsOneWidget);
      await tap(tester, find.text('পার্টনারশিপ গ্রহণ করুন'));
      expect(api.count(accept), 0, reason: 'no consent yet');
      await tap(tester, find.byType(Checkbox));
      const relation = 'GET marketer-client/relationship';
      api.defaults[relation] = FakeApi.data({
        'id': 41,
        'accepted_at': '2026-12-29T04:00:00Z',
        'marketer': {'name': 'Sumi Test', 'business_name': 'Scale Up'},
      });
      await tap(tester, find.text('পার্টনারশিপ গ্রহণ করুন'));
      expect(api.bodies[accept], {
        'ref_code': 'RB-TEST12',
        'consent': true,
        'consent_version': 'pilot-v2',
      });
      expect(find.text('সক্রিয়'), findsOneWidget);
      expect(find.textContaining('২৯ ডিসে ২০২৬'), findsOneWidget);
      await messagesClose(tester);

      await tap(tester, find.text('পার্টনারশিপ শেষ করুন'));
      await tap(tester, find.text('না'));
      expect(api.count('PATCH marketer-client/41/end'), 0);
      await tap(tester, find.text('পার্টনারশিপ শেষ করুন'));
      api.defaults[relation] = FakeApi.data(null);
      await tap(tester, find.text('হ্যাঁ, শেষ করুন'));
      expect(api.count('PATCH marketer-client/41/end'), 1);
      expect(find.text('যাচাই করুন'), findsOneWidget);
    },
  );

  growthTest(
    'partnership: wrong code, and a changed code is checked again',
    '/app/marketer-partnership',
    (tester, api) async {
      const invitation = 'POST marketer-client/invitation/preview';
      final code = Get.find<PartnershipController>().codeField;
      api.answers[invitation] = (404, {'message': 'x'});
      await tester.enterText(field(code), 'abc');
      await tap(tester, find.text('যাচাই করুন'));
      expect(api.bodies[invitation], {'code': 'abc'});
      expect(find.textContaining('কোডটি বৈধ নয়'), findsOneWidget);
      await tester.enterText(field(code), 'rb-test12');
      await tap(tester, find.text('যাচাই করুন'));
      expect(find.text('Sumi Test'), findsOneWidget);
      await tester.enterText(field(code), 'rb-test13');
      await settle(tester);
      expect(find.text('Sumi Test'), findsNothing);
    },
  );
}
