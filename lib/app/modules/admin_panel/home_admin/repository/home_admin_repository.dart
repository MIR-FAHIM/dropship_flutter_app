import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';

class HomeAdminRepository {
  HomeAdminRepository(this._manager);

  final APIManager _manager;

  Future<dynamic> checkAdmin(String token) {
    return _manager.getWithHeader(
      '${ApiClient.baseUrl}api/auth/check-admin',
      _headers(token),
    );
  }

  Future<dynamic> getDashboard(String token, {int days = 30}) {
    return _manager.getWithHeader(
      '${ApiClient.baseUrl}api/reports/dashboard?days=$days',
      _headers(token),
    );
  }

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  };
}
