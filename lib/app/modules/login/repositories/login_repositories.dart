import '../../../api_providers/json_api.dart';
import '../models/login_identifier.dart';

class LoginRepositories {
  const LoginRepositories([this._api = const JsonApi()]);

  final JsonApi _api;

  Future<ApiReply> userLogin(
    LoginIdentifier identifier,
    String password, {
    required String deviceToken,
  }) => _api.send(
    'POST',
    'auth/login',
    auth: false,
    body: {
      identifier.key: identifier.value,
      // Only matters when several accounts share this phone number.
      if (identifier.key == 'phone') 'account_type': 'dropshipper',
      'password': password,
      'device_token': deviceToken,
    },
  );
}
