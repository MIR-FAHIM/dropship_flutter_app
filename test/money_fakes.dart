import 'dropshipper_test_app.dart';

/// Invented money for the money pages.
Map<String, dynamic> fakeWallet(
  Iterable<int> ids, {
  num available = 1500.5,
  num reserved = 500,
  num locked = 0,
}) => FakeApi.data({
  'balance': available + reserved + locked,
  'available_balance': available,
  'pending_reserved': reserved,
  'hire_locked': locked,
  'credit': 9000,
  'debit': 6999.5,
  'items': {
    'last_page': 2,
    'total': 25,
    'data': [
      for (final id in ids)
        {
          'id': id,
          'amount': id == 2 ? 130 : 400.1,
          'trx_type': id == 2 ? 'debit' : 'credit',
          'type': id == 2 ? 'order_advance' : 'order_settlement',
          'status': 'completed',
          'source': 'wallet',
          'trx_id': 'TRX-$id',
          'note': 'Note $id',
          'order_id': id == 1 ? 1 : null,
          'order': id == 1 ? {'order_number': 'ORD-TEST-1'} : null,
          'created_at': '2026-12-28T04:00:00Z',
        },
    ],
  },
});

Map<String, dynamic> fakeRequest(
  int id, {
  num amount = 500,
  String status = 'pending',
}) => {
  'id': id,
  'amount': amount,
  'status': status,
  'bank_id': 5,
  'payment_method': '1',
  'bank': {'bank_name': 'bKash', 'account_no': '01700000008'},
  'bank_reference': status == 'transferred' ? 'REF-$id' : null,
  'note': status == 'rejected' ? 'Wrong number' : null,
  'created_at': '2026-12-28T04:00:00Z',
};

Map<String, dynamic> fakeInvoice(int id, {String status = 'paid'}) => {
  'id': id,
  'invoice_number': 'PAY-TEST-$id',
  'status': status,
  'dropshipper_id': 9,
  'orders_count': 2,
  'total_dropshipper_payout': 780.1,
  'calculated_amount': 800.1,
  'adjustment_amount': -20,
  'adjustment_reason': 'Return <charge>',
  'payment_method': 'bkash',
  'trx_id': status == 'paid' ? 'BK$id' : null,
  'receiver_account': '01700000008',
  'created_at': '2026-12-27T04:00:00Z',
  'paid_at': status == 'paid' ? '2026-12-28T04:00:00Z' : null,
};

Map<String, dynamic> fakeInvoiceDetails() => {
  ...fakeInvoice(7),
  'dropshipper': {'name': 'Rahim Test', 'phone': '01700000009'},
  'payer': {'name': 'Admin Test'},
  'orders_breakdown': [
    for (var id = 1; id <= 2; id++)
      {
        'order_id': id,
        'order_number': 'ORD-TEST-$id',
        'customer_name': 'করিম <Test>',
        'ordered_at': '2026-12-20T04:00:00Z',
        'collected': 990,
        'admin_price': 450,
        'delivery_charge': 130,
        'cod_fee': 9.9,
        'profit': 400.1,
      },
  ],
};

Map<String, dynamic> salesPage(Iterable<int> ids, {int pages = 2}) =>
    FakeApi.data({
      'last_page': pages,
      'total': 3,
      'data': [
        for (final id in ids)
          {
            'id': id,
            'order_number': 'ORD-DONE-$id',
            'status': 9,
            'customer_name': 'Karim Test',
            'customer_phone': '01711111111',
            'total': 1000,
            'reseller_profit': 250.5,
            'created_at': '2026-12-20T04:00:00Z',
            'items': [
              {
                'id': id,
                'product_name': 'Desk Lamp',
                'qty': 2,
                'reseller_price': 500,
                'line_total_reseller_profit': 250.5,
              },
            ],
          },
      ],
    });

void addMoneyAnswers(FakeApi api) => api
  ..defaults.addAll({
    'GET transactions/reseller': fakeWallet([
      for (var id = 1; id <= 20; id++) id,
    ]),
    'GET withdraws/user/9': {
      'success': true,
      'data': [
        fakeRequest(3),
        fakeRequest(2, status: 'transferred'),
        fakeRequest(1, status: 'rejected'),
      ],
    },
    'GET wallet/topup/my-history': FakeApi.data({'data': <dynamic>[]}),
    'GET dropshipper-payouts': FakeApi.data({
      'invoices': {
        'last_page': 1,
        'total': 2,
        'data': [fakeInvoice(8, status: 'pending'), fakeInvoice(7)],
      },
      'summary': {'paid_total': 780.1, 'pending_total': 780.1},
    }),
    'GET dropshipper-payouts/7': FakeApi.data(fakeInvoiceDetails()),
    'GET orders/completed/9': salesPage([3, 2]),
  })
  ..secondPage['GET transactions/reseller'] = fakeWallet([
    for (var id = 20; id <= 25; id++) id,
  ])
  ..secondPage['GET orders/completed/9'] = salesPage([2, 1]);
