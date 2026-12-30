import 'dart:convert';

import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart' show taka;

/// The profit of one order in a payout invoice.
class PayoutOrder {
  PayoutOrder.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['order_id']).toInt(),
      number = '${json['order_number'] ?? ''}',
      customer = '${json['customer_name'] ?? ''}',
      orderedAt = json['ordered_at'],
      collected = asNumber(json['collected']),
      adminPrice = asNumber(json['admin_price']),
      deliveryCharge = asNumber(json['delivery_charge']),
      codFee = asNumber(json['cod_fee']),
      profit = asNumber(json['profit']);

  final int id;
  final String number;
  final String customer;
  final dynamic orderedAt;
  final num collected;
  final num adminPrice;
  final num deliveryCharge;
  final num codFee;
  final num profit;
}

/// One payment of ResellerBrain that covers the profit of many orders.
class PayoutInvoice {
  PayoutInvoice.fromJson(this._json)
    : id = asNumber(_json['id']).toInt(),
      number = '${_json['invoice_number'] ?? ''}',
      status = '${_json['status'] ?? ''}',
      orders = asRows(
        _json['orders_breakdown'],
      ).map(PayoutOrder.fromJson).toList();

  final Map<String, dynamic> _json;
  final int id;
  final String number;

  /// paid, pending or cancelled
  final String status;

  /// Empty in the list; only the details have them.
  final List<PayoutOrder> orders;

  static const statuses = {
    'paid': 'Paid',
    'pending': 'Unpaid',
    'cancelled': 'Cancelled',
  };
  static const _methods = {
    'wallet': 'ResellerBrain wallet',
    'bkash': 'bKash',
    'nagad': 'Nagad',
    'rocket': 'Rocket',
    'bank_transfer': 'Bank transfer',
    'cash': 'Cash',
  };

  String _text(String key) => '${_json[key] ?? ''}'.trim();

  bool get isPaid => status == 'paid';
  String get statusLabel => statuses[status] ?? status;
  String get method =>
      _methods[_text('payment_method')] ?? _text('payment_method');

  /// The wallet's own number says nothing to the dropshipper.
  String get trx => _text('payment_method') == 'wallet' ? '' : _text('trx_id');
  String get receiver => _text('receiver_account');
  String get payer => '${asMap(_json['payer'])['name'] ?? ''}'.trim();
  String get cancelReason => _text('rejection_reason');
  String get note => _text('note');
  dynamic get createdAt => _json['created_at'];
  dynamic get paidAt => _json['paid_at'];

  int get ordersCount => asNumber(_json['orders_count']).toInt();
  num get total => asNumber(_json['total_dropshipper_payout']);

  /// What the orders add up to, before the admin's change.
  num get calculated => asNumber(_json['calculated_amount']);
  num get adjustment => asNumber(_json['adjustment_amount']);
  String get adjustmentReason => _text('adjustment_reason');

  Map<String, dynamic> get _receiver => asMap(_json['dropshipper']);
  String get paidTo => '${_receiver['name'] ?? ''}'.trim().isEmpty
      ? 'Dropshipper #${_json['dropshipper_id']}'
      : '${_receiver['name']}'.trim();
  List<String> get paidToContacts => [
    for (final key in ['phone', 'email'])
      if ('${_receiver[key] ?? ''}'.trim() case final text when text.isNotEmpty)
        text,
  ];

  /// How and when it was paid, or why it is not.
  List<String> get paymentLines => switch (status) {
    'paid' => [
      if (trx.isNotEmpty) 'Trx: $trx',
      if (receiver.isNotEmpty) 'To: $receiver',
      'Paid ${shortDateTime(paidAt)}${payer.isEmpty ? '' : ' by $payer'}',
    ],
    'cancelled' => [
      'Cancelled${cancelReason.isEmpty ? '' : ': $cancelReason'}',
    ],
    _ => ['Not paid yet'],
  };

  static const formula =
      'Profit = amount collected from the customer − admin price − delivery '
      'charge − COD fee.';

  /// The invoice as a page to print or save. HTML, so that the phone itself
  /// writes the Bangla names correctly.
  String toHtml() {
    String safe(String text) => const HtmlEscape().convert(text);
    String lines(List<String> texts) =>
        texts.map((text) => '<div>${safe(text)}</div>').join();
    String day(dynamic value) => shortDateTime(value).split(',').first;
    final rows = [
      for (final (index, order) in orders.indexed)
        '<tr><td>${index + 1}</td>'
            '<td><b>${safe(order.number)}</b><br>${day(order.orderedAt)}</td>'
            '<td>${safe(order.customer)}</td>'
            '<td class="n">${taka(order.collected)}</td>'
            '<td class="n">−${taka(order.adminPrice)}</td>'
            '<td class="n">−${taka(order.deliveryCharge)}</td>'
            '<td class="n">−${taka(order.codFee)}</td>'
            '<td class="n"><b>${taka(order.profit)}</b></td></tr>',
    ].join();
    String sum(String label, String value) =>
        '<tr><td colspan="7" class="n">${safe(label)}</td>'
        '<td class="n"><b>$value</b></td></tr>';
    final change = adjustment == 0
        ? ''
        : sum('Calculated profit', taka(calculated)) +
              sum(
                'Adjustment'
                    '${adjustmentReason.isEmpty ? '' : ': $adjustmentReason'}',
                '${adjustment > 0 ? '+' : ''}${taka(adjustment)}',
              );
    return '''
<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=720"><title>${safe(number)}</title>
<style>
body{font-family:sans-serif;font-size:11px;color:#1f2937;margin:0;padding:12px}
h1{font-size:18px;margin:0}
.top{display:flex;justify-content:space-between;border-bottom:1px solid #d1d5db;padding:0 0 12px;margin-bottom:12px}
.n{text-align:right}
table{width:100%;border-collapse:collapse}
th{font-size:9px;text-align:left;color:#6b7280}
th,td{padding:6px 4px;border-bottom:1px solid #e5e7eb;vertical-align:top}
tr{page-break-inside:avoid}
.total td{font-size:14px;border:0}
</style></head><body>
<div class="top"><div><h1>ResellerBrain</h1>Dropshipper profit payout invoice</div>
<div class="n"><b>${safe(number)}</b><br>Issued ${shortDateTime(createdAt)}<br>${safe(statusLabel)}</div></div>
<div class="top"><div>Paid to<br><b>${safe(paidTo)}</b>${lines(paidToContacts)}</div>
<div class="n">Payment<br><b>${safe(method.isEmpty ? '—' : method)}</b>${lines(paymentLines)}</div></div>
<table><thead><tr><th>#</th><th>Order</th><th>Customer</th><th class="n">Collected</th><th class="n">Admin price</th><th class="n">Delivery</th><th class="n">COD fee</th><th class="n">Your profit</th></tr></thead>
<tbody>$rows$change<tr class="total"><td colspan="7" class="n">Total payout (${orders.length} orders)</td><td class="n"><b>${taka(total)}</b></td></tr></tbody></table>
${note.isEmpty ? '' : '<p><b>Note:</b> ${safe(note)}</p>'}
<p>$formula</p>
</body></html>''';
  }
}
