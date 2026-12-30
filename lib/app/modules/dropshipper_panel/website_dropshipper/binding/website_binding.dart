import 'package:get/get.dart';

import '../controller/ecommerce_controller.dart';
import '../controller/website_controller.dart';
import '../repository/website_repository.dart';

class WebsiteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const WebsiteRepository(), fenix: true);
    Get.lazyPut(() => WebsiteController(Get.find(), Get.find()), fenix: true);
    Get.lazyPut(() => EcommerceController(Get.find(), Get.find()), fenix: true);
  }
}
