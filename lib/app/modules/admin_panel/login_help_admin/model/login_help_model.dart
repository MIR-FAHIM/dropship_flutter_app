/// One person who typed a wrong password and has not signed in since
/// (`GET support-tickets/login-help`).
class LoginHelpPerson {
  const LoginHelpPerson({
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    required this.userType,
    required this.isActive,
    required this.attempts,
    this.lastFailedAt,
    this.messagedAt,
    this.messagedBy = '',
    this.passwordResetAt,
  });

  factory LoginHelpPerson.fromJson(Map<String, dynamic> json) {
    String text(String key) => json[key]?.toString() ?? '';
    int number(String key) => int.tryParse(text(key)) ?? 0;
    return LoginHelpPerson(
      userId: number('user_id'),
      name: text('name'),
      phone: text('phone'),
      email: text('email'),
      userType: text('user_type'),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      attempts: number('attempts'),
      lastFailedAt: DateTime.tryParse(text('last_failed_at')),
      messagedAt: DateTime.tryParse(text('messaged_at')),
      messagedBy: text('messaged_by'),
      passwordResetAt: DateTime.tryParse(text('password_reset_at')),
    );
  }

  final int userId;
  final String name;
  final String phone;
  final String email;
  final String userType;

  /// When false, even the right password does not let them in.
  final bool isActive;
  final int attempts;
  final DateTime? lastFailedAt;
  final DateTime? messagedAt;
  final String messagedBy;
  final DateTime? passwordResetAt;

  bool get isMessaged => messagedAt != null;
  bool get isDropshipper => userType == 'dropshipper';
  String get displayName => name.isEmpty ? '#$userId' : name;
  String get contact => [phone, email].where((v) => v.isNotEmpty).join(' · ');
  String get typeLabel =>
      userType.isEmpty ? 'User' : userType[0].toUpperCase() + userType.substring(1);

  bool matches(String needle) =>
      '$name $phone $email $userId'.toLowerCase().contains(needle);
}
