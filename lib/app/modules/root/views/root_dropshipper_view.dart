import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/custom_widget/logout_button.dart';
import '../controller/root_controller.dart';

class RootDropshipperView extends GetView<RootController> {
  const RootDropshipperView({super.key});

  @override
  Widget build(BuildContext context) {
    return PanelPlaceholderScaffold(
      title: 'Dropshipper'.tr,
      message: 'The dropshipper panel is coming soon to the app.'.tr,
    );
  }
}
