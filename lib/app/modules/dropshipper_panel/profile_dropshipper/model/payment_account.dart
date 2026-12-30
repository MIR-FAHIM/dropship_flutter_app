import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

/// bKash, Nagad, Bank…
class PaymentMethod {
  PaymentMethod.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = '${json['name'] ?? ''}',
      type = '${json['type'] ?? ''}',
      isActive = !const {'0', 'false'}.contains('${json['is_active']}');

  final int id;
  final String name;
  final String type;
  final bool isActive;

  bool get isBank =>
      type.toLowerCase() == 'bank' || name.toLowerCase().contains('bank');
}

/// Where a withdrawal is paid.
class PaymentAccount {
  PaymentAccount.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      methodId = asNumber(json['payment_method_id']).toInt(),
      methodName = '${asMap(json['payment_method'])['name'] ?? ''}',
      isBank =
          '${json['type'] ?? ''}'.toLowerCase() == 'bank' ||
          PaymentMethod.fromJson(asMap(json['payment_method'])).isBank,
      bankName = '${json['bank_name'] ?? ''}',
      holder = '${json['acc_name'] ?? ''}',
      number = '${json['account_no'] ?? ''}',
      branch = '${json['branch'] ?? ''}',
      route = '${json['route'] ?? ''}',
      isActive = json['is_active'] == true || json['is_active'] == 1;

  final int id;
  final int methodId;
  final String methodName;
  final bool isBank;
  final String bankName;
  final String holder;
  final String number;
  final String branch;
  final String route;
  final bool isActive;

  String get title => bankName.isEmpty ? methodName : bankName;
}
