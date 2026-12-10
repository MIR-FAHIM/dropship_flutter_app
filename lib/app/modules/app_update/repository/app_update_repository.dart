import '../../../api_providers/api_manager.dart';
import '../../../api_providers/api_url.dart';

class AppUpdateRepository {
  AppUpdateRepository(this._manager);

  final APIManager _manager;

  Future<dynamic> check({required String platform, required int build}) {
    final uri = Uri.parse('${ApiClient.baseUrl}api/app-version/check').replace(
      queryParameters: {'platform': platform, 'build': '$build'},
    );
    return _manager.getWithHeader(uri.toString(), const {
      'Accept': 'application/json',
    });
  }
}
