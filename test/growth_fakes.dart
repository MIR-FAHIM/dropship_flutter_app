import 'dropshipper_test_app.dart';

/// Invented answers for team, stores, sourcing, content, experts and partners.

Map<String, dynamic> fakePage(List<Object> rows, {int last = 1}) => {
  'data': rows,
  'last_page': last,
  'total': rows.length,
};

Map<String, dynamic> fakeMember(int id, {bool active = true}) => {
  'id': id,
  'name': 'Seller $id',
  'phone': '017*****00$id',
  'via': null,
  'joined_at': '2026-12-05T04:00:00Z',
  'delivered_orders': id,
  'verified': id == 1,
  'active': active,
};

Map<String, dynamic> fakeSourcing(
  int id, {
  String status = 'pending',
  Map<String, dynamic> more = const {},
}) => {
  'id': id,
  'product_name': 'Mini Fan $id',
  'product_image': 'uploads/s$id.jpg',
  'campaign_platform': 'tiktok',
  'daily_budget_usd': '20.00',
  'campaign_status': 'active',
  'deadline_at': '2027-01-05T04:00:00Z',
  'is_overdue': false,
  'special_note': 'Blue one',
  'admin_note': null,
  'status': status,
  'quoted_price_bdt': null,
  'linked_product': null,
  ...more,
};

Map<String, dynamic> fakeSourcingList(List<Object> rows, {int? all}) =>
    FakeApi.data({
      'requests': fakePage(rows),
      'counts': {'all': all ?? rows.length, 'open': 1},
    });

Map<String, dynamic> fakePost(int id, {String? mine}) => {
  'id': id,
  'title': 'Offer $id',
  'content': id == 1
      ? 'Bright lamp #ডেস্ক_ল্যাম্প #lamp ${'word ' * 60}'
      : 'Short $id',
  'images': [
    for (var i = 0; i < (id == 1 ? 7 : id - 1); i++)
      {'url': 'https://cdn.test/$id-$i.jpg'},
  ],
  'product': id == 1
      ? {'id': 101, 'name': 'Desk Lamp', 'sku': 'p101', 'admin_price': '450'}
      : null,
  'admin': {'name': 'RB Team'},
  'likes_count': 4,
  'comments_count': 1,
  'shares_count': 2,
  'user_reaction': mine,
  'created_at': '2026-12-20T04:00:00Z',
};

Map<String, dynamic> fakeComment(int id, int user, String text) => {
  'id': id,
  'user_id': user,
  'comment': text,
  'created_at': '2026-12-20T05:00:00Z',
  'user': {
    'name': 'User $user',
    'user_type': user == 1 ? 'admin' : 'dropshipper',
  },
  'replies': const <Object>[],
};

const fakeStats = {'avg_rating': 4.5, 'reviews': 6, 'completed': 12};

const fakePrice = {
  'dollar_rate': 135.5,
  'fee_model': 'slabs',
  'fee': 0,
  'slabs': [
    {'up_to_usd': 50, 'fee': 1000},
    {'up_to_usd': null, 'fee': 2000},
  ],
};

Map<String, dynamic> fakeExpert({int? request}) => {
  'id': 5,
  'display_name': 'Nadim',
  'level': 'pro',
  'platforms': ['facebook', 'tiktok'],
  'campaign_type': 'mixed',
  'niche': 'home_kitchen',
  'experience_years': 4,
  'spend_badge': r'$50K+',
  'price': fakePrice,
  'launch_hours_min': 12,
  'launch_hours_max': 24,
  'min_daily_budget_usd': 5,
  'proof_count': 2,
  'stats': fakeStats,
  'open_request': request == null
      ? null
      : {'id': request, 'status': 'requested'},
};

Map<String, dynamic> fakeService(int id, {int? expert, int? request}) => {
  'id': id,
  'expert_id': expert,
  'skill': expert == null ? 'graphic_designer' : 'ad_marketer',
  'title': 'Service $id',
  'short_description': 'Five banners',
  'description': 'Five banners in two days',
  'cover_image': 'uploads/c$id.jpg',
  'proof_image': null,
  'stats': {'avg_rating': null, 'reviews': 0, 'completed': 0},
  'open_request': request == null
      ? null
      : {'id': request, 'status': 'requested'},
};

Map<String, dynamic> fakeHire({
  String status = 'requested',
  String key = 'assign',
  String step = 'expert',
  String who = 'admin',
  Map<String, dynamic> more = const {},
}) => {
  'id': 31,
  'mode': 'admin',
  'skill': 'ad_marketer',
  'title': 'Ad expert: Nadim',
  'brief': 'Ten orders a day',
  'preferred_time': 'সকাল (১০টা – ১টা)',
  'status': status,
  'created_at': '2026-12-21T04:00:00Z',
  'updates_count': 1,
  'next': {
    'key': key,
    'step': step,
    'who': who,
    'steps': ['request', 'expert', 'money', 'work', 'finish'],
  },
  'quote': fakePrice,
  'details': {
    'campaign': 'message',
    'platform': 'facebook',
    'category': 'home_kitchen',
    'daily_budget_usd': 10,
    'days': 7,
    'video': 'needed',
    'page_link': 'https://facebook.com/test',
    'experience': 'none',
  },
  'product': {'id': 101, 'name': 'Desk Lamp', 'image': null},
  'estimate': {'usd': 70, 'ad_cost': 9485, 'fee': 2000, 'total': 11485},
  'updates': [
    {
      'id': 1,
      'author_role': 'admin',
      'author': 'ResellerBrain',
      'body': 'We will call you',
      'link': null,
      'created_at': '2026-12-21T05:00:00Z',
    },
  ],
  ...more,
};

