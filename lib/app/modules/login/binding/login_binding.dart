import 'package:get/get.dart';

import '../controller/login_controller.dart';
import '../repositories/login_repositories.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const LoginRepositories());
    Get.lazyPut(() => LoginController(Get.find<LoginRepositories>()));
  }
}
