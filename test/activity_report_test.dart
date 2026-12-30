import 'dart:convert';

import 'package:dropship_flutter_app/app/modules/admin_panel/activity_report_admin/binding/activity_report_binding.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/activity_report_admin/controller/activity_report_controller.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/activity_report_admin/model/activity_report.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/activity_report_admin/model/activity_text.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/activity_report_admin/view/activity_report_view.dart';
import 'package:dropship_flutter_app/app/modules/admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show dateParam, dhakaToday;
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// All people and numbers are invented; no request leaves the test.
Map<String, dynamic> line(
  String key,
  String section,
  int events, {
  int points = 0,
  String type = 'dropshipper',
}) => {
  'key': key,
  'section': section,
  'events': events,
  'users': events == 0 ? 0 : 1,
  'by_type': events == 0
      ? <Object>[]
      : {
          type: {'events': events, 'users': 1},
          if (events > 5) 'marketer': {'events': 1, 'users': 1},
        },
  'points_each': points,
  'daily_limit': 3,
  'points': events * points,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const bn = ActivityText(bangla: true);
  const en = ActivityText(bangla: false);
  final today = dhakaToday();
  String day(int back) => dateParam(shiftPeriod(today, 'day', -back));

  Map<String, dynamic> report(String period, String date, int orders) => {
    'period': period,
    'from': '${date}T00:00:00+06:00',
    'period_end': '${date}T23:59:59+06:00',
    'points': orders * 5,
    'lines': [
      line('logins', 'access', 8, points: 1),
      line('login_wrong_password', 'access', 4),
      line('orders_placed', 'orders', orders, points: 5),
      line('cart_adds', 'orders', 0, points: 2),
      line('a_new_line', 'money', 2),
    ],
  };

  ActivityReport read(String date, int orders) =>
      ActivityReport.fromJson(report('day', date, orders));

  test('compares fairly: a day that still runs is never called worse', () {
    List<String> texts(int now, int before, {required bool running}) => [
      for (final (_, text) in activitySummary(
        read(day(0), now),
        read(day(1), before),
        en,
        running: running,
      ))
        text,
    ];
    expect(texts(4, 20, running: true), [
      '20 points so far, the day before had 100 in full',
    ]);
    expect(texts(30, 20, running: true), [
      '150 points so far, the day before had 100 in full. Already ahead!',
      'Went up: Order: 20 → 30',
    ]);
    expect(texts(10, 20, running: false), [
      '50 points, 50% less than the day before',
      'Went down: Order: 20 → 10',
    ]);
    // Too few to talk about percent.
    expect(texts(3, 0, running: false), ['15 points, the day before had 0']);
  });

  test('numbers and times', () {
    expect(bn.number(1234567), '১২,৩৪,৫৬৭');
    expect(en.number(1234567), '1,234,567');
    expect(en.time(DateTime.parse('2026-12-29T18:05:00Z')), '30 Dec, 12:05 AM');
  });

  final calls = <String>[];
  String? copied;
  var refuseSave = false;
  var fail = false;

  http.Response json(Object body, [int status = 200]) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json'},
  );
  http.Response ok(Object data) => json({'status': 'success', 'data': data});

  final client = MockClient((r) async {
    final path = r.url.path.split('/api/').last;
    final q = r.url.queryParameters;
    calls.add('${r.method} $path ${r.url.query} ${r.body}'.trim());
    if (fail) return json({'status': 'failed', 'message': 'Server busy'}, 500);
    if (r.method == 'PUT') {
      return refuseSave
          ? json({'status': 'failed', 'message': 'Admins only'}, 403)
          : ok({'orders_placed': 6});
    }
    if (path == 'reports/activity') {
      return ok(report(q['period']!, q['date']!, q['date'] == day(0) ? 12 : 6));
    }
    if (path == 'reports/activity/points') {
      return ok({
        'today': day(0),
        'from': q['from'],
        'visits_since': day(3),
        'days': [
          for (var i = 29; i >= 0; i--)
            {
              'day': day(i),
              'points': i == 0 ? 60 : 100 + i,
              'people': 4,
              'orders': 12,
              'registrations': 1,
              'activities': {'orders_placed': 60, 'logins': 8},
            },
        ],
        'table': [
          for (final (key, section, points) in [
            ('logins', 'access', 1),
            ('orders_placed', 'orders', 5),
          ])
            {
              'key': key,
              'section': section,
              'points': points,
              'default': points,
              'daily_limit': key == 'logins' ? 3 : null,
              'editable': true,
            },
        ],
      });
    }
    if (path.endsWith('/users')) {
      return ok({
        'truncated': false,
        'rows': [
          if (q['user_type'] != 'marketer')
            {
              'user_id': 5,
              'name': 'Karim with a rather long name for a small phone',
              'phone': '01700000005',
              'email': 'karim.with.a.long.address@example.test',
              'user_type': 'dropshipper',
              'times': 7,
              'last_at': '${day(0)}T10:05:00+06:00',
              'detail': 'Desk Lamp',
            },
          {
            'user_id': null,
            'name': null,
            'phone': null,
            'email': null,
            'user_type': 'guest',
            'times': 1,
            'last_at': null,
            'detail': 'someone@example.test',
          },
        ],
      });
    }
    return ok(<Object>[]);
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
    refuseSave = false;
    fail = false;
    Get.put<AuthService>(
      AuthService()
        ..currentUser.value = AuthSession.fromJson({'token': 't', 'id': 9}),
    );
    ActivityReportBinding().dependencies();
  });
  tearDown(Get.reset);

  ActivityReportController c() => Get.find<ActivityReportController>();

  void screen(
    String name,
    Future<void> Function(WidgetTester) body, {
    bool broken = false,
  }) => testWidgets(name, (tester) async {
    tester.view.physicalSize = const Size(320, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    fail = broken;
    await http.runWithClient(() async {
      await tester.pumpWidget(
        const GetMaterialApp(home: Scaffold(body: ActivityReportView())),
      );
      await tester.pumpAndSettle();
      await body(tester);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }, () => client);
  });

  screen('today in Bangla, then English, with the zero lines', (t) async {
    expect(find.text('এক নজরে'), findsOneWidget);
    expect(find.text('নজর দিন'), findsOneWidget);
    // In "Needs a look" and in its own section.
    expect(find.textContaining('ভুল পাসওয়ার্ডের'), findsNWidgets(2));
    expect(find.textContaining('কার্টে'), findsOneWidget); // the visitors note
    expect(find.text('a new line: ২'), findsOneWidget);

    await t.tap(find.text('English'));
    await t.pumpAndSettle();
    expect(find.textContaining('placed 12 orders'), findsOneWidget);
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    expect(find.textContaining('added 0 products to cart'), findsOneWidget);

    await t.tap(find.text('Copy'));
    await t.pump(const Duration(seconds: 1));
    expect(copied, contains('Products, carts & orders:\n- 1 dropshipper and'));
  });

  screen('moves between days, weeks and months', (t) async {
    c().bangla.value = false;
    await t.pumpAndSettle();
    expect(c().canGoNext, isFalse);
    calls.clear();
    await t.tap(find.byTooltip('Previous'));
    await t.pumpAndSettle();
    expect(calls, [
      'GET reports/activity period=day&date=${day(1)}',
      'GET reports/activity period=day&date=${day(2)}',
    ]);
    await t.tap(find.byTooltip('Next'));
    await t.pumpAndSettle();
    expect(c().dateText, day(0));

    calls.clear();
    await t.tap(find.text('Week'));
    await t.pumpAndSettle();
    expect(calls.first, 'GET reports/activity period=week&date=${day(0)}');

    // The first bar is 29 days ago.
    final bars = find.byKey(const ValueKey('activity-bars'));
    await t.tapAt(t.getTopLeft(bars) + const Offset(3, 60));
    await t.pumpAndSettle();
    expect((c().period.value, c().dateText), ('day', day(29)));

    await t.tap(find.text('List of days'));
    await t.pumpAndSettle();
    await t.tap(find.text(en.longDay(shiftPeriod(today, 'day', -1))));
    await t.pumpAndSettle();
    expect(c().dateText, day(1));
  });

  screen('shows who did it, with call and WhatsApp', (t) async {
    c().bangla.value = false;
    await t.pumpAndSettle();
    await t.tap(find.textContaining('placed 12 orders'));
    await t.pumpAndSettle();
    expect(find.textContaining('Karim with'), findsOneWidget);
    expect(find.text('someone@example.test'), findsOneWidget);
    // Only for the person who has an account and a phone number.
    expect(find.byTooltip('Call'), findsOneWidget);
    expect(find.byTooltip('WhatsApp'), findsOneWidget);

    final chip = find.widgetWithText(ChoiceChip, 'marketers');
    await t.ensureVisible(chip);
    await t.pumpAndSettle();
    await t.tap(chip);
    await t.pumpAndSettle();
    expect(find.textContaining('Karim with'), findsNothing);
    expect(calls.last, contains('user_type=marketer'));
    await t.tap(find.byTooltip('Close'));
  });

  screen('points are saved only after a change', (t) async {
    c().bangla.value = false;
    await t.pumpAndSettle();
    await t.tap(find.text('Set points'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(calls.where((c) => c.startsWith('PUT')), isEmpty);

    await t.tap(find.byTooltip('More: Order'));
    await t.pumpAndSettle();
    refuseSave = true;
    await t.tap(find.text('Save'));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Admins only'), findsOneWidget);
    expect(find.text('Points for each activity'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 5));

    refuseSave = false;
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(find.text('Points for each activity'), findsNothing);
    expect(
      calls.lastWhere((c) => c.startsWith('PUT')),
      'PUT reports/activity/points  {"points":{"logins":1,"orders_placed":6}}',
    );
  });

  screen('says what went wrong and tries again', broken: true, (t) async {
    expect(find.textContaining('Server busy'), findsNWidgets(2));
    fail = false;
    await t.tap(find.text('আবার চেষ্টা করুন').last);
    await t.pumpAndSettle();
    expect(find.textContaining('Server busy'), findsOneWidget);
    expect(find.text('এক নজরে'), findsOneWidget);
  });
}
