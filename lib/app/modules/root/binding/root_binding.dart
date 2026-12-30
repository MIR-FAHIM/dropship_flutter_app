import 'package:get/get.dart';

import '../../admin_panel/activity_report_admin/binding/activity_report_binding.dart';
import '../../admin_panel/app_version_admin/binding/app_version_admin_binding.dart';
import '../../admin_panel/home_admin/binding/home_admin_binding.dart';
import '../../admin_panel/lead_admin/binding/lead_admin_binding.dart';
import '../../admin_panel/login_help_admin/binding/login_help_binding.dart';
import '../../admin_panel/dropshipper_admin/binding/dropshipper_admin_binding.dart';
import '../../admin_panel/order_admin/binding/order_admin_binding.dart';
import '../../admin_panel/potential_dropshippers_admin/binding/potential_dropshippers_binding.dart';
import '../../admin_panel/profile_admin/binding/profile_admin_binding.dart';
import '../../admin_panel/support_ticket_admin/binding/support_ticket_admin_binding.dart';
import '../../admin_panel/wa_template_admin/binding/wa_template_admin_binding.dart';
import '../controller/root_controller.dart';

class RootBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RootController>(() => RootController());
    HomeAdminBinding().dependencies();
    DropshipperAdminBinding().dependencies();
    PotentialDropshippersBinding().dependencies();
    OrderAdminBinding().dependencies();
    ProfileAdminBinding().dependencies();
    AppVersionAdminBinding().dependencies();
    LeadAdminBinding().dependencies();
    SupportTicketAdminBinding().dependencies();
    LoginHelpBinding().dependencies();
    WaTemplateAdminBinding().dependencies();
    ActivityReportBinding().dependencies();
  }
}
