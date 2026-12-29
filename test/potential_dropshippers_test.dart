import 'dart:convert';

import 'package:dropship_flutter_app/app/modules/admin_panel/potential_dropshippers_admin/binding/potential_dropshippers_binding.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/potential_dropshippers_admin/controller/potential_dropshippers_controller.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/potential_dropshippers_admin/model/potential_person.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/potential_dropshippers_admin/model/potential_text.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/potential_dropshippers_admin/view/potential_dropshippers_view.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// All people and products here are invented; no request leaves the test.
Map<String, dynamic> person(int id, String name, [Map<String, dynamic> more = const {}]) => {
  'id': id, 'name': name, 'phone': '0170000000$id', 'joined_at': '2026-11-02T04:00:00+00:00', 'score': 55, 'level': 'hot',
  'stage': 'new', 'track': null, 'marketing_invited_at': null, 'hire': null, 'added': false, 'group': 'never_ordered',
  'reasons': [{'key': 'opens', 'points': 15, 'value': 18}], 'last_open_at': '2026-12-28T19:00:00+00:00',
  'products': [
    {'id': 11, 'name': 'Desk Lamp', 'sku': 'p11v1', 'opens': 9, 'is_orderable': true},
    {'id': 12, 'name': 'Old Fan', 'sku': 'p12v1', 'opens': 4, 'is_orderable': false},
    {'id': 13, 'name': 'Mini Blender', 'sku': 'p13v1', 'opens': 2, 'is_orderable': true},
  ],
  'recommended': <Map>[], 'orders': 0, 'orders_completed': 0, 'last_order_at': null, 'status': 'new', 'note': null,
  'follow_up_on': null, 'due': false, 'contacted_at': null, 'updated_by': null, ...more,
};

final karim = person(1, 'Karim', {'recommended': [{'product_id': 13, 'status': 'stopped', 'answer': 'no', 'name': 'Mini Blender'}]});
final salma = person(2, 'Salma', {
  'stage': 'agreed', 'track': 'campaign', 'group': 'said_yes', 'level': 'warm', 'status': 'follow_up', 'follow_up_on': '2026-12-28', 'due': true,
  'recommended': [{'product_id': 11, 'status': 'agreed', 'answer': 'help', 'name': 'Desk Lamp'}], 'note': 'Call after lunch',
});
final rahim = person(3, 'Rahim', {'status': 'hidden'});
final mitu = person(4, 'Mitu', {'stage': 'invited', 'track': 'marketing', 'status': 'contacted', 'phone': null, 'marketing_invited_at': '2026-12-20T19:00:00+00:00'});

const rules = {
  'days': 14, 'hot': 50, 'warm': 30, 'rest_days': 60, 'answered': 25, 'quick_order': 25, 'material': 15, 'setup': 10, 'ordered_before': 10,
  'days_back': [{'from': 3, 'points': 20}, {'from': 2, 'points': 10}],
  'opens': [{'from': 30, 'points': 20}, {'from': 15, 'points': 15}, {'from': 5, 'points': 10}],
};

