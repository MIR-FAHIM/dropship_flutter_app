import 'dropshipper_test_app.dart';

/// Invented products for the product pages.
Map<String, dynamic> fakeProduct(int id) => {
  'id': id,
  'name': 'Desk Lamp $id',
  'sku': 'p${id}v3',
  'admin_price': '450.00',
  'unit_price': '400.00',
  'max_resell_price': 990,
  'current_stock': id == 2 ? 0 : 12,
  'unit': 'pc',
  'star_rating': id % 5 + 1,
  'is_orderable': true,
  'category': {'id': 7, 'name': 'Kitchen'},
  'sub_category': null,
  'vendor': {
    'id': 3,
    'district': {'name': 'Dhaka'},
  },
  'description': '<p>Bright &amp; light</p>',
  'primary_image': {'file_name': 'uploads/p$id.jpg'},
  'images': [
    {
      'image': {'file_name': 'uploads/p$id.jpg'},
    },
    {
      'image': {'external_link': 'https://cdn.test/b.jpg'},
    },
    {'image': null},
  ],
  'videos': [
    {
      'id': 1,
      'type': 'link',
      'provider': 'youtube',
      'video_url': 'https://youtu.test/x',
      'status': 'active',
    },
    {
      'id': 2,
      'type': 'upload',
      'is_primary': true,
      'title': 'How it works',
      'upload': {'file_name': 'uploads/v.mp4'},
    },
    {'id': 3, 'type': 'link', 'url': 'https://v.test/3', 'status': 'inactive'},
  ],
  'product_attributes': [
    {
      'id': 21,
      'stock': 5,
      'attribute': {'name': 'Color'},
      'value': {'value': 'Red', 'color_code': '#DC2626'},
    },
    {
      'id': 22,
      'stock': 0,
      'attribute': {'name': 'Color'},
      'value': {'value': 'Blue', 'color_code': '#2563EB'},
    },
  ],
};

Map<String, dynamic> productPage(Iterable<int> ids, {int pages = 1}) =>
    FakeApi.data({
      'data': [for (final id in ids) fakeProduct(id)],
      'last_page': pages,
      'total': 30,
    });

void addProductAnswers(FakeApi api) => api
  ..defaults.addAll({
    'GET products/category/wise': productPage([
      for (var id = 1; id <= 24; id++) id,
    ], pages: 2),
    'GET products/details/1': FakeApi.data(fakeProduct(1)),
    'GET categories/with-children': FakeApi.data([
      {
        'id': 7,
        'name': 'Kitchen',
        'total_products_count': 12,
        'children': [
          {'id': 8, 'name': 'Cookers', 'children': <Object>[]},
        ],
      },
      {'id': 9, 'name': 'Gadgets', 'products_count': 4},
    ]),
    'GET social-media-text-contents/product/1': FakeApi.data({
      'text_contents': [
        {
          'id': 1,
          'title': 'Offer post',
          'platform': 'facebook',
          'content': '<b>Buy now!</b>',
        },
        {
          'id': 2,
          'title': 'Chat reply',
          'platform': 'whatsapp',
          'content': 'Hello',
        },
      ],
    }),
    'GET product-assistant-qas/product/1': FakeApi.data({
      'qas': [
        {'id': 1, 'question': 'Is it original?', 'answer': '<p>Yes, 100%</p>'},
      ],
    }),
    'GET wishlists/list/9': {
      'count': 1,
      'items': [
        {'id': 50, 'product_id': 1, 'product': fakeProduct(1)},
        {'id': 51, 'product_id': 99, 'product': null},
      ],
    },
    'POST wishlists/add': {
      'message': 'Product added to wishlist',
      'wishlist': {'id': 77},
    },
  })
  ..secondPage['GET products/category/wise'] = productPage([
    for (var id = 23; id <= 30; id++) id,
  ], pages: 2);
