import '../../../api_providers/api_manager.dart';
import '../../../api_providers/api_url.dart';

class LoginRepositories {
  LoginRepositories(this._manager);

  final APIManager _manager;

  Future<dynamic> userLogin(
    String identifier,
    String pass, {
    required String deviceToken,
  }) async {
    final trimmedIdentifier = identifier.trim();
    final credentialKey = trimmedIdentifier.contains('@') ? 'email' : 'phone';
    return _manager.postJson(ApiClient.login, {
      credentialKey: trimmedIdentifier,
      'password': pass,
      'device_token': deviceToken,
    });
  }
}
