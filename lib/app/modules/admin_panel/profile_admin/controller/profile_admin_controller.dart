import 'package:get/get.dart';

import '../../../../api_providers/api_manager.dart';
import '../../../../routes/app_pages.dart';
import '../../../../services/auth_service.dart';
import '../model/profile_admin_model.dart';
import '../repository/profile_admin_repository.dart';

class ProfileAdminController extends GetxController {
  ProfileAdminController({
    required ProfileAdminRepository repository,
    required AuthService authService,
  }) : _repository = repository,
       _authService = authService;

  final ProfileAdminRepository _repository;
  final AuthService _authService;

  final profile = Rxn<ProfileAdminModel>();
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    final user = _authService.currentUser.value;
    final id = user.id;
    final token = user.token;

    if (id == null || token == null || token.isEmpty) {
      errorMessage.value = 'Your login session is missing a user ID or token.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final response = await _repository.getUserDetails(id, token);
      if (response is! Map) {
        throw const FormatException('Unexpected profile response.');
      }

      final responseMap = Map<String, dynamic>.from(response);
      if (responseMap['status'] != 'success') {
        errorMessage.value =
            responseMap['message']?.toString() ?? 'Unable to load profile.';
        return;
      }

      final data = responseMap['data'];
      if (data is! Map) {
        throw const FormatException('Profile data is missing.');
      }
      profile.value = ProfileAdminModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (error) {
      errorMessage.value = error.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.removeCurrentUser(true);
    Get.offAllNamed(Routes.LOGIN);
  }

  factory ProfileAdminController.create() {
    return ProfileAdminController(
      repository: ProfileAdminRepository(APIManager()),
      authService: Get.find<AuthService>(),
    );
  }
}
