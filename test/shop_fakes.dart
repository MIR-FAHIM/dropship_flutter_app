import 'dropshipper_test_app.dart';
import 'product_fakes.dart';

/// Invented shop, Facebook, website and Claude answers.
Map<String, dynamic> fakeStorePage(int id, {String status = 'published'}) => {
  'id': id,
  'product_id': 1,
  'slug': 'lamp-$id',
  'custom_title': 'My lamp $id',
  'custom_description': '<p><b>Bright</b> lamp</p>',
  'selling_price': '700.00',
  'discount_price': '650.00',
  'delivery_charge': 0,
  'published_status': status,
  'template_id': 'default',
  'design_settings': null,
  'product': fakeProduct(1),
};

Map<String, dynamic> fakeStoreOrder(
  int id, {
  String status = 'pending',
  int? orderId,
}) => {
  'id': id,
  'tracking_code': 'LP-$id',
  'customer_name': 'Buyer $id',
  'customer_phone': '0170000001$id',
  'customer_address': 'House $id, Test Road',
  'quantity': 2,
  'selling_price': '700.00',
  'delivery_charge': '100.00',
  'total_amount': '1500.00',
  'status': status,
  'order_id': orderId,
  'from_facebook_ad': id == 1,
  'created_at': '2026-12-28T04:00:00Z',
  'product': {'name': 'Desk Lamp 1'},
};

Map<String, dynamic> fakeRows(List<Object> rows) =>
    FakeApi.data({'data': rows, 'last_page': 1, 'total': rows.length});

Map<String, dynamic> fakeFbPage(int id, {bool connected = true}) => {
  'id': id,
  'page_id': 'fb$id',
  'name': 'Test Page $id',
  'category': 'Shop',
  'picture_url': null,
  'status': connected ? 'connected' : 'needs_reconnect',
};

Map<String, dynamic> fakeFbPost(int id, String status) => {
  'id': id,
  'status': status,
  'caption': 'Caption $id',
  'image_count': 3,
  'scheduled_at': '2026-12-30T10:00:00Z',
  'published_at': status == 'published' ? '2026-12-28T04:00:00Z' : null,
  'created_at': '2026-12-28T04:00:00Z',
  'error': status == 'failed' ? 'Photo was refused' : null,
  'likes': 1200,
  'comments': 5,
  'shares': 2,
  'post_url': status == 'published' ? 'https://facebook.test/p$id' : null,
  'page': {'id': 1, 'name': 'Test Page 1'},
  'product': {'id': 1, 'name': 'Lamp of post $id', 'image': null},
};

final fakePartnerStore = {
  'id': 4,
  'store_name': 'Rahim Shop',
  'store_domain': 'rahim.test',
  'store_url': 'https://rahim.test',
  'api_key': 'KEY-FAKE',
  'api_secret': 'SECRET-FAKE',
  'webhook_url': 'https://rahim.test/hook',
  'webhook_secret': 'HOOK-FAKE',
  'is_active': true,
  'last_sync_at': '2026-12-28T04:00:00Z',
};

Map<String, dynamic> fakeClaude({bool connected = false, bool can = true}) =>
    FakeApi.data({
      'address': 'https://api.example.test/connector',
      'can_connect': can,
      'connected': connected,
      'connected_at': connected ? '2026-12-28T04:00:00Z' : null,
      'last_used_at': null,
    });

void addShopAnswers(FakeApi api) {
  addProductAnswers(api);
  api.defaults.addAll({
    'GET reseller-store-profiles/reseller/9': FakeApi.data({
      'id': 3,
      'reseller_id': 9,
      'shop_name': 'Rahim Shop',
      'phone': '01700000009',
      'facebook_pixel_id': '1234567890123456',
      'facebook_capi_connected': true,
      'theme': 'default',
      'status': 'active',
    }),
    'GET reseller-product-pages/list': fakeRows([
      fakeStorePage(1),
      fakeStorePage(2, status: 'draft'),
    ]),
    'GET landing-page-orders/list': fakeRows([
      fakeStoreOrder(1),
      fakeStoreOrder(2, status: 'passed_to_reseller_brain', orderId: 88),
    ]),
    'GET landing-page-orders/details/1': FakeApi.data(fakeStoreOrder(1)),
    'GET facebook/my-pages': FakeApi.data({
      'configured': true,
      'pages': [fakeFbPage(1), fakeFbPage(2, connected: false)],
    }),
    'GET facebook/connect/start': FakeApi.data({
      'url': 'https://facebook.test/login?state=x',
    }),
    'GET facebook/my-posts': FakeApi.data({
      'counts': {'all': 3, 'published': 1, 'scheduled': 1, 'failed': 1},
      'totals': {'likes': 1200, 'comments': 5, 'shares': 2},
      'posts': [
        fakeFbPost(1, 'published'),
        fakeFbPost(2, 'scheduled'),
        fakeFbPost(3, 'failed'),
      ],
      'current_page': 1,
      'last_page': 1,
    }),
    'POST facebook/my-posts/refresh-stats': FakeApi.data({'updated': 1}),
    'GET facebook/products/1/draft': FakeApi.data({
      'product': {
        'id': 1,
        'name': 'Desk Lamp 1',
        'description': 'Bright & light',
        'suggested_price': 700,
      },
      'images': [for (var i = 1; i <= 6; i++) 'https://cdn.test/$i.jpg'],
      'pages': [fakeFbPage(1), fakeFbPage(2, connected: false), fakeFbPage(3)],
      'limits': {
        'max_photos': 5,
        'min_schedule_minutes': 15,
        'max_schedule_days': 30,
      },
    }),
    'POST facebook/products/1/publish': FakeApi.data({
      'results': [
        {
          'page_id': 1,
          'page_name': 'Test Page 1',
          'ok': true,
          'status': 'published',
          'post_url': 'https://facebook.test/p9',
        },
        {
          'page_id': 3,
          'page_name': 'Test Page 3',
          'ok': false,
          'reason': 'needs_reconnect',
          'message': 'x',
        },
      ],
    }),
    'GET partner/store': FakeApi.data({
      'has_store': true,
      'store': fakePartnerStore,
    }),
    'POST partner/v1/webhook/test': FakeApi.data({
      'http_status': 200,
      'success': true,
    }),
    'GET connector/claude': fakeClaude(connected: true),
  });
}
