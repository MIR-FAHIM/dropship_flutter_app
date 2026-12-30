import 'dropshipper_test_app.dart';

/// Invented answers for the help, learning and Take Care pages.
Map<String, dynamic> fakeNotifications(
  Iterable<int> ids, {
  int unread = 2,
  int pages = 2,
}) => FakeApi.data({
  'notifications': {
    'last_page': pages,
    'total': 25,
    'data': [
      for (final id in ids)
        {
          'id': id,
          'title': 'Update $id',
          'subtitle': 'Text of update $id',
          'type': id == 1 ? 'product_campaign' : 'order_status',
          'module': id == 1 ? 'product' : 'order',
          'link': id == 1 ? '/app/productdetails/101' : null,
          'is_seen': id > 2,
          'created_at': '2026-12-28T04:00:00Z',
        },
    ],
  },
  'summary': {
    'total_count': 25,
    'unread_count': unread,
    'read_count': 25 - unread,
  },
});

Map<String, dynamic> fakeTicket(
  int id, {
  String status = 'open',
  String? note,
  String title = 'Parcel is late',
  String text = 'Where is it?',
}) => {
  'id': id,
  'user_id': 9,
  'order_id': id == 1 ? 1 : null,
  'support_type': 'order',
  'title': title,
  'description': text,
  'status': status,
  'admin_note': note,
  'created_at': '2026-12-28T04:00:00Z',
};

Map<String, dynamic> tickets(List<Map<String, dynamic>> rows) => {
  'success': true,
  'data': rows,
};

/// Answers of someone who filled in the form.
const fakeAnswers = {
  'has_facebook_page': true,
  'facebook_page_count': 1,
  'whatsapp_business': false,
  'instagram': false,
  'linkedin': false,
  'has_ecommerce': true,
  'understands_dropshipping': true,
  'sold_on_facebook': false,
  'sales_experience': false,
  'uses_ai': true,
  'can_talk_to_customers': true,
  'tried_reseller_platform': false,
  'age_range': '25_34',
  'gender': null,
  'sales_rating': 3,
  'time_available': '1_2h',
  'interest_categories': 'Gadgets',
  'best_call_time': null,
};

Map<String, dynamic> takeCare({
  String stage = 'setup',
  bool submitted = true,
  bool installed = false,
  List<String> pages = const ['https://facebook.com/test-page'],
}) => FakeApi.data({
  'case': {
    'stage': stage,
    'form_submitted': submitted,
    'answers': submitted ? fakeAnswers : null,
    'facebook_page_links': pages,
    'ecommerce_link': null,
    'stage_note': stage == 'setup' ? 'Add a cover photo' : null,
    'tasks': [
      {'key': 'take_care_form', 'label': 'x', 'done': submitted},
      {'key': 'submit_page_links', 'label': 'x', 'done': pages.isNotEmpty},
      {'key': 'submit_ecommerce_link', 'label': 'x', 'done': false},
      {'key': 'install_whatsapp_business', 'label': 'x', 'done': installed},
    ],
  },
});

void addHelpAnswers(FakeApi api) => api
  ..defaults.addAll({
    'GET notifications/user/9': fakeNotifications([
      for (var id = 1; id <= 20; id++) id,
    ]),
    'GET support-tickets/user/9': tickets([
      fakeTicket(2, status: 'resolved', note: 'It arrived', title: 'Old one'),
      fakeTicket(1),
    ]),
    'GET orders/list/9': FakeApi.data({
      'data': [
        {
          'id': 1,
          'order_number': 'ORD-TEST-1',
          'customer_name': 'Karim Test',
          'status': {'id': 1, 'name': 'Pending'},
        },
      ],
    }),
  })
  ..secondPage['GET notifications/user/9'] = fakeNotifications([
    for (var id = 20; id <= 25; id++) id,
  ]);
