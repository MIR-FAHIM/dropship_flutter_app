import 'package:get/get.dart';

import '../controller/order_details_admin_controller.dart';

class OrderDetailsAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderDetailsAdminController>(
      OrderDetailsAdminController.create,
    );
  }
}
