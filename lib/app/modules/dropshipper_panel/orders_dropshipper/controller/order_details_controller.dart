import 'dart:async';

import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../checkout_dropshipper/model/order_math.dart' show AdvanceRule;
import '../../checkout_dropshipper/repository/checkout_dropshipper_repository.dart';
import '../model/courier_tracking.dart';
import '../model/dropship_order.dart';
import '../repository/orders_dropshipper_repository.dart';

/// The order that is open.
class OrderDetailsController extends GetxController {
  OrderDetailsController(this._repository, this._checkout, this.root);

  final OrdersDropshipperRepository _repository;
  final CheckoutDropshipperRepository _checkout;
  final RootDropshipperController root;

  final order = Rxn<DropshipOrder>();
  final courier = Rxn<CourierReport>();

  /// How many orders are done, for the deposit.
  final rule = Rxn<AdvanceRule>();
  final problem = ''.obs;

  int? _id;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  void _opened(String path) {
    if (!DropshipperPaths.isOrder(path)) return;
    final id = int.parse(path.split('/').last);
    if (id != _id) {
      _id = id;
      order.value = null;
      courier.value = null;
    }
    unawaited(load());
  }

  Future<void> load() async {
    final id = _id;
    if (id == null) return;
    problem.value = '';
    await Future.wait([_loadOrder(id), _loadCourier(id)]);
  }

  Future<void> _loadOrder(int id) async {
    final reply = await _repository.order(id);
    if (isClosed || id != _id) return;
    if (!reply.ok || reply.dataMap['id'] == null) {
      // What is already on the screen stays there.
      problem.value = reply.problem('অর্ডারের তথ্য আনা যায়নি।');
      return;
    }
    final loaded = DropshipOrder.fromJson(reply.dataMap);
    order.value = loaded;
    if (loaded.isDepositDue && rule.value == null) await _loadRule();
  }

  /// The courier's part is extra: without it the order is still shown.
  Future<void> _loadCourier(int id) async {
    final reply = await _repository.courierEvents(id);
    if (isClosed || id != _id || !reply.ok) return;
    courier.value = CourierReport.fromJson(reply.dataMap);
  }

  Future<void> _loadRule() async {
    final userId = Get.find<AuthService>().currentUser.value.id;
    if (userId == null) return;
    final reply = await _checkout.advanceRule(userId);
    if (!isClosed && reply.ok) rule.value = AdvanceRule.fromJson(reply.dataMap);
  }
}
