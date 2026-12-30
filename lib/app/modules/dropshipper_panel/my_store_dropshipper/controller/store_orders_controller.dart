import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../../products_dropshipper/model/product.dart' show plainNumber;
import '../model/store_order.dart';
import '../repository/my_store_repository.dart';
import 'my_store_controller.dart';

/// Orders from the dropshipper's landing pages. Checked ones are passed to
/// ResellerBrain, which makes real orders of them.
class StoreOrdersController extends GetxController {
  StoreOrdersController(this._repository, this.root);

  final MyStoreRepository _repository;
  final RootDropshipperController root;

  final searchField = TextEditingController();
  final status = ''.obs;
  String _code = '';
  Timer? _typing;

  /// The order that is being passed or deleted, or 0.
  final busy = 0.obs;

  late final orders = PagedRows<StoreOrder>(
    fetch: (page) => _repository.orders(
      Get.find<AuthService>().currentUser.value.id ?? 0,
      page,
      status: status.value,
      code: _code,
    ),
    page: (reply) => reply.dataMap,
    parse: StoreOrder.fromJson,
    idOf: (order) => order.id,
    failed: 'Failed to load orders.',
  );

  /* The order in the details panel */
  final details = Rxn<StoreOrder>();
  final detailsProblem = ''.obs;

  /* The edit form */
  final nameField = TextEditingController();
  final phoneField = TextEditingController();
  final addressField = TextEditingController();
  final quantityField = TextEditingController();
  final priceField = TextEditingController();
  final deliveryField = TextEditingController();
  final newStatus = ''.obs;

  /// Null while a number is wrong.
  final newTotal = Rxn<num>();
  final saving = false.obs;

  bool get hasFilter => status.isNotEmpty || _code.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    _typing?.cancel();
    orders.dispose();
    for (final field in [
      searchField,
      nameField,
      phoneField,
      addressField,
      quantityField,
      priceField,
      deliveryField,
    ]) {
      field.dispose();
    }
    super.onClose();
  }

  void _opened(String path) {
    if (MyStoreController.owns(path) &&
        MyStoreController.tabIn(path) == StoreTab.orders) {
      unawaited(orders.load(quiet: true, toTop: false));
    }
  }

  void chooseStatus(String chosen) {
    if (chosen == status.value) return;
    status.value = chosen;
    unawaited(orders.load());
  }

  void typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), () {
      final code = text.trim();
      if (isClosed || code == _code) return;
      _code = code;
      unawaited(orders.load());
    });
  }

  /* ----------------------------------------------------------- details */

  /// What the list knows is shown at once; the rest comes after.
  Future<void> openDetails(StoreOrder order) async {
    details.value = order;
    detailsProblem.value = '';
    final reply = await _repository.order(order.id);
    if (isClosed || details.value?.id != order.id) return;
    if (reply.ok && reply.dataMap.isNotEmpty) {
      details.value = StoreOrder.fromJson(reply.dataMap);
      _replace(details.value!);
    } else {
      detailsProblem.value = reply.problem('Could not load the order.');
    }
  }

  void openMainOrder(int id) => root.open(DropshipperPaths.order(id));

  void _replace(StoreOrder order) => orders.items.value = [
    for (final row in orders.items) row.id == order.id ? order : row,
  ];

  /* -------------------------------------------------------------- edit */

  void startEdit(StoreOrder order) {
    nameField.text = order.customer;
    phoneField.text = order.phone;
    addressField.text = order.address;
    quantityField.text = '${order.quantity}';
    priceField.text = plainNumber(order.price);
    deliveryField.text = plainNumber(order.delivery);
    newStatus.value = order.status;
    saving.value = false;
    count('');
  }

  int? get _quantity {
    final value = int.tryParse(latinDigits(quantityField.text.trim()));
    return value != null && value >= 1 ? value : null;
  }

  void count(String _) {
    final quantity = _quantity;
    final price = typedTaka(priceField.text);
    final delivery = typedTaka(deliveryField.text);
    newTotal.value = quantity == null || price == null || delivery == null
        ? null
        : price * quantity + delivery;
  }

  /// True when it was saved.
  Future<bool> saveEdit(StoreOrder order) async {
    final total = newTotal.value;
    if (saving.value) return false;
    if (total == null) {
      showLeadSnack('Check the quantity and the prices.', error: true);
      return false;
    }
    saving.value = true;
    final reply = await _repository.updateOrder(order.id, {
      'customer_name': nameField.text.trim(),
      'customer_phone': latinDigits(phoneField.text.trim()),
      'customer_address': addressField.text.trim(),
      'quantity': _quantity,
      'selling_price': typedTaka(priceField.text),
      'delivery_charge': typedTaka(deliveryField.text),
      'total_amount': total,
      'status': newStatus.value,
    });
    if (isClosed) return false;
    saving.value = false;
    if (!reply.ok) {
      showLeadSnack(reply.problem('Order update failed'), error: true);
      return false;
    }
    showLeadSnack('Order updated successfully');
    unawaited(orders.load(quiet: true, toTop: false));
    return true;
  }

  /* ----------------------------------------------------- pass, delete */

  Future<void> remove(StoreOrder order) async {
    if (busy.value != 0) return;
    busy.value = order.id;
    final reply = await _repository.deleteOrder(order.id);
    if (isClosed) return;
    busy.value = 0;
    if (reply.ok || reply.status == 404) {
      orders.items.removeWhere((row) => row.id == order.id);
      showLeadSnack('Order deleted successfully');
    } else {
      showLeadSnack(reply.problem('Order delete failed'), error: true);
    }
  }

  Future<void> pass(StoreOrder order) async {
    if (busy.value != 0 || order.passed) return;
    busy.value = order.id;
    final reply = await _repository.passOrder(order.id);
    if (isClosed) return;
    busy.value = 0;
    if (reply.ok) {
      final made = asNumber((reply.dataMap['order'] as Map?)?['id']).toInt();
      showLeadSnack(
        'Order passed to ResellerBrain successfully.'
        '${made > 0 ? ' Order #$made' : ''}',
      );
      // A new order can change the balance.
      unawaited(root.loadBalance());
    } else {
      showLeadSnack(reply.problem('Order pass failed'), error: true);
    }
    // Also after a problem: only the answer may have got lost.
    unawaited(orders.load(quiet: true, toTop: false));
  }
}
