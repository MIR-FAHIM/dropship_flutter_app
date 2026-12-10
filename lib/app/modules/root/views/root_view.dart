import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/custom_widget/logout_button.dart';

class RootView extends StatelessWidget {
  const RootView({super.key});

  @override
  Widget build(BuildContext context) {
    return PanelPlaceholderScaffold(
      title: 'Welcome'.tr,
      message:
          'This account type does not have a panel in the app yet. '
                  'Log out to sign in with another account.'
              .tr,
    );
  }
}