PotentialPerson read(Map<String, dynamic> more) => PotentialPerson.fromJson(person(9, 'Test', more));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <String>[];
  late List<Map<String, dynamic>> list;
  http.Response? Function(http.Request)? answer;

  http.Response json(Object body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
  http.Response ok(Object? data) => json({'status': 'success', 'data': data});

  final client = MockClient((r) async {
    final path = r.url.path.split('/api/').last;
    calls.add('${r.method} $path ${r.url.query} ${r.body}'.replaceAll(RegExp(' +'), ' ').trim());
    final custom = answer?.call(r);
    if (custom != null) return custom;
    return switch (path) {
      'potential-dropshippers' => ok({'rules': rules, 'people': list}),
      'potential-dropshippers/search' => ok([{'id': 1, 'name': 'Karim', 'phone': '01700000001'}, {'id': 7, 'name': 'Karima', 'phone': null}]),
      'products/list' => ok({'data': [{'id': 21, 'name': 'Rice Cooker', 'sku': 'p21v1', 'is_orderable': true}]}),
      // Somebody else is first in this campaign.
      _ when path.endsWith('/campaign-dropshippers') => json({'status': 'success', 'data': {'dropshippers': [{'id': 70, 'user_id': 5}, {'id': 71, 'user_id': 1}]}}, 201),
      _ => ok(<String, dynamic>{}),
    };
  });

  List<String> writes() => calls.where((c) => !c.startsWith('GET') && !c.contains('templates/')).toList();

  setUp(() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => '.dart_tool/test_storage');
    messenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/url_launcher'), (_) async => true); // WhatsApp "opened"
    calls.clear();
    answer = null;
    list = [salma, karim, rahim, mitu];
    Get.put<AuthService>(AuthService()..currentUser.value = AuthSession.fromJson({'token': 't', 'id': 9}));
    PotentialDropshippersBinding().dependencies();
  });
  tearDown(Get.reset);

  void screen(String name, Future<void> Function(WidgetTester) body) => testWidgets(name, (tester) async {
    tester.view.physicalSize = const Size(360, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await http.runWithClient(() async {
      await tester.pumpWidget(const GetMaterialApp(home: Scaffold(body: PotentialDropshippersView())));
      await tester.pumpAndSettle();
      await body(tester);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }, () => client);
  });

  Finder inCard(String name, String text) => find.descendant(of: find.byKey(ValueKey(list.firstWhere((p) => p['name'] == name)['id'] as int)), matching: find.text(text));

  group('model', () {
    test('reads a person, also with missing values', () {
      final p = PotentialPerson.fromJson(salma);
      expect((p.score, p.due, p.note, p.recommended.single.answer), (55, true, 'Call after lunch', 'help'));
      expect(p.followUpOn, DateTime(2026, 12, 28));
      expect(p.products.map((x) => x.isOrderable), [true, false, true]);

      final empty = PotentialPerson.fromJson({'id': 5});
      expect((empty.displayName, empty.hire, empty.reasons.length, empty.track), ('#5', null, 0, ''));
    });

    test('rules come from the server, low step first', () {
      final r = PotentialRules.fromJson(rules);
      expect(r.points, contains(('Times they opened products', '5+ = 10, 15+ = 15, 30+ = 20')));
      expect((r.days, r.hot, r.warm, r.restDays), (14, 50, 30, 60));
    });
  });

  test('next step follows the step, the track and the answer', () {
    expect(nextStep(read({'stage': 'running'})), 'Follow the results');
    expect(nextStep(read({'stage': 'agreed', 'track': 'marketing'})), 'Give the request to an expert');
    expect(nextStep(read({'stage': 'agreed', 'track': 'campaign'})), 'Help them start the ad');
    expect(nextStep(PotentialPerson.fromJson(salma)), startsWith('Needs help'));
    expect(nextStep(read({'stage': 'invited', 'track': 'campaign'})), 'Ask for their answer on WhatsApp');
    for (final group in potentialGroups.keys) {
      expect(nextStep(read({'group': group})), isNotEmpty, reason: group);
    }
    expect(stageText(read({'stage': 'invited', 'track': 'marketing'})), 'Professional marketing: Invited');
    expect(stageText(read({})), 'To invite');
  });

  test('reasons in words', () {
    String reason(String key, Object value) => reasonText(PotentialReason.fromJson({'key': key, 'points': 1, 'value': value}));
    expect(reason('answered', 'run'), 'Said: Will run ads');
    expect(reason('quick_order', 1), 'Opened Quick Order 1 time, no order');
    expect(reason('opens', 18), 'Opened products 18 times');
    expect(reason('something_new', 1), 'something_new');
  });

  test('filters', () {
    final people = [for (final p in [salma, karim, rahim, mitu]) PotentialPerson.fromJson(p)];
    List<String> names(PotentialFilter f, [String search = '']) => [for (final p in people) if (f.matches(p, search)) p.name];

    expect(names(const PotentialFilter()), ['Salma', 'Karim', 'Mitu']); // hidden people are put away
    expect(names(const PotentialFilter(status: 'hidden')), ['Rahim']);
    expect(names(const PotentialFilter(stage: 'agreed')), ['Salma']);
    expect(names(const PotentialFilter(level: 'hot')), ['Karim', 'Mitu']);
    expect(names(const PotentialFilter(track: 'marketing')), ['Mitu']);
    expect(names(const PotentialFilter(group: 'never_ordered', level: 'hot', stage: 'new')), ['Karim']);
    expect(names(const PotentialFilter(), ' KAR '), ['Karim']);
    expect(names(const PotentialFilter(), '01700000002'), ['Salma']);
    expect(names(const PotentialFilter(stage: 'new'), 'salma'), isEmpty);
  });

  screen('shows the people, the steps and the rules', (tester) async {
    expect(find.text('3 people · 2 hot · 1 warm · 1 to follow up now'), findsOneWidget);
    expect(find.text('Rahim'), findsNothing);
    expect(inCard('Salma', 'Follow up now (28 Dec)'), findsOneWidget);
    expect(inCard('Mitu', 'Invited 21 Dec'), findsOneWidget); // 1 AM in Bangladesh
    expect(tester.widget<FilledButton>(find.ancestor(of: find.text('No phone'), matching: find.bySubtype<FilledButton>())).onPressed, isNull);

    await tester.tap(find.text('How the points are counted'));
    await tester.pumpAndSettle();
    expect(find.text('2+ = 10, 3+ = 20'), findsOneWidget);
    expect(find.textContaining('50 or more is Hot, 30 to 49 is Warm'), findsOneWidget);

    await tester.tap(find.text('3. Ready to start'));
    await tester.pumpAndSettle();
    expect(find.text('Karim'), findsNothing);
    expect(find.text('1 found'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Karim'), findsOneWidget);
  });

  screen('campaign: sends to one person only, then sets Contacted', (tester) async {
    await tester.tap(inCard('Karim', 'Campaign'));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    Finder product(String name) => find.descendant(of: sheet, matching: find.text(name));
    expect(find.textContaining('Already in this campaign'), findsOneWidget);
    expect(find.textContaining('Cannot be ordered now'), findsOneWidget);

    // Blocked products can't be picked, so nothing is sent.
    await tester.tap(product('Old Fan'));
    await tester.tap(product('Mini Blender'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send invitation'));
    await tester.pumpAndSettle();
    expect(writes(), isEmpty);

    // A pick is dropped when a search takes it off the screen.
    await tester.tap(product('Desk Lamp'));
    await tester.enterText(find.descendant(of: sheet, matching: find.byType(TextField)), 'rice');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send invitation'));
    expect(writes(), isEmpty);

    await tester.tap(product('Rice Cooker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send invitation'));
    await tester.pumpAndSettle();
    expect(writes(), [
      'POST products/21/campaign-dropshippers {"user_ids":[1]}',
      'POST products/21/campaign/send {"ids":[71]}',
      'PATCH potential-dropshippers/1 {"status":"contacted"}',
    ]);
    expect(find.text('Karim was invited'), findsOneWidget);
    expect(sheet, findsNothing);
  });

  screen('campaign: without the row id nothing is sent to the campaign', (tester) async {
    answer = (r) => r.url.path.endsWith('/campaign-dropshippers') ? ok({'dropshippers': [{'id': 70, 'user_id': 5}]}) : null;
    final page = Get.find<PotentialDropshippersController>();
    final result = await page.inviteToCampaign(page.people.firstWhere((p) => p.id == 1), page.people.first.products.first);
    expect(result.warning, contains('was not sent'));
    expect(calls.where((c) => c.contains('campaign/send')), isEmpty);

    // Refused at the first step: nothing else happens.
    calls.clear();
    answer = (r) => r.url.path.endsWith('/campaign-dropshippers') ? json({'status': 'failed', 'message': 'Product not found'}, 404) : null;
    final refused = await page.inviteToCampaign(page.people.first, page.people.first.products.first);
    expect(refused.error, 'Product not found');
    expect(writes(), hasLength(1));
  });

  screen('pro marketing: warns about an earlier invitation and shows a server error', (tester) async {
    await tester.tap(inCard('Mitu', 'Pro marketing'));
    await tester.pumpAndSettle();
    expect(find.text('Already invited on 21 Dec. This sends it again.'), findsOneWidget);
    expect(find.textContaining('Mitu, আপনার প্রোডাক্টের'), findsOneWidget);
    final field = find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField));
    final send = find.text('Send invitation');

    // The server counts every Bangla sign: 300 × "কি" is 600.
    await tester.enterText(field, 'কি' * 300);
    await tester.pumpAndSettle();
    expect(find.text('600/500'), findsOneWidget);
    await tester.tap(send);
    await tester.enterText(field, '  ');
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(writes(), isEmpty);

    answer = (r) => r.url.path.endsWith('invite-marketing') ? json({'message': 'Too Many Attempts.'}, 429) : null;
    await tester.enterText(field, 'Hello');
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('Too Many Attempts.'), findsOneWidget);

    answer = null;
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(writes().last, 'POST potential-dropshippers/4/invite-marketing {"message":"Hello"}');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Mitu was invited'), findsOneWidget);
  });

  screen('WhatsApp: only a new person becomes Contacted', (tester) async {
    for (final name in ['Salma', 'Karim']) {
      await tester.tap(inCard(name, 'WhatsApp'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('WhatsApp-এ খুলুন'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
    }
    expect(writes(), ['PATCH potential-dropshippers/1 {"status":"contacted"}']);
  });

  screen('status, follow-up date and note', (tester) async {
    await tester.tap(inCard('Karim', 'New'));
    await tester.pumpAndSettle();
    expect(find.text('Ordered'), findsNothing); // worked out by the server
    await tester.tap(find.text('Follow up').last);
    await tester.pumpAndSettle();
    expect(writes().last, 'PATCH potential-dropshippers/1 {"status":"follow_up"}');

    await tester.tap(find.byTooltip('Remove the date'));
    await tester.pumpAndSettle();
    expect(writes().last, 'PATCH potential-dropshippers/2 {"follow_up_on":null}');
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(writes().last, 'PATCH potential-dropshippers/2 {"follow_up_on":"2026-12-28"}');
    await tester.pumpAndSettle(const Duration(seconds: 5)); // the "Saved" bar goes away

    await tester.tap(find.text('Call after lunch'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), '');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();
    expect(writes().last, 'PATCH potential-dropshippers/2 {"note":""}');
  });

  screen('add a dropshipper who is not on the list', (tester) async {
    await tester.tap(find.text('Add dropshipper'));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), 'karim');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(calls.last, 'GET potential-dropshippers/search search=karim');
    expect(find.text('On the list'), findsOneWidget); // Karim
    list = [...list, person(7, 'Karima', {'added': true})];
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(writes(), ['PATCH potential-dropshippers/7 {"added":true}']);
    expect(find.text('On the list'), findsNWidgets(2));
  });

  screen('error, try again, empty', (tester) async {
    final page = Get.find<PotentialDropshippersController>();
    answer = (_) => json({'status': 'failed', 'message': 'Unauthorized: Admin access required'}, 403);
    await page.load();
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not refresh: Unauthorized'), findsOneWidget); // the old list stays
    expect(find.text('Karim'), findsOneWidget);

    page.people.clear();
    await tester.pumpAndSettle();
    expect(find.text('Unauthorized: Admin access required'), findsOneWidget);
    answer = null;
    list = [];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Nobody has enough points right now.'), findsOneWidget);
  });
}
