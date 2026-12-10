import 'package:dropship_flutter_app/app/modules/splash/controller/splash_controller.dart';
import 'package:get/get.dart';



class SplashscreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashscreenController>(
          () => SplashscreenController(),
    );
  }
}
