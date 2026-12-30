import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/controller/favourites_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/controller/product_details_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/controller/product_list_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/model/leaderboard_row.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/model/product.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/products_dropshipper/service/product_files.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'dropshipper_test_app.dart';
import 'product_fakes.dart';

class FakeFiles extends ProductFiles {
  final saved = <String>[];
  String? shared;
  SaveResult result = SaveResult.saved;

  @override
  Future<SaveResult> save(List<String> urls, {bool video = false}) async {
    saved.addAll(urls);
    return result;
  }

  @override
  Future<bool> share(List<String> urls, String text) async {
    shared = text;
    return true;
  }
}

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find<RootDropshipperController>();
  final files = FakeFiles();

  void productTest(
    String name,
    String path,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
    Size size = const Size(360, 3400),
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
      // Before the app's own binding, which then keeps this one.
      Get.put<ProductFiles>(files..saved.clear());
      addProductAnswers(api);
      prepare?.call(api);
    },
  );

  group('product values', () {
    Product of(Map<String, dynamic> json) => Product.fromJson(json);

    test('price: admin price, else vendor price + 5% in full taka', () {
      expect(of({'admin_price': '450.00', 'unit_price': 400}).price, 450);
      expect(of({'admin_price': null, 'unit_price': '333'}).price, 350);
      expect(taka(349.65), '৳349.65');
      expect(taka(125000.5), '৳1,25,000.5');
      expect(
        of({'admin_price': 100, 'sale_price': 80}).discountLabel,
        '20% OFF',
      );
      expect(of({'admin_price': 100, 'sale_price': 120}).salePrice, isNull);
    });

    test('star: 4 when unknown', () {
      expect(of({}).star, 4);
      expect(of({'star_rating': 1}).star, 1);
    });

    test('photos: once each, only real ones', () {
      final product = of(fakeProduct(1));
      expect(product.images, [
        'https://apidropship.resellerbrain.com/storage/app/public/uploads/p1.jpg',
        'https://cdn.test/b.jpg',
      ]);
    });

    test('description becomes text', () {
      expect(
        plainText(
          '<style>p{}</style><p>Strong &amp; light&nbsp;lamp</p>'
          '<ul><li>5W</li>\n<li>USB&#39;s</li></ul>A<br>B',
        ),
        "Strong & light lamp\n\n• 5W\n• USB's\n\nA\nB",
      );
      expect(plainText('5 < 6 and 7 > 2'), '5 < 6 and 7 > 2');
    });

    test('videos: main first, hidden ones left out', () {
      final videos = of(fakeProduct(1)).videos;
      expect(videos.map((v) => v.id), [2, 1]);
      expect(videos.first.isFile, isTrue);
      expect(of({'video_link': 'https://v.test/1'}).videos.length, 1);
    });

    test('leaderboard: places gained, new, and the days before', () {
      expect(
        LeaderboardRow.before({
          'start_date': '2026-03-01',
          'end_date': '2026-03-07',
        }),
        {'start_date': '2026-02-22', 'end_date': '2026-02-28'},
      );
      expect(LeaderboardRow.before(const {}), isNull);
      final rows = LeaderboardRow.build(
        [
          {'product_id': 1, 'rank': 1, 'total_clicks': 10, 'product': null},
          {'product_id': 2, 'rank': 2, 'total_clicks': 5},
        ],
        [
          {'product_id': 9, 'rank': 1},
          {'product_id': 8, 'rank': 2},
          {'product_id': 1, 'rank': 3},
        ],
      );
      expect(rows[0].moved, 2);
      expect(rows[1].isNew, isTrue);
      expect(rows[1].share, 0.5);
    });
  });

  productTest(
    'list: more while scrolling, back keeps the place',
    '/app/all-product-category',
    (tester, api) async {
      final list = Get.find<ProductListController>(tag: 'all');
      expect(list.products.length, 24);
      expect(api.count('GET products/category/wise'), 1);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2300));
      await settle(tester);
      expect(list.products.length, 30, reason: 'page 2, repeated ones once');
      expect(list.hasMore, isFalse);

      final place = list.scroll.offset;
      expect(place, greaterThan(500));
      list.open(list.products.first);
      await settle(tester);
      expect(root().path.value, '/app/productdetails/1');
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(list.scroll.offset, place);
      expect(api.count('GET products/category/wise'), 2);
    },
    size: const Size(360, 800),
  );

  productTest('search and category', '/app/all-product-category', (
    tester,
    api,
  ) async {
    await tester.enterText(find.byType(TextField), ' lamp ');
    await tester.pump(const Duration(milliseconds: 450));
    await settle(tester);
    expect(api.bodies['GET products/category/wise'], {
      'page': '1',
      'search': 'lamp',
    });
    await tester.tap(find.widgetWithText(ChoiceChip, 'Kitchen'));
    await settle(tester);
    expect(api.bodies['GET products/category/wise'], {
      'page': '1',
      'category_id': '7',
    });
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  productTest(
    'a late answer to an old search is dropped',
    '/app/all-product-category',
    (tester, api) async {
      final list = Get.find<ProductListController>(tag: 'all');
      final old = list.load();
      api.answers['GET products/category/wise'] = (200, productPage([3]));
      list.submit('lamp');
      await settle(tester);
      await old;
      expect(list.products.map((p) => p.id), [3]);
    },
  );

  productTest(
    'failed list can be tried again',
    '/app/all-product-category',
    (tester, api) async {
      expect(find.text('পণ্যের তালিকা আনা যায়নি।'), findsOneWidget);
      api.answers['GET products/category/wise'] = (200, productPage([1]));
      await tester.tap(find.text('আবার চেষ্টা করুন'));
      await settle(tester);
      expect(find.text('Desk Lamp 1'), findsOneWidget);
    },
    prepare: (api) => api.answers['GET products/category/wise'] = (500, {}),
  );

  productTest(
    'weekly list asks only for featured',
    '/app/weekly-top-products',
    (tester, api) async {
      expect(api.bodies['GET products/category/wise'], {
        'page': '1',
        'featured': '1',
      });
      expect(find.text('৩০ টি পণ্য'), findsOneWidget);
    },
  );

  productTest('categories open their products', '/app/items/category', (
    tester,
    api,
  ) async {
    await tester.tap(find.text('Cookers'));
    await settle(tester);
    expect(root().path.value, '/app/productlist/8');
    expect(api.bodies['GET products/category/wise'], {
      'page': '1',
      'category_id': '8',
    });
    root().open('/app/productlist/7');
    await settle(tester);
    expect(find.text('Kitchen'), findsOneWidget);
    expect(api.bodies['GET products/category/wise']['category_id'], '7');
  });

  productTest(
    'favourites: remove by its own id, add again',
    '/app/favproducts',
    (tester, api) async {
      final favourites = Get.find<FavouritesController>();
      expect(find.text('1 items'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove from favourites'));
      await settle(tester);
      expect(api.count('DELETE wishlists/delete/50'), 1);
      expect(find.textContaining('এখনো কোনো প্রিয় পণ্য নেই'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6)); // message closes
      await settle(tester);

      await favourites.toggle(Product.fromJson(fakeProduct(2)));
      expect(api.bodies['POST wishlists/add'], {'product_id': 2, 'user_id': 9});
      expect(favourites.items.single.id, 77);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      api.answers['DELETE wishlists/delete/77'] = (403, {'message': 'No'});
      await favourites.toggle(Product.fromJson(fakeProduct(2)));
      expect(favourites.has(2), isTrue);
      await settle(tester);
    },
  );

  productTest(
    'details: copy, save, share without the buying price',
    '/app/productdetails/1',
    (tester, api) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = '${(call.arguments as Map)['text']}';
          }
          return null;
        },
      );
      expect(api.bodies['GET products/details/1'], {'reseller_id': '9'});
      expect(find.text('৳450'), findsNWidgets(2));
      await tester.tap(find.text('বিবরণ কপি'));
      await settle(tester);
      expect(copied, 'Bright & light');
      await tester.tap(find.text('ছবি সেভ'));
      await settle(tester);
      expect(files.saved.length, 2);
      final controller = Get.find<ProductDetailsController>();
      await controller.share();
      expect(files.shared, 'Desk Lamp 1\n\nBright & light');
      expect(files.shared, isNot(contains('450')));

      await tester.tap(find.widgetWithText(ChoiceChip, 'Red'));
      await settle(tester);
      expect(controller.chosen, {'Color': 21});
      await tester.tap(find.widgetWithText(ChoiceChip, 'Blue (শেষ)'));
      expect(controller.chosen, {'Color': 21});

      await tester.pump(const Duration(seconds: 6)); // message closes

      await settle(tester);

      await tester.tap(find.text('Quick Order'));
      await settle(tester);
      expect(root().path.value, '/app/productdetails/1?quick=1');
      expect(openedUrls, isEmpty);
    },
  );

  productTest('details: captions and answers', '/app/productdetails/1', (
    tester,
    api,
  ) async {
    expect(api.count('GET social-media-text-contents/product/1'), 0);
    await tester.tap(find.text('সোশ্যাল কনটেন্ট'));
    await settle(tester);
    expect(find.text('Buy now!'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'WhatsApp'));
    await settle(tester);
    expect(find.text('Buy now!'), findsNothing);
    await tester.ensureVisible(find.text('প্রশ্নোত্তর'));
    await tester.tap(find.text('প্রশ্নোত্তর'));
    await settle(tester);
    await tester.tap(find.text('Is it original?'));
    await settle(tester);
    expect(find.text('Yes, 100%'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzz');
    await settle(tester);
    expect(find.text('Is it original?'), findsNothing);
  });

  productTest(
    'details: a product that is off can not be ordered',
    '/app/productdetails/1',
    (tester, api) async {
      await tester.tap(find.text('এখন পাওয়া যাচ্ছে না'));
      await settle(tester);
      expect(openedUrls, isEmpty);
      expect(find.textContaining('অর্ডার নেওয়া হচ্ছে না'), findsOneWidget);
    },
    prepare: (api) => api.answers['GET products/details/1'] = (
      200,
      FakeApi.data({...fakeProduct(1), 'is_orderable': false}),
    ),
  );

  productTest(
    'details: a deleted product',
    '/app/productdetails/1',
    (tester, api) async {
      expect(find.text('এই পণ্যটি আর নেই।'), findsOneWidget);
    },
    prepare: (api) => api.answers['GET products/details/1'] = (
      404,
      {'status': 'failed', 'message': 'Product not found'},
    ),
  );

  productTest('leaderboard: period, search', '/app/product-leaderboard', (
    tester,
    api,
  ) async {
    expect(find.text('Rice Cooker'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'All Time'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'All Time'));
    await settle(tester);
    expect(api.bodies['GET product-clicks/leaderboard'], {'limit': '10'});
    await tester.enterText(find.byType(TextField), 'zzz');
    await settle(tester);
    expect(find.text('No products in this list match.'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await settle(tester);
    expect(find.text('Rice Cooker'), findsOneWidget);
  });

  productTest(
    'what is inside a page does not share its scroll place',
    '/app/productdetails/1',
    (tester, api) async {
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -700),
      );
      await settle(tester);
      root().open('/app/product-leaderboard');
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);
      final positions = tester
          .stateList<ScrollableState>(find.byType(Scrollable))
          .map((state) => state.position);
      expect(
        positions.where((p) => p.axis == Axis.vertical && p.pixels > 100),
        hasLength(1),
      );
      expect(
        positions.where((p) => p.axis == Axis.horizontal && p.pixels != 0),
        isEmpty,
      );
      await tester.scrollUntilVisible(
        find.text('প্রশ্নোত্তর'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('প্রশ্নোত্তর'));
      await tester.tap(find.text('প্রশ্নোত্তর'));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Is it original?'), findsOneWidget);
    },
    size: const Size(360, 800),
  );
}