Map<String, dynamic> fakeHires(List<Object> rows) => FakeApi.data({
  'hires': fakePage(rows),
  'counts': {'all': rows.length, 'open': 1, 'completed': 0},
});

const experts = 'dropshipper/freelance';

void addGrowthAnswers(FakeApi api) => api.defaults.addAll({
  'GET seller-team/summary': FakeApi.data({
    'seller_code': 'RS-TEST01',
    'verified': false,
    'delivered_orders': 7,
    'orders_to_verify': 10,
    'orders_left': 3,
    'upline': {'name': 'Karim Test'},
    'team_size': 3,
    'levels': [
      {'level': 1, 'members': 2},
      {'level': 2, 'members': 1},
    ],
  }),
  'GET seller-team/members': FakeApi.data({
    'members': [fakeMember(1), fakeMember(2, active: false)],
    'last_page': 1,
    'total': 2,
  }),
  'GET vendors/stores': FakeApi.data([
    {
      'id': 3,
      'code': 'v03',
      'vendortype': 'importer',
      'district': 'Dhaka',
      'zone': 'N/A',
      'total_products': 21,
      'fulfilment_rate': '98%',
    },
    {
      'id': 4,
      'code': 'v04',
      'vendortype': 'wholesaler',
      'district': 'Khulna',
      'total_products': 5,
      'fulfilment_rate': '98%',
    },
  ]),
  'GET dropshipper/sourcing-requests': fakeSourcingList([
    fakeSourcing(1),
    fakeSourcing(
      2,
      status: 'confirmed',
      more: {
        'quoted_price_bdt': '350.00',
        'admin_note': 'Two colors',
        'linked_product': {'id': 101, 'name': 'Desk Lamp'},
      },
    ),
  ]),
  'GET feed-posts': FakeApi.data(
    fakePage([fakePost(1), fakePost(2, mine: 'love'), fakePost(3)]),
  ),
  'GET feed-posts/1/comments': FakeApi.data([
    {
      ...fakeComment(11, 1, 'Ask here'),
      'replies': [fakeComment(12, 9, 'My reply')],
    },
    fakeComment(13, 22, 'Nice'),
  ]),
  'POST feed-posts/1/react': FakeApi.data({
    'user_reaction': 'like',
    'reactions_count': 5,
  }),
  'GET facebook/pages': FakeApi.data(
    fakePage([
      {'id': 71, 'page_name': 'Rahim Shop', 'category': 'Shopping'},
      {'id': 72, 'page_name': 'Second Shop'},
    ]),
  ),
  'GET $experts/services': FakeApi.data({
    'services': [
      fakeService(1),
      fakeService(2, expert: 5),
      fakeService(3, request: 44),
    ],
  }),
  'GET $experts/experts': FakeApi.data({
    'experts': [fakeExpert()],
  }),
  'GET $experts/experts/5': FakeApi.data({
    ...fakeExpert(),
    'capabilities': ['funnel'],
    'tracking': ['pixel'],
    'scaling_note': 'Slowly',
    'proofs': [
      {
        'id': 1,
        'kind': 'spend',
        'image': 'uploads/a.jpg',
        'account_no': 1,
        'metrics': {'spend_usd': 1200},
      },
      {
        'id': 2,
        'kind': 'result',
        'image': 'uploads/b.jpg',
        'caption': 'Lamp ads',
        'niche': 'home_kitchen',
        'metrics': {'roas': 3.2},
      },
      {
        'id': 3,
        'kind': 'result',
        'image': 'uploads/c.jpg',
        'caption': 'Toy ads',
        'niche': 'kids_toys',
      },
    ],
  }),
  'GET $experts/products': FakeApi.data({
    'products': [
      {'id': 101, 'name': 'Desk Lamp', 'image': null, 'has_video': true},
      {'id': 102, 'name': 'Rice Cooker', 'image': null, 'has_video': false},
    ],
  }),
  'POST $experts/hires': FakeApi.data(fakeHire()),
  'GET $experts/hires': fakeHires([fakeHire()]),
  'GET $experts/hires/31': FakeApi.data(fakeHire()),
  'GET marketer-client/relationship': FakeApi.data(null),
  'POST marketer-client/referral/preview': FakeApi.data({
    'marketer_name': 'Sumi Test',
    'business_name': 'Scale Up',
    'consent_version': 'pilot-v2',
    'consent_text': 'The marketer sees your order counts.',
  }),
});
