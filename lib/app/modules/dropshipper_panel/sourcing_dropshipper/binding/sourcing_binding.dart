import 'package:get/get.dart';

import '../../common/photo_picker.dart';
import '../controller/sourcing_controller.dart';
import '../controller/sourcing_form_controller.dart';
import '../repository/sourcing_repository.dart';

class SourcingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const SourcingRepository(), fenix: true);
    Get.lazyPut(() => const PhotoPicker(), fenix: true);
    Get.lazyPut(() => SourcingController(Get.find(), Get.find()), fenix: true);
    Get.lazyPut(
      () => SourcingFormController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
  }
}
