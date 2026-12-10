import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/custom_widget/logout_button.dart';
import '../controller/root_controller.dart';

class RootSupplierView extends GetView<RootController> {
  const RootSupplierView({super.key});

  @override
  Widget build(BuildContext context) {
    return PanelPlaceholderScaffold(
      title: 'Supplier'.tr,
      message: 'The supplier panel is coming soon to the app.'.tr,
    );
  }
}
