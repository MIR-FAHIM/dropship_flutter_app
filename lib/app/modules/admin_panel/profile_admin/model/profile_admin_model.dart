class ProfileAdminModel {
  const ProfileAdminModel({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.address,
    this.userType,
    this.role,
    this.banned,
  });

  factory ProfileAdminModel.fromJson(Map<String, dynamic> json) {
    return ProfileAdminModel(
      id: json['id'],
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      userType: json['user_type']?.toString(),
      role: json['role']?.toString(),
      banned: json['banned'],
    );
  }

  final dynamic id;
  final String? name;
  final String? email;
  final String? phone;
  final String? address;
  final String? userType;
  final String? role;
  final dynamic banned;
}
