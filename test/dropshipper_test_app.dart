import 'dart:async';
import 'dart:convert';
import 'dart:io' show pid;

import 'package:dropship_flutter_app/app/api_providers/api_manager.dart';
import 'package:dropship_flutter_app/app/modules/app_update/service/app_update_service.dart';
import 'package:dropship_flutter_app/app/modules/app_update/service/play_store_updater.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:dropship_flutter_app/app/services/outside_link_service.dart';
import 'package:dropship_flutter_app/app/services/session_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Shared by the dropshipper tests. Everyone here is invented and no request
/// leaves the test: every answer comes from [FakeApi].
/// The Play Store: [build] is what it offers, [opened] counts Google's screen.
class FakePlayStore extends PlayStoreUpdater {
  int? build;
  int opened = 0;
  PlayUpdateResult result = PlayUpdateResult.done;

  @override
  Future<int?> availableBuild() async => build;

  @override
  Future<PlayUpdateResult> update() async {
    opened++;
    return result;
  }

  @override
  Future<void> resume() async {}
}

final playStore = FakePlayStore();

class FakeApi {
  final calls = <String>[];
  final bodies = <String, dynamic>{};

  /// Every activity event that was sent: code, then its value or subject.
  final events = <String>[];

  /// 'METHOD path' → the answer for `page=2`
  final secondPage = <String, Map<String, dynamic>>{};

  /// 'METHOD path' → (status, body), on top of [defaults].
  final answers = <String, (int, Map<String, dynamic>)>{};

  static Map<String, dynamic> data(
    Object? value, [
    Map<String, dynamic> more = const {},
  ]) => {'status': 'success', 'message': 'ok', 'data': value, ...more};

  static final user = {
    'id': 9,
    'name': 'Rahim Test',
    'phone': '01700000009',
    'email': 'rahim@example.test',
    'user_type': 'dropshipper',
    'token': 'tok-9',
  };

  static Map<String, dynamic> campaign(
    int id, {
    String status = 'invited',
    String? answer,
  }) => {
    'id': id,
    'product_id': 100 + id,
    'name': 'Desk Lamp $id',
    'image': null,
    'your_price': 450,
    'selling_price': 900,
    'profit': {'outside_dhaka': 320, 'inside_dhaka': 380},
    'in_stock': true,
    'status': status,
    'answer': answer,
    'seen': false,
    'your_views': 3,
  };

  final defaults = <String, Map<String, dynamic>>{
    'POST auth/login': data({'token': 'tok-9', 'user': user}),
    'GET users/details/9': data(user),
    'GET users/getBalance/9': data({
      'balance': {'credit': 20000, 'debit': 7654.5, 'balance': 12345.5},
    }),
    'GET carts/active/9': data({'total_items': 2}),
    'GET notifications/user/9': data({
      'notifications': {
        'data': [
          {
            'id': 1,
            'title': 'New product for you',
            'subtitle': 'Desk Lamp',
            'type': 'product_campaign',
            'link': '/app/productdetails/101',
            'is_seen': false,
            'created_at': '2026-12-28T04:00:00Z',
          },
          {
            'id': 2,
            'title': 'Outside link',
            'subtitle': 'x',
            'type': 'general',
            'link': 'https://evil.test/a',
            'is_seen': true,
            'created_at': '2026-12-27T04:00:00Z',
          },
        ],
      },
      'summary': {'unread_count': 120},
    }),
    'GET me/campaign-products': data(
      [campaign(1), campaign(2, status: 'agreed'), campaign(3)],
      {
        'activity': {
          'days': 30,
          'active_days': 12,
          'products_seen': 45,
          'content_taken': 6,
          'orders': 0,
        },
      },
    ),
    'GET me/take-care': data({'case': null}),
    'GET orders/check-advance-requirement': data({'completed_orders_count': 2}),
    'GET notices/reseller': data({
      'data': [
        for (var i = 1; i <= 4; i++)
          {
            'id': i,
            'title': 'Notice $i',
            'message': 'Text $i',
            'priority': i == 1 ? 'urgent' : 'normal',
            'published_at': '2026-12-2${i}T04:00:00Z',
          },
      ],
    }),
    'GET product-clicks/leaderboard': data({
      'leaderboard': [
        {
          'rank': 1,
          'product_id': 101,
          'product': {'id': 101, 'name': 'Rice Cooker'},
          'total_clicks': 1234,
        },
      ],
    }),
    'GET seller-team/summary': data({
      'delivered_orders': 7,
      'seller_code': 'RS-TEST01',
      'verified': false,
      'orders_left': 3,
      'team_size': 4,
    }),
    'GET app-version/check': data({
      'update_type': 'none',
      'latest_build': null,
    }),
    'GET me/profile': data({
      ...user,
      'business_name': 'Rahim Shop',
      'address': null,
      'support_phone': null,
      'whatsapp_number': '01700000009',
      'show_support_on_invoice': false,
      'is_verified': 1,
      'banned': 0,
      'avatar': null,
      'created_at': '2026-11-02T04:00:00+00:00',
    }),
    'GET paymentmethods/get-payment-methods': data([
      {'id': 1, 'name': 'bKash', 'type': 'MFS', 'is_active': 1},
      {'id': 2, 'name': 'Bank', 'type': 'Bank', 'is_active': true},
      {'id': 3, 'name': 'Old Pay', 'type': 'MFS', 'is_active': 0},
    ]),
    'GET paymentmethods/get-user-bank-accounts/9': data([
      {
        'id': 5,
        'payment_method_id': 1,
        'payment_method': {'id': 1, 'name': 'bKash', 'type': 'MFS'},
        'type': 'MFS',
        'bank_name': 'bKash',
        'account_no': '01700000008',
        'is_active': true,
      },
      {'id': 6, 'payment_method_id': 1, 'account_no': 'x', 'is_active': false},
    ]),
  };

