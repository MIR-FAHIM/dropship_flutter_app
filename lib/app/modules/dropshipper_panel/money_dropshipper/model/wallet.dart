import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

/// The amounts of the wallet, as the server counts them.
class Wallet {
  Wallet.fromJson(Map<String, dynamic> json)
    : balance = asNumber(json['balance']),
      available = asNumber(json['available_balance'] ?? json['balance']),
      reserved = asNumber(json['pending_reserved']),
      hireLocked = asNumber(json['hire_locked']),
      credit = asNumber(json['credit']),
      debit = asNumber(json['debit']);

  final num balance;

  /// What can be withdrawn now.
  final num available;

  /// Asked for in withdraw requests that are not paid yet.
  final num reserved;

  /// Promised to a running ad job.
  final num hireLocked;
  final num credit;
  final num debit;
}

class WithdrawRequest {
  WithdrawRequest.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      amount = asNumber(json['amount']),
      status = '${json['status'] ?? ''}'.toLowerCase(),
      bankId = asNumber(json['bank_id']).toInt(),
      bank = _bank(json),
      account = '${asMap(json['bank'])['account_no'] ?? ''}',
      reference = '${json['bank_reference'] ?? ''}'.trim(),
      note = '${json['note'] ?? ''}'.trim(),
      createdAt = json['created_at'];

  final int id;
  final num amount;

  /// pending, approved, transferred or rejected
  final String status;
  final int bankId;
  final String bank;
  final String account;
  final String reference;
  final String note;
  final dynamic createdAt;

  /// The payment method is a name, or the id of one: an id says nothing here.
  static String _bank(Map<String, dynamic> json) {
    final name = '${asMap(json['bank'])['bank_name'] ?? ''}'.trim();
    if (name.isNotEmpty) return name;
    final method = '${json['payment_method'] ?? ''}'.trim();
    return method.isEmpty || int.tryParse(method) != null ? 'Bank' : method;
  }
}

class WalletTransaction {
  WalletTransaction.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      amount = asNumber(json['amount']),
      isDebit = json['trx_type'] == 'debit',
      type = '${json['type'] ?? ''}',
      status = '${json['status'] ?? ''}'.toLowerCase(),
      source = '${json['source'] ?? ''}'.trim(),
      trx = '${json['trx_id'] ?? ''}'.trim(),
      note = '${json['note'] ?? ''}'.trim(),
      orderId = int.tryParse('${json['order_id']}'),
      _orderNumber = '${asMap(json['order'])['order_number'] ?? ''}',
      createdAt = json['created_at'];

  final int id;
  final num amount;
  final bool isDebit;
  final String type;
  final String status;
  final String source;
  final String trx;
  final String note;
  final int? orderId;
  final String _orderNumber;
  final dynamic createdAt;

  static const _labels = {
    'order_settlement': 'অর্ডার মুনাফা',
    'wallet_topup': 'ব্যালেন্স রিচার্জ',
    'order_advance': 'অগ্রিম ডেলিভারি ফি',
    'advance_refund': 'অগ্রিম ফেরত',
    'withdraw': 'উইথড্রয়াল',
    'courier_loss': 'কুরিয়ার ক্ষতিপূরণ',
    'return_charge': 'রিটার্ন চার্জ',
    'return_charge_undo': 'রিটার্ন চার্জ ফেরত',
    'hire_ads': 'অ্যাড জব: অ্যাড খরচ',
    'hire_fee': 'অ্যাড জব: সার্ভিস চার্জ',
    'penalty': 'পেনাল্টি',
  };

  /// Empty for a type the website has no name for either.
  String get label => _labels[type] ?? '';
  String get title => note.isNotEmpty
      ? note
      : type.isNotEmpty
      ? type
      : '—';
  String get orderNumber => _orderNumber.isEmpty ? '#$orderId' : _orderNumber;
}

/// A recharge the dropshipper sent; the admin checks its Trx ID.
class Recharge {
  Recharge.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      amount = asNumber(json['amount']),
      charge = asNumber(json['charge']),
      method = '${json['payment_method'] ?? ''}',
      trx = '${json['trx_id'] ?? ''}',
      isWaiting = json['status'] == 'pending',
      isRejected = json['status'] == 'rejected',
      createdAt = json['created_at'];

  final int id;
  final num amount;

  /// Paid on top of [amount]; does not go into the wallet.
  final num charge;
  final String method;
  final String trx;
  final bool isWaiting;
  final bool isRejected;
  final dynamic createdAt;
}
