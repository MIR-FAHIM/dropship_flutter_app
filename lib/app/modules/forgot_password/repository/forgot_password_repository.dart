import '../../../api_providers/json_api.dart';

/// Password reset with a 6-digit code sent by email, same as the website.
class ForgotPasswordRepository {
  const ForgotPasswordRepository([this._api = const JsonApi()]);

  final JsonApi _api;

  Future<ApiReply> sendCode(String email) =>
      _api.send('POST', 'forgot-password', auth: false, body: {'email': email});

  Future<ApiReply> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String confirmation,
  }) => _api.send(
    'POST',
    'reset-password',
    auth: false,
    body: {
      'email': email,
      'otp': otp,
      'password': password,
      'password_confirmation': confirmation,
    },
  );
}
