import 'package:get/get.dart';

import '../../../../api_providers/api_manager.dart';
import '../../../../services/auth_service.dart';
import '../../../root/controller/root_controller.dart';
import '../model/admin_access_admin.dart';
import '../model/dashboard_admin.dart';
import '../repository/home_admin_repository.dart';

class HomeAdminController extends GetxController {
  HomeAdminController({
    required HomeAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  final HomeAdminRepository _repository;
  final AuthService _authService;

  final isLoading = false.obs;
  final errorMessage = RxnString();
  final adminAccess = Rxn<AdminAccessAdmin>();
  final dashboard = Rxn<DashboardAdmin>();
  final showGrowthWeek = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  void toggleGrowthPeriod(bool showWeek) {
    showGrowthWeek.value = showWeek;
  }

  void navigateToTab(int tabIndex) {
    if (Get.isRegistered<RootController>()) {
      Get.find<RootController>().selectAdminTab(tabIndex);
    }
  }

  Future<void> loadDashboard() async {
    final token = _authService.currentUser.value.token;
    if (token == null || token.isEmpty) {
      errorMessage.value = 'Your login session is missing an access token.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final accessResponse = await _repository.checkAdmin(token);
      final accessJson = _responseMap(accessResponse);
      final access = AdminAccessAdmin.fromJson(accessJson);
      adminAccess.value = access;
      if (access.status != 'success' || !access.isAdmin) {
        errorMessage.value = access.message.isNotEmpty
            ? access.message
            : 'This account does not have admin access.';
        return;
      }

      final dashboardResponse = await _repository.getDashboard(token, days: 30);
      final dashboardJson = _responseMap(dashboardResponse);
      if (dashboardJson['status'] != 'success') {
        errorMessage.value =
            dashboardJson['message']?.toString() ??
            'Unable to load dashboard metrics.';
        return;
      }

      final data = dashboardJson['data'];
      if (data is! Map) {
        throw const FormatException('Dashboard metrics are missing.');
      }
      dashboard.value = DashboardAdmin.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, dynamic> _responseMap(dynamic response) {
    if (response is! Map) {
      throw const FormatException('Unexpected API response.');
    }
    return Map<String, dynamic>.from(response);
  }

  factory HomeAdminController.create() {
    return HomeAdminController(
      repository: HomeAdminRepository(APIManager()),
      authService: Get.find<AuthService>(),
    );
  }
}
