import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../orders_dropshipper/model/dropship_order.dart';
import '../repository/money_dropshipper_repository.dart';

/// Sales & Profit of the completed orders. All of them are loaded, so that the
/// totals are the real ones (the website adds up only the newest 20).
class SalesController extends GetxController {
  SalesController(this._repository, this.root);

  final MoneyDropshipperRepository _repository;
  final RootDropshipperController root;

  final orders = <DropshipOrder>[].obs;
  final loading = true.obs;

  /// Every page is here: the totals can be shown.
  final isComplete = false.obs;
  final problem = ''.obs;

  int _request = 0;
  String? _before;

  num get sales => orders.fold<num>(0, (sum, order) => sum + order.total);
  num get profit => orders.fold<num>(0, (sum, order) => sum + order.profit);

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  void _opened(String path) {
    final before = _before;
    _before = path;
    if (path != DropshipperPaths.salesAndProfit) return;
    if (before == null || !DropshipperPaths.isOrder(before)) unawaited(load());
  }

  Future<void> load() async {
    final userId = Get.find<AuthService>().currentUser.value.id;
    if (userId == null) return;
    final request = ++_request;
    final found = <int, DropshipOrder>{};
    problem.value = '';
    var page = 1;
    var lastPage = 1;
    do {
      final reply = await _repository.completedOrders(userId, page);
      if (isClosed || request != _request) return;
      loading.value = false;
      if (!reply.ok) {
        problem.value = reply.problem('বিক্রয়ের হিসাব আনা যায়নি।');
        if (page > 1) orders.value = found.values.toList();
        isComplete.value = false;
        return;
      }
      for (final row in asRows(reply.dataMap)) {
        final order = DropshipOrder.fromJson(row);
        found[order.id] = order;
      }
      lastPage = asNumber(reply.dataMap['last_page'] ?? 1).toInt();
      // The first rows show at once, unless older ones are on screen.
      if (!isComplete.value) orders.value = found.values.toList();
    } while (page++ < lastPage);
    orders.value = found.values.toList();
    isComplete.value = true;
  }
}
