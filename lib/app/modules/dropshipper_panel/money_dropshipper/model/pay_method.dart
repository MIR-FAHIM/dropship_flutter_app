import '../../common/bangla.dart';
import '../../common/mobile_payment.dart';

/// A way to pay for a recharge, with the charge an admin set for it. The charge
/// comes on top of the recharge and never goes into the wallet.
class PayMethod {
  const PayMethod(this.key, this.name) : isFixed = false, value = 0, payTo = '';

  PayMethod.fromJson(Map<String, dynamic> json)
    : key = '${json['method'] ?? ''}',
      name = '${json['name'] ?? ''}',
      isFixed = json['type'] == 'fixed',
      value = asNumber(json['value']),
      payTo = '${json['pay_to'] ?? ''}'.trim();

  /// Until the server's list is here: the three we always had, no charge.
  static final basic = [
    for (final MapEntry(:key, :value) in MobilePayment.methods.entries)
      PayMethod(key, value),
  ];

  final String key;
  final String name;

  /// [value] is taka, not a percent.
  final bool isFixed;
  final num value;

  /// Where to send the money. Empty: our bKash number.
  final String payTo;

  /// "2%", or empty for a fixed charge.
  String get percent {
    if (isFixed || value <= 0) return '';
    final text = value.toStringAsFixed(2);
    return '${text.replaceFirst(RegExp(r'\.?0+$'), '')}%';
  }

  /// The same sum as the server's; it refuses another one.
  num chargeOf(num amount) =>
      ((isFixed ? value : amount * value / 100) * 100 + 1e-6).round() / 100;
}
