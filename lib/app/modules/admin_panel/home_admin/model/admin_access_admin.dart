class AdminAccessAdmin {
  const AdminAccessAdmin({
    required this.status,
    required this.message,
    required this.isAdmin,
    required this.role,
    required this.userType,
    this.user,
  });

  factory AdminAccessAdmin.fromJson(Map<String, dynamic> json) {
    final data = _asMap(json['data']);
    final userJson = _asMap(data['user']);
    return AdminAccessAdmin(
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      isAdmin: data['is_admin'] == true || data['is_admin'] == 1,
      role: data['role']?.toString(),
      userType: data['user_type']?.toString(),
      user: userJson.isEmpty ? null : AdminIdentityAdmin.fromJson(userJson),
    );
  }

  final String status;
  final String message;
  final bool isAdmin;
  final String? role;
  final String? userType;
  final AdminIdentityAdmin? user;
}

class AdminIdentityAdmin {
  const AdminIdentityAdmin({
    this.id,
    this.name,
    this.businessName,
    this.email,
    this.phone,
    this.address,
    this.role,
    this.userType,
    this.balance,
    this.banned,
  });

  factory AdminIdentityAdmin.fromJson(Map<String, dynamic> json) {
    return AdminIdentityAdmin(
      id: _asInt(json['id']),
      name: json['name']?.toString(),
      businessName: json['business_name']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      role: json['role']?.toString(),
      userType: json['user_type']?.toString(),
      balance: _asDouble(json['balance']),
      banned: _asBool(json['banned']),
    );
  }

  final int? id;
  final String? name;
  final String? businessName;
  final String? email;
  final String? phone;
  final String? address;
  final String? role;
  final String? userType;
  final double? balance;
  final bool? banned;
}

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

int? _asInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value');

double? _asDouble(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value');

bool? _asBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  return value.toString() == '1' || value.toString().toLowerCase() == 'true';
}
