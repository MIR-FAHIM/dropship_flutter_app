import 'package:get/get.dart';

import '../controller/claude_controller.dart';
import '../repository/claude_repository.dart';

class ClaudeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const ClaudeRepository(), fenix: true);
    Get.lazyPut(() => ClaudeController(Get.find(), Get.find()), fenix: true);
  }
}
