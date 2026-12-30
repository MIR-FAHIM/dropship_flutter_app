import 'package:get/get.dart';

import '../controller/team_dropshipper_controller.dart';
import '../repository/team_dropshipper_repository.dart';

class TeamDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const TeamDropshipperRepository(), fenix: true);
    Get.lazyPut(
      () => TeamDropshipperController(Get.find(), Get.find()),
      fenix: true,
    );
  }
}
