import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../controller/order_details_controller.dart';
import '../controller/order_list_controller.dart';
import '../controller/order_tracking_controller.dart';
import '../controller/pay_deposit_controller.dart';
import '../repository/orders_dropshipper_repository.dart';

class OrdersDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    OrdersDropshipperRepository repository() => Get.find();
    RootDropshipperController root() => Get.find();

    Get.lazyPut(() => const OrdersDropshipperRepository(), fenix: true);
    Get.lazyPut(() => OrderListController(repository(), root()), fenix: true);
    Get.lazyPut(
      () => OrderDetailsController(repository(), Get.find(), root()),
      fenix: true,
    );
    Get.lazyPut(
      () => PayDepositController(repository(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => OrderTrackingController(repository(), root()),
      fenix: true,
    );
  }
}
