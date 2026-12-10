import 'package:get/get.dart';

import '../controller/ecommerce_lead_admin_controller.dart';
import '../controller/lead_admin_controller.dart';

class LeadAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeadAdminController>(LeadAdminController.create, fenix: true);
    Get.lazyPut<EcommerceLeadAdminController>(
      EcommerceLeadAdminController.create,
      fenix: true,
    );
  }
}
