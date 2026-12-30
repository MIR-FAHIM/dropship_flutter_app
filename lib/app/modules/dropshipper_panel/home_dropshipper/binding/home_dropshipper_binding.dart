import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../controller/home_dropshipper_controller.dart';
import '../repository/home_dropshipper_repository.dart';

class HomeDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const HomeDropshipperRepository(), fenix: true);
    Get.lazyPut(
      () => HomeDropshipperController(
        Get.find<HomeDropshipperRepository>(),
        Get.find<RootDropshipperController>(),
      ),
      fenix: true,
    );
  }
}
