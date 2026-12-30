import 'dart:async';

import 'package:get/get.dart';

import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../common/bangla.dart';
import '../../common/mobile_payment.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../model/dropship_order.dart';
import '../repository/orders_dropshipper_repository.dart';
import 'order_details_controller.dart';

/// Pays the reliability deposit of the open order.
class PayDepositController extends GetxController {
  PayDepositController(this._repository, this.details);

  final OrdersDropshipperRepository _repository;
  final OrderDetailsController details;

  final fromWallet = false.obs;
  final payment = MobilePayment();
  final paying = false.obs;
  final problem = ''.obs;

  int? _orderId;

  @override
  void onClose() {
    payment.dispose();
    super.onClose();
  }

  void start(DropshipOrder order) {
    details.root.tracker.track('order.pay_advance_open', subjectId: order.id);
    fromWallet.value = order.toRecharge <= 0;
    problem.value = '';
    if (_orderId == order.id) return;
    _orderId = order.id;
    payment.clear();
  }

  /// True when it is paid, or waits for the admin.
  Future<bool> submit() async {
    final order = details.order.value;
    if (order == null || paying.value) return false;
    final wallet = fromWallet.value;
    final trx = payment.trx;
    problem.value = '';
    if (wallet && order.toRecharge > 0) {
      problem.value =
          'ওয়ালেটে যথেষ্ট টাকা নেই। বাকি ${taka(order.toRecharge)} রিচার্জ '
          'করুন।';
    } else if (!wallet && trx.isEmpty) {
      problem.value = 'Trx ID দিন';
    }
    if (problem.isNotEmpty) return false;

    paying.value = true;
    final reply = await _repository.payDeposit(order.id, {
      'amount': order.deposit,
      if (wallet) 'pay_from_wallet': true else ...payment.body,
    });
    if (isClosed) return false;
    // Shows what the server has now, also when its answer got lost.
    await details.load();
    if (isClosed) return false;
    paying.value = false;

    final now = details.order.value;
    final isSame = now?.id == order.id;
    final done =
        reply.ok ||
        isSame && (now!.isDepositHeld || !wallet && now.waiting?.trx == trx);
    if (!done) {
      problem.value = reply.problem(
        'রিলায়েবিলিটি ব্যালেন্স নিশ্চিত করতে সমস্যা হয়েছে',
      );
      return false;
    }
    if (reply.dataMap['advance_status'] == 'approved' ||
        isSame && now!.isDepositHeld) {
      showLeadSnack('ওয়ালেট থেকে রিলায়েবিলিটি ব্যালেন্স নিশ্চিত হয়েছে');
    } else {
      final sent = asNumber(
        (reply.dataMap['recharge'] as Map?)?['amount'] ?? order.toRecharge,
      );
      showLeadSnack(
        '${taka(sent)} রিচার্জ জমা হয়েছে। অ্যাডমিন যাচাই করলে নিশ্চিত হবে।',
      );
    }
    payment.trxField.clear();
    unawaited(details.root.loadBalance());
    return true;
  }
}
