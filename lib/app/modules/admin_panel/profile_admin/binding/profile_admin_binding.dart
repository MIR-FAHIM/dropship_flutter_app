import 'package:get/get.dart';

import '../controller/profile_admin_controller.dart';

class ProfileAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileAdminController>(ProfileAdminController.create);
  }
}
