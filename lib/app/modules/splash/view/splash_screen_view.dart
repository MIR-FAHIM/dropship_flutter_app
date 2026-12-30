import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/ui.dart';
import '../controller/splash_controller.dart';

class SplashscreenView extends GetView<SplashscreenController> {
  const SplashscreenView({super.key});

  @override
  Widget build(BuildContext context) {
    // Resolve the route's lazy controller so it can schedule navigation.
    controller;
    return Scaffold(
      // Always dark, like Android's own splash (splash_background).
      backgroundColor: const Color(0xFF090D13),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            // The same size as Android's own splash, so the logo stays still.
            child: Image.asset(
              'assets/images/resellerbrain_logo.png',
              width: 160,
              semanticLabel: 'ResellerBrain',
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
