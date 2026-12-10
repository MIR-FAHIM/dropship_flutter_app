import 'package:get/get.dart';

import '../controller/order_admin_controller.dart';

class OrderAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderAdminController>(OrderAdminController.create);
  }
}
