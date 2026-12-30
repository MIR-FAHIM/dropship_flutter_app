import 'dart:async';

import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';
import '../../../services/session_service.dart';
import '../../app_update/service/app_update_service.dart';

class SplashscreenController extends GetxController {
  final _auth = Get.find<AuthService>();
  Timer? _timer;

  @override
  void onReady() {
    super.onReady();
    _timer = Timer(const Duration(seconds: 2), () => unawaited(_route()));
  }

  Future<void> _route() async {
    final signedIn = _auth.isAuth;
    if (signedIn) {
      // A rejected token or an inactive account signs out in here and opens the
      // login page. Slow or no internet keeps the user signed in; the check
      // still finishes behind the first page.
      await Get.find<SessionService>()
          .check(force: true)
          .timeout(const Duration(seconds: 8), onTimeout: () {});
    }
    if (!signedIn || _auth.isAuth) {
      Get.offAllNamed(
        signedIn
            ? Routes.forUserType(_auth.currentUser.value.userType)
            : Routes.LOGIN,
      );
    }
    // After navigation, so the update message sits on the first real page. Also
    // for people who are not signed in: they may need the update to sign in.
    unawaited(Get.find<AppUpdateService>().checkForUpdate());
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
