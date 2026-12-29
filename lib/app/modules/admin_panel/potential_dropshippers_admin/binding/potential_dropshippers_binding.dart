import 'package:get/get.dart';

import '../controller/potential_dropshippers_controller.dart';

class PotentialDropshippersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PotentialDropshippersController>(
      PotentialDropshippersController.create,
      fenix: true,
    );
  }
}
