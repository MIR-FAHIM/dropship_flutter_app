import 'dart:convert';

import 'package:dropship_flutter_app/app/modules/admin_panel/login_help_admin/controller/login_help_controller.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/login_help_admin/view/login_help_view.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> person(int id, String name, {String type = 'dropshipper', String? phone = '01700000001', String? messagedAt}) => {
  'user_id': id, 'name': name, 'phone': phone, 'email': 'p$id@example.test', 'user_type': type, 'is_active': id != 2, 'attempts': id,
  'last_failed_at': '2026-12-28T05:00:00+00:00', 'messaged_at': messagedAt, 'messaged_by': messagedAt == null ? null : 'Boss', 'password_reset_at': null,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <String>[];
  http.Response Function(http.Request)? answer;

  http.Response json(Object body, [int status = 200]) => http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

  final client = MockClient((request) async {
    calls.add('${request.method} ${request.url.path.split('/api/').last}?${request.url.query} ${request.body}');
    final custom = answer?.call(request);
    if (custom != null && custom.statusCode != 599) return custom;
    if (request.url.path.endsWith('/login-help')) {
      return json({'status': 'success', 'data': {'total': 3, 'not_messaged': 2, 'people': [
        person(1, 'Karim'), person(2, 'Rahim Store', type: 'vendor', phone: null), person(3, 'Salma', messagedAt: '2026-12-28T06:30:00+00:00'),
      ]}});
    }
    if (request.url.path.endsWith('/templates/render')) {
      final body = jsonDecode(request.body) as Map;
      return json({'status': 'success', 'data': {'text': '${body['body']}'.replaceAll('{name|ভাই}', 'Karim'), 'phone': '01700000001', 'name': 'Karim', 'audiences': [], 'missing': []}});
    }
    return json({'status': 'success', 'data': []});
  });

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'), (_) async => '.dart_tool/test_storage');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null); // clipboard
    calls.clear();
    answer = null;
    final auth = AuthService()..currentUser.value = AuthSession.fromJson({'token': 't', 'id': 9});
    Get.put<AuthService>(auth);
    Get.put(LoginHelpController.create());
  });
  tearDown(Get.reset);

  void screen(String name, Future<void> Function(WidgetTester) body) => testWidgets(name, (tester) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await http.runWithClient(() async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold(body: LoginHelpView())));
      await Get.find<LoginHelpController>().load();
      await tester.pumpAndSettle();
      await body(tester);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }, () => client);
  });

  test('times are shown in Bangladesh time', () {
    expect(dhakaTime(DateTime.parse('2026-12-28T18:05:00Z')), '29 Dec, 12:05 AM');
    expect(dhakaTime(null), '—');
  });

  screen('lists people, filters and searches', (tester) async {
    expect(find.text('3 people could not log in'), findsOneWidget);
    expect(find.text('Account not active'), findsOneWidget);
    expect(find.text('Password'), findsNWidgets(2)); // not for the vendor
    expect(find.text('No phone'), findsOneWidget);
    expect(find.textContaining('Messaged 28 Dec, 12:30 PM, Boss'), findsOneWidget);

    await tester.tap(find.text('Not messaged'));
    await tester.pumpAndSettle();
    expect(find.text('Salma'), findsNothing);
    await tester.enterText(find.byType(TextField), 'rahim');
    await tester.pumpAndSettle();
    expect(find.text('Karim'), findsNothing);
    expect(find.text('Rahim Store'), findsOneWidget);
  });

  screen('WhatsApp opens with the ready help message', (tester) async {
    await tester.tap(find.text('WhatsApp').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('আসসালামু আলাইকুম Karim!'), findsOneWidget);
    expect(find.textContaining('নিজে লিখুন'), findsNothing); // only the two messages
    expect(find.text('লগইন সাহায্য'), findsOneWidget);

    // The second message without a password can't be sent by mistake.
    await tester.tap(find.text('নতুন পাসওয়ার্ড'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ইমেইল: p1@example.test'), findsOneWidget);
    await tester.tap(find.text('কপি'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('মেসেজে আগে নতুন পাসওয়ার্ডটি লিখুন'), findsOneWidget);
    expect(calls.where((c) => c.contains('templates/use')), isEmpty);
  });

  screen('password reset checks the fields, asks first, then saves', (tester) async {
    await tester.tap(find.text('Password').first);
    await tester.pumpAndSettle();
    final save = find.text('নতুন পাসওয়ার্ড সেট করুন');
    final fields = find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField));

    await tester.enterText(fields.at(0), 'abcd');
    await tester.enterText(fields.at(1), 'abce');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('দুটি পাসওয়ার্ড মিলছে না।'), findsOneWidget);
    expect(calls.where((c) => c.contains('reset-password')), isEmpty);

    await tester.enterText(fields.at(0), 'abcde1');
    await tester.enterText(fields.at(1), 'abcde1');
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(find.text('না'));
    await tester.pumpAndSettle();
    expect(calls.where((c) => c.contains('reset-password')), isEmpty);

    answer = (r) => r.url.path.endsWith('reset-password')
        ? json({'status': 'failed', 'message': 'Validation failed', 'errors': {'password': ['Too weak']}}, 422) : http.Response('', 599);
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(find.text('হ্যাঁ, পরিবর্তন করুন'));
    await tester.pumpAndSettle();
    expect(find.text('Too weak'), findsOneWidget);

    answer = null;
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(find.text('হ্যাঁ, পরিবর্তন করুন'));
    await tester.pumpAndSettle();
    expect(calls.where((c) => c.startsWith('POST users/1/reset-password')), hasLength(2));

    // The new password message opens by itself, and the history never gets the password.
    expect(find.textContaining('পাসওয়ার্ড: abcde1'), findsOneWidget);
    await tester.ensureVisible(find.text('কপি'));
    await tester.tap(find.text('কপি'));
    await tester.pumpAndSettle();
    final saved = calls.singleWhere((c) => c.contains('templates/use'));
    expect(saved, contains('পাসওয়ার্ড: ••••'));
    expect(saved, isNot(contains('abcde1')));
  });

  screen('a product manager sees why the list is empty', (tester) async {
    final help = Get.find<LoginHelpController>()..people.clear();
    answer = (_) => json({'message': 'Forbidden'}, 403);
    await help.load();
    await tester.pumpAndSettle();
    expect(find.text('Only full admins can use Login Help.'), findsOneWidget);
  });
}
