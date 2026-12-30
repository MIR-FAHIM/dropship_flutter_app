import 'package:get/get.dart';

import '../../../../services/session_service.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../controller/change_password_controller.dart';
import '../controller/payment_accounts_controller.dart';
import '../controller/profile_dropshipper_controller.dart';
import '../repository/profile_dropshipper_repository.dart';

class ProfileDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const ProfileDropshipperRepository(), fenix: true);
    Get.lazyPut(
      () => PaymentAccountsController(
        Get.find<ProfileDropshipperRepository>(),
        Get.find<RootDropshipperController>(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => ProfileDropshipperController(
        Get.find<ProfileDropshipperRepository>(),
        Get.find<RootDropshipperController>(),
        Get.find<PaymentAccountsController>(),
        Get.find<SessionService>(),
      ),
      fenix: true,
    );
    Get.lazyPut(
      () => ChangePasswordController(Get.find<ProfileDropshipperRepository>()),
      fenix: true,
    );
  }
}
