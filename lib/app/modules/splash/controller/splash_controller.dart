import 'dart:async';

import 'package:get/get.dart';

import '../../../api_providers/api_manager.dart';
import '../../../api_providers/api_url.dart';
import '../../../api_providers/custom_exceptions.dart';
import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';
import '../../app_update/service/app_update_service.dart';

class SplashscreenController extends GetxController {
  Timer? _timer;

  @override
  void onReady() {
    super.onReady();
    _timer = Timer(const Duration(seconds: 2), () => unawaited(_route()));
  }

  Future<void> _route() async {
    final authService = Get.isRegistered<AuthService>()
        ? Get.find<AuthService>()
        : null;

    var loggedIn = authService?.isAuth ?? false;
    if (loggedIn) {
      loggedIn = await _storedTokenStillValid(authService!);
      // The session-expired handler has already opened the login screen.
      if (!loggedIn || isClosed) return;
    }

    if (loggedIn) {
      Get.offAllNamed(
        Routes.forUserType(authService!.currentUser.value.userType),
      );
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
    // Runs after navigation so the update dialog sits on the first real
    // screen; it never delays or blocks startup.
    if (Get.isRegistered<AppUpdateService>()) {
      unawaited(Get.find<AppUpdateService>().checkForUpdate());
    }
  }

  /// Asks the API whether the stored token still works. A rejected token
  /// goes through the app-wide session-expired handler (clears storage and
  /// opens login). Network or server trouble keeps the user signed in so the
  /// app still opens offline; screens show their own error states.
  Future<bool> _storedTokenStillValid(AuthService authService) async {
    final token = authService.currentUser.value.token;
    if (token == null || token.isEmpty) return false;
    try {
      await APIManager()
          .getWithHeader('${ApiClient.baseUrl}api/auth/tokens', {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          })
          .timeout(const Duration(seconds: 8));
      return true;
    } on SessionExpiredException {
      return false;
    } catch (_) {
      return true;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
