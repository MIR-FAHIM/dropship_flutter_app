import 'package:get/get.dart';

import '../controller/store_products_controller.dart';
import '../controller/stores_controller.dart';
import '../repository/stores_dropshipper_repository.dart';

class StoresDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const StoresDropshipperRepository(), fenix: true);
    Get.lazyPut(() => StoresController(Get.find(), Get.find()), fenix: true);
    Get.lazyPut(
      () => StoreProductsController(Get.find(), Get.find()),
      fenix: true,
    );
  }
}
