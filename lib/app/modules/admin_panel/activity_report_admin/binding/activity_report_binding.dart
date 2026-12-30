import 'package:get/get.dart';

import '../controller/activity_report_controller.dart';

class ActivityReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ActivityReportController>(
      ActivityReportController.create,
      fenix: true,
    );
  }
}
