import 'package:get/get.dart';

import '../controller/wa_template_admin_controller.dart';

class WaTemplateAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<WaTemplateAdminController>(
      WaTemplateAdminController.create,
      fenix: true,
    );
  }
}
