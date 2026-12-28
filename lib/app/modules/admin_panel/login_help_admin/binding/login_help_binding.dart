import 'package:get/get.dart';

import '../controller/login_help_controller.dart';

class LoginHelpBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginHelpController>(LoginHelpController.create, fenix: true);
  }
}
