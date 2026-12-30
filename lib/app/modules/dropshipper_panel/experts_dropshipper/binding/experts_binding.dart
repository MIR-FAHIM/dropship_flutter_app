import 'package:get/get.dart';

import '../controller/experts_controller.dart';
import '../controller/hire_details_controller.dart';
import '../controller/hire_form_controller.dart';
import '../controller/my_hires_controller.dart';
import '../repository/experts_repository.dart';

/// Hire Experts and My Hires.
class ExpertsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const ExpertsRepository(), fenix: true);
    Get.lazyPut(() => ExpertsController(Get.find(), Get.find()), fenix: true);
    Get.lazyPut(() => HireFormController(Get.find(), Get.find()), fenix: true);
    Get.lazyPut(() => MyHiresController(Get.find(), Get.find()), fenix: true);
    Get.lazyPut(
      () => HireDetailsController(Get.find(), Get.find()),
      fenix: true,
    );
  }
}
