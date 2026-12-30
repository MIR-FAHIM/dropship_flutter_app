import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../controller/payments_controller.dart';
import '../controller/payout_invoice_controller.dart';
import '../controller/payout_list_controller.dart';
import '../controller/sales_controller.dart';
import '../controller/withdraw_controller.dart';
import '../repository/money_dropshipper_repository.dart';

class MoneyDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    MoneyDropshipperRepository repository() => Get.find();
    RootDropshipperController root() => Get.find();

    Get.lazyPut(() => const MoneyDropshipperRepository(), fenix: true);
    Get.lazyPut(
      () => WithdrawController(repository(), root(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(() => PaymentsController(repository(), root()), fenix: true);
    Get.lazyPut(() => PayoutListController(repository(), root()), fenix: true);
    Get.lazyPut(
      () => PayoutInvoiceController(repository(), root()),
      fenix: true,
    );
    Get.lazyPut(() => SalesController(repository(), root()), fenix: true);
  }
}
