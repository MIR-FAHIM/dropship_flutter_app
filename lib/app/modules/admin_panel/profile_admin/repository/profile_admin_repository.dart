import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';

class ProfileAdminRepository {
  ProfileAdminRepository(this._manager);

  final APIManager _manager;

  Future<dynamic> getUserDetails(int id, String token) {
    final url = '${ApiClient.baseUrl}api/users/details/$id';
    return _manager.getWithHeader(url, {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });
  }
}
