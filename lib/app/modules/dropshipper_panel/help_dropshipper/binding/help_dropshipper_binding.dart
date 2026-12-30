import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../controller/learning_controller.dart';
import '../controller/notices_controller.dart';
import '../controller/notifications_controller.dart';
import '../controller/support_controller.dart';
import '../repository/help_dropshipper_repository.dart';

class HelpDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    HelpDropshipperRepository repository() => Get.find();
    RootDropshipperController root() => Get.find();

    Get.lazyPut(() => const HelpDropshipperRepository(), fenix: true);
    Get.lazyPut(
      () => NotificationsController(repository(), root()),
      fenix: true,
    );
    Get.lazyPut(() => NoticesController(repository(), root()), fenix: true);
    Get.lazyPut(() => SupportController(repository(), root()), fenix: true);
    Get.lazyPut(() => LearningController(root()), fenix: true);
  }
}
