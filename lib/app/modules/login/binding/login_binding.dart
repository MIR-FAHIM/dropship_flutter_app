import 'package:get/get.dart';

import '../../../api_providers/api_manager.dart';
import '../controller/login_controller.dart';
import '../repositories/login_repositories.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoginRepositories(APIManager()));
    Get.lazyPut(() => LoginController(Get.find<LoginRepositories>()));
  }
}
