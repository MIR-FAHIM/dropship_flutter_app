import 'package:get/get.dart';

import '../controller/app_version_admin_controller.dart';

class AppVersionAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppVersionAdminController>(
      AppVersionAdminController.create,
      fenix: true,
    );
  }
}
