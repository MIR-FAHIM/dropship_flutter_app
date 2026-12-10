import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/Color.dart';
import '../../../common/ui.dart';
import '../controller/splash_controller.dart';

class SplashscreenView extends GetView<SplashscreenController> {
  const SplashscreenView({super.key});

  @override
  Widget build(BuildContext context) {
    // Resolve the route's lazy controller so it can schedule navigation.
    controller;
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Icon(
              Icons.local_shipping_outlined,
              size: 100,
              color: AppColors.primaryColor,
            ),
          ),
          Positioned(
            bottom: 10,
            right: 0,
            left: 0,
            child: Ui.customLoaderSplash(),
          ),
        ],
      ),
    );
  }
}
