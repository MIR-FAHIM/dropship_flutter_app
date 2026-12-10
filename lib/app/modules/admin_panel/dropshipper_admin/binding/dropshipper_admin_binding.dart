import 'package:get/get.dart';

import '../controller/dropshipper_admin_controller.dart';

class DropshipperAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DropshipperAdminController>(DropshipperAdminController.create);
  }
}
