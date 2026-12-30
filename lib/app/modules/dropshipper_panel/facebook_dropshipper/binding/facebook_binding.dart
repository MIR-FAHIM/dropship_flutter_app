import 'package:get/get.dart';

import '../controller/facebook_choose_controller.dart';
import '../controller/facebook_history_controller.dart';
import '../controller/facebook_pages_controller.dart';
import '../controller/facebook_post_controller.dart';
import '../repository/facebook_repository.dart';

class FacebookBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const FacebookRepository(), fenix: true);
    Get.lazyPut(
      () => FacebookPagesController(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => FacebookChooseController(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => FacebookHistoryController(Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => FacebookPostController(Get.find(), Get.find()),
      fenix: true,
    );
  }
}
