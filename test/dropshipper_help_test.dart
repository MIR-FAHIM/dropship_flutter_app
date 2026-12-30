import 'package:dropship_flutter_app/app/modules/dropshipper_panel/help_dropshipper/controller/learning_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/help_dropshipper/controller/notifications_controller.dart';
import 'package:dropship_flutter_app/app/modules/dropshipper_panel/take_care_dropshipper/model/take_care_questions.dart';
import 'package:dropship_flutter_app/app/modules/root/controller/root_dropshipper_controller.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'dropshipper_test_app.dart';
import 'help_fakes.dart';

const _bell = 'GET notifications/user/9';
const _tickets = 'GET support-tickets/user/9';
const _addTicket = 'POST support-tickets/add';
const _care = 'GET me/take-care';
const _form = 'POST me/take-care/form';
const _tasks = 'POST me/take-care/tasks';

void main() {
  setUpAll(setUpDevice);

  RootDropshipperController root() => Get.find();

  void helpTest(
    String name,
    String path,
    Future<void> Function(WidgetTester, FakeApi) body, {
    void Function(FakeApi)? prepare,
    Map<String, dynamic> stored = const {},
    Size size = const Size(360, 3000),
  }) => appTest(
    name,
    (tester, api) async {
      root().open(path);
      await settle(tester);
      await body(tester, api);
    },
    route: Routes.ROOT_DROPSHIPPER,
    session: FakeApi.user,
    stored: stored,
    size: size,
    prepare: (api) {
      addHelpAnswers(api);
      prepare?.call(api);
    },
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pump();
    await tester.tap(finder.first);
    await settle(tester);
  }

  /// Everything the panel reported so far.
  Future<List<String>> events(WidgetTester tester, FakeApi api) async {
    root().tracker.flush();
    await settle(tester);
    final body = api.bodies['POST activity/events'] as Map?;
    return [
      for (final event in body?['events'] as List? ?? const [])
        '${event['e']} ${event['v'] ?? event['s'] ?? ''}'.trim(),
    ];
  }

  /* --------------------------------------------------- notifications */

  helpTest(
    'notifications: counts, more rows, read and unread',
    '/app/notifications',
    (tester, api) async {
      expect(find.text('25'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('Mark read'), findsNWidgets(2));

      final rows = Get.find<NotificationsController>().rows;
      rows.scroll.jumpTo(rows.scroll.position.maxScrollExtent);
      await settle(tester);
      expect(rows.items.length, 25, reason: 'number 20 came twice');
      rows.scroll.jumpTo(0);
      await settle(tester);

      api.defaults[_bell] = fakeNotifications([1, 2], unread: 1);
      await tap(tester, find.text('Mark read'));
      expect(api.bodies['PATCH notifications/read-unread/1'], {
        'is_seen': true,
        'user_id': 9,
      });
      expect(find.text('Mark read'), findsOneWidget);
      expect(root().unreadCount.value, 1);
      expect(rows.items.length, 25, reason: 'the list stays where it is');
      expect(await events(tester, api), contains('notification.click 1'));
    },
  );

  helpTest('notifications: tabs, search, type', '/app/notifications', (
    tester,
    api,
  ) async {
    await tap(tester, find.widgetWithText(ChoiceChip, 'Unread'));
    expect(api.bodies[_bell], containsPair('is_seen', '0'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'All'));
    await tester.enterText(find.byType(TextField), ' lamp ');
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(api.bodies[_bell], containsPair('search', 'lamp'));
    expect(api.bodies[_bell], containsPair('audience', 'user'));

    api.defaults[_bell] = fakeNotifications([], pages: 1);
    await tap(tester, find.text('order status'));
    expect(api.bodies[_bell], containsPair('type', 'order_status'));
    expect(find.text('Type: order status  ✕'), findsOneWidget);
    await tap(tester, find.text('Clear filters'));
    expect(api.bodies[_bell], isNot(contains('type')));
    expect(api.bodies[_bell], isNot(contains('search')));
  });

  helpTest('notifications: open a page, mark all read', '/app/notifications', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('Mark all as read'));
    expect(api.count('PATCH notifications/mark-all-read/9'), 1);
    expect(find.text('All notifications marked as read'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await settle(tester);

    await tap(tester, find.text('প্রোডাক্ট দেখুন →'));
    expect(root().path.value, '/app/productdetails/101');
    expect(api.count('PATCH notifications/read-unread/1'), 1);
  });

  helpTest(
    'notifications: a failed change says so',
    '/app/notifications',
    (tester, api) async {
      await tap(tester, find.text('Mark read'));
      expect(find.text('Notification not found'), findsOneWidget);
      expect(find.text('Mark read'), findsNWidgets(2));
    },
    prepare: (api) => api.answers['PATCH notifications/read-unread/1'] = (
      404,
      {'status': 'failed', 'message': 'Notification not found'},
    ),
  );

  /* --------------------------------------------------------- notices */

  helpTest('notices', '/app/notices', (tester, api) async {
    expect(find.text('Notice 4'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('General'), findsNWidgets(4));
    api.answers['GET notices/reseller'] = (500, {'message': 'Server problem'});
    root().open('/app/order');
    await settle(tester);
    root().open('/app/notices');
    await settle(tester);
    expect(find.text('Server problem'), findsOneWidget);
  });

  /* --------------------------------------------------------- support */

  helpTest('support: send a ticket', '/app/users', (tester, api) async {
    await tap(tester, find.text('Submit Ticket'));
    expect(find.text('Title and description are required.'), findsOneWidget);
    expect(api.count(_addTicket), 0);

    await tap(tester, find.text('Payment Issue'));
    await tap(tester, find.text('Select an order'));
    await tester.tap(find.text('ORD-TEST-1 · Karim Test · Pending').last);
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, ' Money ');
    await tester.enterText(find.byType(TextField).last, 'Please check');
    api.defaults[_tickets] = tickets([fakeTicket(3), fakeTicket(1)]);
    await tap(tester, find.text('Submit Ticket'));
    expect(api.bodies[_addTicket], {
      'user_id': 9,
      'order_id': 1,
      'support_type': 'payment',
      'title': 'Money',
      'description': 'Please check',
    });
    expect(find.text('Ticket submitted successfully.'), findsOneWidget);
    expect(find.text('Please check'), findsNothing);
    expect(find.textContaining('#3 ·'), findsOneWidget);
  });

  helpTest('support: a lost answer is looked up', '/app/users', (
    tester,
    api,
  ) async {
    api.answers[_addTicket] = (500, {'message': 'The title is too long'});
    await tester.enterText(find.byType(TextField).first, 'Money');
    await tester.enterText(find.byType(TextField).last, 'Please check');
    await tap(tester, find.text('Submit Ticket'));
    expect(find.text('The title is too long'), findsOneWidget);
    expect(find.text('Please check'), findsOneWidget, reason: 'text is kept');

    // Saved, but the answer never came.
    api.answers[_addTicket] = (504, {});
    api.defaults[_tickets] = tickets([
      fakeTicket(3, title: 'Money', text: 'Please check'),
      fakeTicket(1),
    ]);
    await tap(tester, find.text('Submit Ticket'));
    expect(find.text('Ticket submitted successfully.'), findsOneWidget);
    expect(find.text('Please check'), findsNothing);
  });

  helpTest('support: filter, change, answer', '/app/users', (
    tester,
    api,
  ) async {
    await tap(tester, find.widgetWithText(ChoiceChip, 'Closed'));
    expect(find.text('No tickets found for this filter.'), findsOneWidget);
    await tap(tester, find.widgetWithText(ChoiceChip, 'Resolved'));
    expect(find.text('Parcel is late'), findsNothing);
    await tap(tester, find.text('Old one'));
    expect(find.text('Admin Note:'), findsOneWidget);
    expect(find.text('Save Changes'), findsNothing);
    await tester.tapAt(const Offset(180, 20));
    await settle(tester);

    await tap(tester, find.widgetWithText(ChoiceChip, 'All'));
    await tap(tester, find.text('Parcel is late'));
    await tester.enterText(find.byType(TextField).last, 'Found it');
    await tap(tester, find.text('Save Changes'));
    expect(api.bodies['PUT support-tickets/edit/1'], {
      'description': 'Found it',
    });
    expect(find.text('Save Changes'), findsNothing);
    expect(await events(tester, api), contains('support.ticket_edit 1'));
  });

  /* -------------------------------------------------------- learning */

  helpTest('videos', '/app/learning-video', (tester, api) async {
    expect(find.text('YouTube-এ দেখুন'), findsNWidgets(3));
    await tap(tester, find.text('YouTube-এ দেখুন'));
    expect(openedUrls.single, 'https://www.youtube.com/watch?v=tUQsdFQYvII');

    await tester.tap(find.byIcon(Icons.play_circle_fill_rounded).last);
    await tester.pump();
    // No browser in a test: only that the player takes the picture's place.
    expect(tester.takeException(), isNotNull);
    final learning = Get.find<LearningController>();
    expect(learning.playing.value, '8go-kq79TO0');
    root().open('/app/faq');
    await settle(tester);
    expect(learning.playing.value, isNull);
    expect(
      await events(tester, api),
      containsAll([
        'learning.video_play tUQsdFQYvII (YouTube)',
        'learning.video_play 8go-kq79TO0',
      ]),
    );
  });

  helpTest('questions in both languages', '/app/faq', (tester, api) async {
    await tap(tester, find.text('What is the delivery charge?'));
    expect(find.textContaining('70 BDT'), findsOneWidget);
    await tap(tester, find.text('Do I need to pay a return charge?'));
    expect(find.textContaining('70 BDT'), findsNothing);
    root().setBangla(true);
    await settle(tester);
    expect(find.text('ডেলিভারি চার্জ কত?'), findsOneWidget);
    expect(find.textContaining('রিটার্ন চার্জ নেওয়া হয় না'), findsOneWidget);
  });

  helpTest('guideline links', '/app/sale-guide-line', (tester, api) async {
    expect(find.text('৫. টিম লিডারদের জন্য'), findsOneWidget);
    await tap(tester, find.text('পণ্য দেখুন'));
    expect(root().path.value, '/app/all-product-category');
  }, size: const Size(360, 7000));

  /* ------------------------------------------------------- take care */

  test('form rules', () {
    String at(int step, Map<String, Object?> a) =>
        TakeCareQuestions.problem(step, a);
    expect(at(0, {}), contains('বয়স'));
    expect(
      at(0, {
        'age_range': '18_24',
        'time_available': 'lt_1h',
        'sales_rating': 1,
      }),
      isEmpty,
    );
    final channels = {for (final k in TakeCareQuestions.channels) k: false};
    expect(at(1, channels), isEmpty);
    expect(at(1, {...channels, 'has_facebook_page': true}), contains('কয়টি'));
    expect(
      at(1, {
        ...channels,
        'has_facebook_page': true,
        'facebook_page_count': '২',
      }),
      isEmpty,
    );
    expect(at(2, {'uses_ai': true}), isNotEmpty);

    // Hidden boxes are not sent.
    final body = TakeCareQuestions.payload({
      ...channels,
      'facebook_page_count': '4',
      'facebook_page_links': ['x.com'],
      'ecommerce_link': 'shop.com',
    });
    expect(body['facebook_page_count'], isNull);
    expect(body['facebook_page_links'], isEmpty);
    expect(body['ecommerce_link'], '');

    expect(
      TakeCareQuestions.usable({
        'uses_ai': 'yes',
        'age_range': 'old',
        'sales_rating': 9,
        'facebook_page_links': 'x',
        'best_call_time': 'night',
      }),
      {'best_call_time': 'night'},
    );
  });

  helpTest('take care: the form, step by step', '/app/take-care', (
    tester,
    api,
  ) async {
    await tap(tester, find.text('পরের ধাপ'));
    expect(find.text('আপনার বয়স নির্বাচন করুন।'), findsOneWidget);
    await tap(tester, find.text('25–34'));
    await tap(tester, find.text('দিনে ১–২ ঘণ্টা'));
    await tap(tester, find.byIcon(Icons.star_outline_rounded).at(2));
    await tap(tester, find.text('পরের ধাপ'));

    // The first question is about the page: yes, two of them.
    await tap(tester, find.text('হ্যাঁ'));
    for (var i = 1; i < 5; i++) {
      await tap(tester, find.text('না').at(i));
    }
    await tester.enterText(find.byType(TextField).first, '২');
    await tester.enterText(find.byType(TextField).last, 'facebook.com/a');
    await tap(tester, find.text('+ আরেকটি পেজ'));
    await tester.enterText(find.byType(TextField).last, 'facebook.com/b');
    await settle(tester);

    // Away and back, and after a restart: still there.
    final saved = GetStorage().read<Map<dynamic, dynamic>>(
      'take_care_draft_9',
    )!;
    expect(saved['step'], 1);
    expect((saved['answers'] as Map)['facebook_page_links'], [
      'facebook.com/a',
      'facebook.com/b',
    ]);
    root().open('/app/order');
    await settle(tester);
    root().goBack();
    await settle(tester);
    expect(find.text('facebook.com/b'), findsNothing, reason: 'on Home now');
    root().open('/app/take-care');
    await settle(tester);
    expect(find.text('facebook.com/b'), findsOneWidget);

    // A double tap on "next" must not send the form.
    await tester.ensureVisible(find.text('পরের ধাপ'));
    await tester.pump();
    await tester.tap(find.text('পরের ধাপ'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('জমা দিন'), warnIfMissed: false);
    await settle(tester);
    expect(find.text('সব প্রশ্নের উত্তর দিন।'), findsNothing);
    for (var i = 0; i < 6; i++) {
      await tap(tester, find.text('হ্যাঁ').at(i));
    }
    api.defaults[_form] = {...takeCare(), 'message': 'ধন্যবাদ টেস্ট'};
    await tap(tester, find.text('জমা দিন'));
    expect(api.count(_form), 1);
    expect(api.bodies[_form], {
      'has_facebook_page': true,
      'whatsapp_business': false,
      'instagram': false,
      'linkedin': false,
      'has_ecommerce': false,
      for (final key in TakeCareQuestions.skills) key: true,
      'age_range': '25_34',
      'gender': null,
      'time_available': '1_2h',
      'sales_rating': 3,
      'facebook_page_count': 2,
      'facebook_page_links': ['facebook.com/a', 'facebook.com/b'],
      'ecommerce_link': '',
      'interest_categories': '',
      'best_call_time': '',
    });
    expect(find.text('ধন্যবাদ টেস্ট'), findsOneWidget);
    expect(find.textContaining('নিচের কাজগুলো শেষ করুন'), findsOneWidget);
    expect(GetStorage().read<dynamic>('take_care_draft_9'), isNull);
    expect(api.count(_care), greaterThan(2), reason: 'the homepage card too');
    expect(await events(tester, api), contains('takecare.submit'));
  });

  helpTest(
    'take care: an old draft continues, or starts again',
    '/app/take-care',
    (tester, api) async {
      expect(find.textContaining('আগের উত্তরগুলো সেভ'), findsOneWidget);
      expect(find.text('ধাপ ২/৩: আপনার চ্যানেল'), findsOneWidget);
      await tap(tester, find.text('নতুন করে শুরু'));
      expect(find.text('ধাপ ১/৩: আপনার সম্পর্কে'), findsOneWidget);
      expect(find.textContaining('আগের উত্তরগুলো সেভ'), findsNothing);
    },
    stored: {
      'take_care_draft_9': {
        'answers': {'age_range': '18_24', 'uses_ai': 'broken'},
        'step': 1,
        'at': DateTime.now().millisecondsSinceEpoch,
      },
    },
  );

  helpTest(
    'take care: tasks',
    '/app/take-care',
    (tester, api) async {
      expect(find.text('টিমের নোট: Add a cover photo'), findsOneWidget);
      expect(find.text('https://facebook.com/test-page'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'myshop.com'),
        'bad',
      );
      api.answers[_tasks] = (
        422,
        {
          'status': 'failed',
          'message': 'Enter a valid website link',
          'errors': {
            'ecommerce_link': ['Enter a valid website link'],
          },
        },
      );
      await tap(tester, find.text('সেভ করুন'));
      expect(api.bodies[_tasks], {'ecommerce_link': 'bad'});
      expect(find.text('Enter a valid website link'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);

      api.answers.clear();
      api.defaults[_tasks] = takeCare(installed: true);
      await tap(tester, find.byType(Checkbox));
      expect(api.bodies[_tasks], {'whatsapp_business_done': true});
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
      expect(find.text('bad'), findsOneWidget, reason: 'typed text stays');
      await tap(tester, find.text('লিংক সেভ করুন'));
      expect(api.bodies[_tasks], {
        'facebook_page_links': ['https://facebook.com/test-page'],
      });
      await tester.pump(const Duration(seconds: 6)); // two messages to close
      await settle(tester, 14);
    },
    prepare: (api) => api.defaults[_care] = takeCare(),
  );

  helpTest(
    'take care: change the answers',
    '/app/take-care',
    (tester, api) async {
      await tap(tester, find.text('ফর্মের উত্তর পরিবর্তন করুন'));
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      expect(find.text('Gadgets'), findsOneWidget);
      await tester.enterText(find.text('Gadgets'), 'Books');
      await tap(tester, find.text('পরের ধাপ'));
      expect(find.text('https://facebook.com/test-page'), findsOneWidget);
      expect(GetStorage().read<dynamic>('take_care_draft_9'), isNull);
      await tap(tester, find.text('বাতিল'));
      expect(find.text('Take Care Me ফর্ম'), findsNothing);
      expect(api.count(_form), 0);
    },
    prepare: (api) => api.defaults[_care] = takeCare(stage: 'review'),
  );

  helpTest(
    'take care: WhatsApp messages',
    '/app/take-care',
    (tester, api) async {
      await tap(tester, find.text('🔁 আবার শুরু করতে চাই'));
      await tap(tester, find.text('💰 কম বাজেটে শুরু'));
      expect(find.textContaining('জায়গাটা পূরণ'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Hello, 500 taka');
      await settle(tester);
      expect(find.textContaining('জায়গাটা পূরণ'), findsNothing);
      await tap(tester, find.text('WhatsApp-এ পাঠান'));
      expect(
        openedUrls.single,
        startsWith('https://wa.me/8801941606310?text='),
      );
      expect(api.bodies['POST activity/track'], {
        'action': 'contact_click',
        'channel': 'whatsapp',
        'page': '/app/take-care',
      });
    },
    prepare: (api) => api.defaults[_care] = takeCare(stage: 'paused'),
  );

  helpTest(
    'take care: another kind of account',
    '/app/take-care',
    (tester, api) async {
      expect(find.textContaining('শুধু ড্রপশিপার'), findsOneWidget);
      expect(find.text('Take Care Me ফর্ম'), findsNothing);
    },
    prepare: (api) => api.answers[_care] = (
      403,
      {'status': 'failed', 'message': 'Only dropshippers can use Take Care.'},
    ),
  );
}
