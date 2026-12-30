import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart' show taka;

/// Rounded to paisa, so sums do not end in 0.30000000000000004.
num toPaisa(num value) => (value * 100).round() / 100;

/// +৳120 or −৳35.5
String signedTaka(num value) => '${value < 0 ? '−' : '+'}${taka(value.abs())}';

/// Profit of a quick order. Same rule as the server, which keeps the paisa of
/// the fee (the website rounds it to a full taka).
class QuickOrderMath {
  const QuickOrderMath({
    required this.collection,
    required this.cost,
    required this.charge,
  });

  /// What the courier collects from the customer, delivery included.
  final num collection;
  final num cost;
  final num charge;

  num get codFee => toPaisa(collection * 0.01);
  num get profit => toPaisa(collection - cost - charge - codFee);
}

/// The deposit a new dropshipper keeps for each order until five are delivered.
class AdvanceRule {
  AdvanceRule.fromJson(Map<String, dynamic> json)
    : isNeeded = json['requires_advance'] == true,
      delivered = asNumber(json['completed_orders_count']).toInt(),
      deliveredNeeded = asNumber(json['min_orders_threshold'] ?? 5).toInt(),
      wallet = asNumber(json['available_wallet_balance']);

  final bool isNeeded;
  final int delivered;
  final int deliveredNeeded;
  final num wallet;

  /// The part of [amount] the wallet does not cover.
  num missing(num amount) => wallet >= amount ? 0 : toPaisa(amount - wallet);
}

/// What the page after an order shows.
typedef PlacedOrder = ({
  int id,
  String number,
  num total,
  num advance,
  bool advancePaid,
});

/// [typed] with the thana and district at the end, once each:
/// "House 12, dhaka" → "House 12, Mirpur, Dhaka".
String fullAddress(String typed, String thana, String district) {
  var base = typed.trim();
  final names = [
    thana.trim(),
    district.trim(),
  ].where((name) => name.isNotEmpty).toList();
  if (base.isEmpty || names.isEmpty) return base;
  final suffix = names.join(', ');
  if (base.toLowerCase().endsWith(suffix.toLowerCase())) return base;
  String trimmed(String text) => text.replaceFirst(RegExp(r'[\s,]+$'), '');
  base = trimmed(base);
  for (final name in names.reversed) {
    base = trimmed(
      base.replaceFirst(
        RegExp('[,\\s]+${RegExp.escape(name)}\\s*\$', caseSensitive: false),
        '',
      ),
    );
  }
  return '$base, $suffix';
}
