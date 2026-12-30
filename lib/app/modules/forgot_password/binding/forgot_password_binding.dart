import 'package:get/get.dart';

import '../controller/forgot_password_controller.dart';
import '../repository/forgot_password_repository.dart';

class ForgotPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const ForgotPasswordRepository());
    Get.lazyPut(
      () => ForgotPasswordController(Get.find<ForgotPasswordRepository>()),
    );
  }
}
