import 'package:get/get.dart';

import '../../common/photo_picker.dart';
import '../controller/my_store_controller.dart';
import '../controller/page_design_controller.dart';
import '../controller/product_page_card_controller.dart';
import '../controller/store_orders_controller.dart';
import '../controller/store_page_form_controller.dart';
import '../controller/store_pages_controller.dart';
import '../controller/store_profile_controller.dart';
import '../repository/my_store_repository.dart';

class MyStoreBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const MyStoreRepository(), fenix: true);
    Get.lazyPut(() => const PhotoPicker(), fenix: true);
    Get.lazyPut(() => MyStoreController(Get.find()), fenix: true);
    Get.lazyPut(
      () => StoreProfileController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => StorePagesController(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => StorePageFormController(Get.find()), fenix: true);
    Get.lazyPut(
      () => ProductPageCardController(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => PageDesignController(Get.find()), fenix: true);
    Get.lazyPut(
      () => StoreOrdersController(Get.find(), Get.find()),
      fenix: true,
    );
  }
}