  late final client = MockClient((request) async {
    final path = request.url.path.split('/api/').last;
    final key = '${request.method} $path';
    calls.add(key);
    if (request.bodyBytes.isNotEmpty) {
      // A photo is no JSON: keep the parts as text.
      final parts = (request.headers['content-type'] ?? '').startsWith(
        'multipart',
      );
      bodies[key] = parts
          ? latin1.decode(request.bodyBytes)
          : jsonDecode(request.body);
      if (key == 'POST activity/events') {
        events.addAll([
          for (final event in (bodies[key] as Map)['events'] as List)
            '${event['e']} ${event['v'] ?? event['s'] ?? ''}'.trim(),
        ]);
      }
    }
    if (request.url.query.isNotEmpty) bodies[key] = request.url.queryParameters;
    final paged = request.url.queryParameters['page'] == '2'
        ? secondPage[key]
        : null;
    final (status, body) =
        answers[key] ??
        (200, paged ?? defaults[key] ?? data(<String, dynamic>{}));
    return http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json'},
    );
  });

  int count(String key) => calls.where((c) => c == key).length;
}

/// Website links that Android sends to the app
late StreamController<Uri> outsideLinks;

final openedUrls = <String>[];
var appClosed = false;

Future<void> setUpDevice() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (_) async => '.dart_tool/test_storage_$pid',
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/url_launcher'),
    (call) async {
      if (call.method == 'launch')
        openedUrls.add('${(call.arguments as Map)['url']}');
      return true;
    },
  );
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'SystemNavigator.pop') appClosed = true;
    return null;
  });
  PackageInfo.setMockInitialValues(
    appName: 'RB',
    packageName: 'rb',
    version: '1.0.3',
    buildNumber: '3',
    buildSignature: '',
  );
  await GetStorage.init();
}

/// Lets fake answers, real file writes and animations finish.
Future<void> settle(WidgetTester tester, [int rounds = 8]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 4)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Runs [body] with the app open at [route]. [session] is who is logged in.
void appTest(
  String name,
  Future<void> Function(WidgetTester tester, FakeApi api) body, {
  String route = Routes.LOGIN,
  Map<String, dynamic>? session,
  Map<String, dynamic> stored = const {},
  void Function(FakeApi api)? prepare,
  Size size = const Size(360, 7600),
  ThemeData? theme,
}) => testWidgets(name, (tester) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  openedUrls.clear();
  appClosed = false;
  final api = FakeApi();
  prepare?.call(api);
  await http.runWithClient(() async {
    await tester.runAsync(() async {
      await GetStorage().erase();
      for (final entry in stored.entries) {
        await GetStorage().write(entry.key, entry.value);
      }
    });
    final auth = Get.put(AuthService());
    if (session != null) auth.currentUser.value = AuthSession.fromJson(session);
    outsideLinks = StreamController<Uri>();
    Get.put(OutsideLinkService(links: outsideLinks.stream));
    Get.put(SessionService());
    playStore
      ..build = null
      ..opened = 0
      ..result = PlayUpdateResult.done;
    Get.put(AppUpdateService(playStore: playStore, platform: 'android'));
    APIManager.sessionExpiredHandler = auth.handleSessionExpired;
    APIManager.blockedAccountHandler = () =>
        auth.handleSessionExpired(blocked: true);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: theme,
        initialRoute: route,
        getPages: AppPages.routes,
      ),
    );
    await settle(tester);
    await body(tester, api);
    await tester.pump(const Duration(seconds: 6)); // messages close
    await settle(tester, 14);
    // Everything still waiting (activity events, messages) runs out.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 15));
  }, () => api.client);
  APIManager.sessionExpiredHandler = null;
  APIManager.blockedAccountHandler = null;
  Get.reset();
});
