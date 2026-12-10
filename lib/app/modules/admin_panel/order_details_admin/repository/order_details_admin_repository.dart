import '../../../../api_providers/api_manager.dart';
import '../../../../api_providers/api_url.dart';

class OrderDetailsAdminRepository {
  OrderDetailsAdminRepository(this._manager);

  final APIManager _manager;

  Future<dynamic> getOrderDetails(int orderId, String token) {
    return _manager.getWithHeader(
      '${ApiClient.baseUrl}api/orders/details/$orderId',
      {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
  }
}
