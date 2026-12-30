import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../controller/add_to_cart_controller.dart';
import '../controller/cart_controller.dart';
import '../controller/checkout_controller.dart';
import '../controller/quick_order_controller.dart';
import '../repository/checkout_dropshipper_repository.dart';

class CheckoutDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    CheckoutDropshipperRepository repository() => Get.find();
    RootDropshipperController root() => Get.find();

    Get.lazyPut(() => const CheckoutDropshipperRepository(), fenix: true);
    Get.lazyPut(() => CartController(repository(), root()), fenix: true);
    Get.lazyPut(() => AddToCartController(Get.find()), fenix: true);
    Get.lazyPut(
      () => QuickOrderController(repository(), root(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => CheckoutController(repository(), root(), Get.find(), Get.find()),
      fenix: true,
    );
  }
}
