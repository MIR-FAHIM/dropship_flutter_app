import 'package:get/get.dart';

import '../controller/take_care_controller.dart';
import '../controller/take_care_form_controller.dart';
import '../repository/take_care_repository.dart';

class TakeCareBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const TakeCareRepository(), fenix: true);
    Get.lazyPut(
      () => TakeCareFormController(Get.find<TakeCareRepository>()),
      fenix: true,
    );
    Get.lazyPut(
      () => TakeCareController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
  }
}
