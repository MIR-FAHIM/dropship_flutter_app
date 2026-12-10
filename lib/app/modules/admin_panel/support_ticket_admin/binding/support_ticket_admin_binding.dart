import 'package:get/get.dart';

import '../controller/support_ticket_admin_controller.dart';

class SupportTicketAdminBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SupportTicketAdminController>(
      SupportTicketAdminController.create,
      fenix: true,
    );
  }
}
