import 'dart:convert';

import 'package:dropship_flutter_app/app/modules/admin_panel/dropshipper_admin/controller/dropshipper_admin_controller.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/dropshipper_admin/model/welcome_message.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/dropshipper_admin/view/dropshipper_admin_view.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Fake people only: 1 active, 2 banned by an admin, 3 new; 23 is new on page 2.
Map<String, dynamic> person(int id) => {
  'id': id,
  'name': 'Person $id',
  'business_name': 'Shop $id',
  'phone': '0170000${'$id'.padLeft(4, '0')}',
  'banned': id == 2 || id == 3 || id == 23 ? 1 : 0,
  // Long values: the card must fit them on a 320 px phone.
  'email': 'a.very.long.email.address.of.person.$id@example.test',
  'balance': {
    'net_balance': 1234567,
    'available_balance': 1230000,
    'pending_reserved': 4567,
  },
  'awaiting_approval': id == 3 || id == 23,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <String>[];
  String? copied;
  var refuse = false;

  http.Response json(Object body, [int status = 200]) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json'},
  );

  final client = MockClient((request) async {
    final path = request.url.path.split('/api/').last;
    calls.add('${request.method} $path ${request.body}');
    if (path == 'users/dropshippers') {
      final page = int.parse(request.url.queryParameters['page']!);
      return json({
        'status': 'success',
        'data': {
          'data': [
            for (final id in page == 1 ? [1, 2, 3] : [21, 22, 23]) person(id),
          ],
          'current_page': page,
          'last_page': 5,
          'per_page': 3,
          'total': 15,
        },
      });
    }
    if (path == 'reports/today-tasks') {
      return json({
        'status': 'success',
        'data': {
          'tasks': [
            {'key': 'orders', 'count': 9},
            {'key': 'new_dropshippers', 'count': 2},
          ],
        },
      });
    }
    if (path.startsWith('users/unban/')) {
      if (refuse) {
        return json({
          'status': 'failed',
          'message': 'This account was closed',
        }, 422);
      }
      final id = int.parse(path.split('/').last);
      return json({
        'status': 'success',
        'data': {...person(id), 'banned': 0, 'awaiting_approval': false},
      });
    }
    return json({'status': 'success', 'data': []});
  });

  setUp(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '.dart_tool/test_storage',
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    calls.clear();
    copied = null;
    refuse = false;
    Get.put<AuthService>(
      AuthService()
        ..currentUser.value = AuthSession.fromJson({'token': 't', 'id': 9}),
    );
  });
  tearDown(Get.reset);

  void screen(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        tester.view.physicalSize = const Size(320, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await http.runWithClient(() async {
          Get.put(DropshipperAdminController.create());
          await tester.pumpWidget(
            const GetMaterialApp(home: DropshipperAdminView()),
          );
          await tester.pumpAndSettle();
          await body(tester);
          await tester.pumpAndSettle(const Duration(seconds: 5));
        }, () => client);
      });

  final inDialog = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.text('Activate'),
  );
  Iterable<String> unbans() => calls.where((c) => c.contains('users/unban/'));

  Future<void> openNew(WidgetTester tester) async {
    await tester.tap(find.text('New').first);
    await tester.pumpAndSettle();
  }

  screen('New shows every waiting account, also from older pages', (t) async {
    await openNew(t);
    expect(find.text('Shop 3'), findsOneWidget);
    expect(find.text('Shop 23'), findsOneWidget);
    expect(find.text('Shop 2'), findsNothing); // banned by an admin, not new
    // Both are found on page 2, so pages 3 to 5 are not read.
    expect(calls.where((c) => c.contains('users/dropshippers')), hasLength(2));
    final c = Get.find<DropshipperAdminController>();
    expect(c.countForFilter(DropshipperAdminFilter.banned), 1);
  });

  screen('activates after a yes and opens the welcome message', (t) async {
    await openNew(t);
    await t.tap(find.text('Activate').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(unbans(), isEmpty);

    await t.tap(find.text('Activate').first);
    await t.pumpAndSettle();
    await t.tap(inDialog);
    await t.pumpAndSettle();
    expect(unbans(), hasLength(1));
    expect(find.text('✅ অ্যাকাউন্ট Active হয়েছে'), findsOneWidget);
    expect(find.textContaining('Person 3 · 01700000003'), findsOneWidget);
    expect(calls.where((c) => c.contains('templates/use')), isEmpty);

    await t.tap(find.text('কপি'));
    await t.pump(const Duration(seconds: 1));
    expect(copied, welcomeMessage.body);
    final use = calls.singleWhere((c) => c.contains('templates/use'));
    expect(use, contains('"target_type":"user"'));
    expect(use, contains('"target_id":3'));
    await t.pumpAndSettle(const Duration(seconds: 5));
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();

    expect(find.text('Shop 3'), findsNothing); // no longer waiting
    final c = Get.find<DropshipperAdminController>();
    expect(c.countForFilter(DropshipperAdminFilter.waiting), 1);
  });

  screen('a refused activation shows why and no message', (t) async {
    refuse = true;
    await openNew(t);
    await t.tap(find.text('Activate').first);
    await t.pumpAndSettle();
    await t.tap(inDialog);
    await t.pump(const Duration(seconds: 1));
    expect(find.text('This account was closed'), findsOneWidget);
    expect(find.text('কপি'), findsNothing);
    expect(find.text('Shop 3'), findsOneWidget);
  });

  screen('activating from the profile, and sending it again later', (t) async {
    await openNew(t);
    await t.tap(find.text('Shop 3'));
    await t.pumpAndSettle();
    expect(find.text('New account, waiting for activation'), findsOneWidget);
    expect(find.text('Welcome message'), findsNothing);
    await t.tap(find.text('Activate').last);
    await t.pumpAndSettle();
    await t.tap(inDialog);
    await t.pumpAndSettle();
    expect(find.text('Dropshipper Profile'), findsNothing);
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();

    await t.tap(find.text('All').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Shop 1'));
    await t.pumpAndSettle();
    await t.tap(find.text('Welcome message'));
    await t.pumpAndSettle();
    expect(find.text('Welcome মেসেজ'), findsOneWidget);
    expect(find.textContaining('https://youtu.be/sfCFK8KUT0c'), findsOneWidget);
    await t.tap(find.byTooltip('Close'));
  });
}
