import 'package:get/get.dart';

import '../controller/partnership_controller.dart';
import '../repository/partnership_repository.dart';

class PartnershipBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const PartnershipRepository(), fenix: true);
    Get.lazyPut(
      () => PartnershipController(Get.find(), Get.find()),
      fenix: true,
    );
  }
}
