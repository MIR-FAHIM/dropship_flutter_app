import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../model/order_math.dart';
import '../repository/checkout_dropshipper_repository.dart';
import 'cart_controller.dart';
import 'customer_form.dart';
import 'quick_order_controller.dart';

/// The last step: shows the sums and places the order, of a quick order or of
/// the whole cart.
class CheckoutController extends GetxController {
  CheckoutController(this._repository, this.root, this.quick, this.cart);

  final CheckoutDropshipperRepository _repository;
  final RootDropshipperController root;
  final QuickOrderController quick;
  final CartController cart;

  /// Customer of a cart order. A quick order has its own.
  late final cartCustomer = CustomerForm(
    _repository,
    () => cart.shopDistrictId,
  );

  final advance = Rxn<AdvanceRule>();
  final advanceFailed = false.obs;
  final payFromWallet = false.obs;

  final placing = false.obs;
  final problem = ''.obs;

  /// The answer got lost, so the order may or may not exist.
  final unsure = false.obs;
  final placed = Rxn<PlacedOrder>();

  /// Orders already placed here, so [_findLost] does not take one for another.
  final _known = <int>{};

  int? get _userId => Get.find<AuthService>().currentUser.value.id;

  /// Also on the quick order form, whose page shows the deposit.
  bool get isQuick => root.path.value.endsWith('?quick=1');

  CustomerForm get customer => isQuick ? quick.customer : cartCustomer;

  num get charge => customer.charge.value ?? 0;

  /// What the courier collects from the customer.
  num get total =>
      isQuick ? quick.collection.value : toPaisa(cart.subtotal + charge);

  num get profit => isQuick ? quick.math.profit : toPaisa(cart.profit);

  /// The deposit is as much as the delivery charge.
  num get deposit => advance.value?.isNeeded == true ? charge : 0;

  bool get canPayFromWallet =>
      isQuick && deposit > 0 && advance.value!.missing(deposit) == 0;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    cartCustomer.dispose();
    super.onClose();
  }

  void _opened(String path) {
    final isCheckout =
        path == DropshipperPaths.checkout ||
        path == DropshipperPaths.quickCheckout;
    if (!isCheckout && !path.endsWith('?quick=1')) return;
    unawaited(loadAdvance());
    if (!isCheckout) return;
    placed.value = null;
    problem.value = '';
    unsure.value = false;
    payFromWallet.value = false;
    if (!isQuick) unawaited(cartCustomer.loadDivisions());
  }

  Future<void> loadAdvance() async {
    final userId = _userId;
    if (userId == null) return;
    final reply = await _repository.advanceRule(userId);
    if (isClosed) return;
    advanceFailed.value = !reply.ok;
    if (reply.ok) advance.value = AdvanceRule.fromJson(reply.dataMap);
  }

  void editQuick() {
    root.tracker.track('checkout.back_to_edit');
    root.goBack();
  }

  String? _problem() {
    if (isQuick) return quick.ready.value ? null : 'অর্ডারের তথ্য আবার দিন';
    if (cart.items.isEmpty) return 'আপনার কার্টে কোনো পণ্য নেই।';
    final gone = cart.unavailable;
    if (gone != null) {
      return '“${gone.product.name}” এখন পাওয়া যাচ্ছে না। কার্ট থেকে সরিয়ে '
          'আবার চেষ্টা করুন।';
    }
    return cartCustomer.problem;
  }

  Future<void> place() async {
    final userId = _userId;
    if (userId == null || placing.value || cart.busy.value != 0) return;
    problem.value = _problem() ?? '';
    if (problem.isNotEmpty) return;
    if (unsure.value &&
        !await askFirst(
          'আবার অর্ডার জমা দেবেন?',
          text:
              'আগের অর্ডারটি জমা হয়ে থাকতে পারে। আবার দিলে একই অর্ডার দুইবার '
              'হতে পারে। আগে অর্ডার তালিকা দেখে নিন।',
          yes: 'আবার জমা দিন',
        )) {
      return;
    }
    if (isClosed || placing.value) return;

    placing.value = true;
    // The deposit rule decides what they must pay, so never order without it.
    if (advance.value == null) await loadAdvance();
    if (isClosed) return;
    if (advance.value == null) {
      placing.value = false;
      problem.value = 'অর্ডারের নিয়ম আনা যায়নি। আবার চেষ্টা করুন।';
      return;
    }

    // Kept, because the page can change while the answer is on its way.
    final wasQuick = isQuick;
    final page = root.path.value;
    final phone = customer.phone!;
    final amount = total;
    final fromWallet = payFromWallet.value && canPayFromWallet;
    final advanceDue = deposit;
    final reply = await _repository.placeOrder({
      'user_id': userId,
      if (wasQuick)
        ...quick.body
      else ...{
        ...cartCustomer.body,
        'payment_method': 'cod',
        'note': cartCustomer.note,
      },
      if (advanceDue > 0) ...{
        'advance_payment_method': fromWallet ? 'wallet' : 'pay_later',
        'pay_from_wallet': fromWallet,
        'advance_amount': advanceDue,
      },
    });
    if (isClosed) return;

    var order = reply.ok ? reply.dataMap : const <String, dynamic>{};
    final lost = order['id'] == null && (reply.ok || _isLost(reply));
    if (lost) order = await _findLost(userId, phone, amount) ?? const {};
    if (isClosed) return;
    placing.value = false;

    if (order['id'] == null) {
      unsure.value = lost;
      problem.value = lost
          ? 'সার্ভার থেকে উত্তর আসেনি। অর্ডারটি জমা হয়েছে কি না নিশ্চিত নই। '
                'আবার চেষ্টা করার আগে অর্ডার তালিকা দেখে নিন।'
          : reply.problem('অর্ডার প্লেস করা সম্ভব হয়নি।');
      if (root.path.value != page) showLeadSnack(problem.value, error: true);
      return;
    }

    final id = asNumber(order['id']).toInt();
    _known.add(id);
    unsure.value = false;
    placed.value = (
      id: id,
      number: '${order['order_number'] ?? id}',
      total: asNumber(order['total'] ?? amount),
      advance: advanceDue,
      advancePaid: fromWallet,
    );
    (wasQuick ? quick.clear : cartCustomer.clear)();
    if (!wasQuick) cart.items.clear();
    if (root.path.value == page) {
      root.forgetPages();
    } else {
      showLeadSnack('অর্ডার ${placed.value!.number} জমা হয়েছে');
    }
    unawaited(root.refreshFrame());
  }

  /// No answer, or an error after which the order may still have been saved.
  static bool _isLost(ApiReply reply) => reply.offline || reply.status >= 500;

  /// The order whose answer got lost: same customer and amount, made just now.
  Future<Map<String, dynamic>?> _findLost(
    int userId,
    String phone,
    num amount,
  ) async {
    final reply = await _repository.ordersFor(userId, phone);
    final now = DateTime.now();
    return asRows(reply.data).firstWhereOrNull((order) {
      final made = DateTime.tryParse('${order['created_at']}');
      return !_known.contains(asNumber(order['id']).toInt()) &&
          order['customer_phone'] == phone &&
          (asNumber(order['total']) - amount).abs() < 0.01 &&
          made != null &&
          now.difference(made).abs() < const Duration(minutes: 10);
    });
  }
}
