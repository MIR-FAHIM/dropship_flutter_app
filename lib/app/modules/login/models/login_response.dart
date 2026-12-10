import '../../../services/auth_service.dart';

class LoginResponse {
  LoginResponse.fromJson(this._json);

  final Map<String, dynamic> _json;

  String get message => _json['message']?.toString() ?? 'Login failed';

  AuthSession? get session {
    if (_json['status'] != 'success') return null;
    final data = _json['data'];
    if (data is! Map<String, dynamic>) return null;
    final token = data['token'];
    if (token is! String || token.isEmpty) return null;

    return AuthSession.fromJson({
      ...data,
      'user': data['user'] is Map<String, dynamic>
          ? data['user']
          : <String, dynamic>{},
    });
  }
}
