import 'package:get/get.dart';

import '../controller/comments_controller.dart';
import '../controller/content_controller.dart';
import '../controller/share_page_controller.dart';
import '../repository/content_repository.dart';

class ContentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const ContentRepository(), fenix: true);
    Get.lazyPut(
      () => ContentController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => CommentsController(Get.find()), fenix: true);
    Get.lazyPut(() => SharePageController(Get.find(), Get.find()), fenix: true);
  }
}
