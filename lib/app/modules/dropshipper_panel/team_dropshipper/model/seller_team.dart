import '../../../../api_providers/json_api.dart';
import '../../common/bangla.dart';

/// The dropshipper's own code and how big their team is.
class SellerTeam {
  SellerTeam.fromJson(Map<String, dynamic> json)
    : code = '${json['seller_code'] ?? ''}',
      verified = json['verified'] == true,
      codeBlocked = json['code_blocked'] == true,
      delivered = asNumber(json['delivered_orders']).toInt(),
      toVerify = asNumber(json['orders_to_verify']).toInt(),
      ordersLeft = asNumber(json['orders_left']).toInt(),
      upline = '${asMap(json['upline'])['name'] ?? ''}',
      size = asNumber(json['team_size']).toInt(),
      levels = {
        for (final row in asRows(json['levels']))
          asNumber(row['level']).toInt(): asNumber(row['members']).toInt(),
      };

  /// Empty when they have none.
  final String code;
  final bool verified;
  final bool codeBlocked;
  final int delivered;

  /// Delivered orders that make a verified seller.
  final int toVerify;
  final int ordersLeft;

  /// Whose team they are in, or empty.
  final String upline;
  final int size;

  /// Level → how many sellers.
  final Map<int, int> levels;

  static const levelNames = {
    1: '১ম লেভেল',
    2: '২য় লেভেল',
    3: '৩য় লেভেল',
    4: '৪র্থ লেভেল',
  };
}

class TeamMember {
  TeamMember.fromJson(Map<String, dynamic> json)
    : id = asNumber(json['id']).toInt(),
      name = '${json['name'] ?? '?'}',
      phone = '${json['phone'] ?? ''}',
      via = '${json['via'] ?? ''}',
      joined = banglaDate(json['joined_at']),
      delivered = asNumber(json['delivered_orders']).toInt(),
      verified = json['verified'] == true,
      active = json['active'] != false;

  final int id;
  final String name;

  /// Partly hidden by the server, and only for level 1.
  final String phone;

  /// The member who brought them, for level 2 and up.
  final String via;
  final String joined;
  final int delivered;
  final bool verified;
  final bool active;
}
