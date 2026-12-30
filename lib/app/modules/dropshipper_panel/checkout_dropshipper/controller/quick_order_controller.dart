import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../products_dropshipper/controller/product_details_controller.dart';
import '../../products_dropshipper/model/product.dart';
import '../model/order_math.dart';
import '../repository/checkout_dropshipper_repository.dart';
import 'customer_form.dart';
import 'product_choice.dart';

/// Step 1 of a quick order: one product, the customer and the price. Nothing is
/// sent but the "Checkout Attempts" record; [CheckoutController] places it.
class QuickOrderController extends GetxController with ProductChoice {
  QuickOrderController(this._repository, this.root, this.details);

  final CheckoutDropshipperRepository _repository;
  final RootDropshipperController root;
  final ProductDetailsController details;

  late final customer = CustomerForm(_repository, () => _shopDistrictId);

  final collectionField = TextEditingController();
  final collection = Rx<num>(0);

  /// Until it is typed, the amount follows the suggested price and quantity.
  bool _typed = false;

  /// What stops the order, or empty.
  final problem = ''.obs;

  /// Checked and sent on to the summary.
  final ready = false.obs;

  /// One for every order that is being made; links it to its attempt.
  String attemptId = _newId();

  @override
  void onInit() {
    super.onInit();
    ever(root.path, (_) => _opened());
    ever(details.product, (_) => _opened());
    _opened();
  }

  @override
  void onClose() {
    customer.dispose();
    collectionField.dispose();
    super.onClose();
  }

  void _opened() {
    final product = details.product.value;
    if (product == null ||
        root.path.value != DropshipperPaths.quickOrder(product.id)) {
      return;
    }
    if (item.value?.id == product.id) {
      item.value = product; // Newer price or stock; what was typed stays.
      _suggest();
    } else {
      clear();
      startChoice(product, details.chosen);
      _suggest();
    }
    unawaited(customer.loadDivisions());
  }

  /// After the order is placed, and for another product.
  void clear() {
    item.value = null;
    chosen.clear();
    customer.clear();
    _typed = false;
    collection.value = 0;
    collectionField.clear();
    problem.value = '';
    ready.value = false;
    attemptId = _newId();
  }

  int? get _shopDistrictId {
    final json = item.value?.json ?? const {};
    final vendor = asMap(json['vendor']);
    return int.tryParse(
      '${asMap(json['shop'])['district_id'] ?? vendor['district_id'] ?? asMap(vendor['district'])['id']}',
    );
  }

  QuickOrderMath get math => QuickOrderMath(
    collection: collection.value,
    cost: cost,
    charge: customer.charge.value ?? 0,
  );

  @override
  void setQty(int value) {
    super.setQty(value);
    _suggest();
  }

  void _suggest() {
    final most = item.value?.maxResellPrice;
    if (_typed || most == null) return;
    collection.value = toPaisa(most * qty.value);
    collectionField.text = plainNumber(collection.value);
  }

  void typeCollection(String text) {
    _typed = true;
    collection.value = toPaisa(num.tryParse(text.trim()) ?? 0);
  }

  String? _problem() {
    final product = item.value;
    if (product == null) return 'পণ্যের তথ্য পাওয়া যায়নি';
    if (!product.orderable) return 'এই পণ্যটি এখন পাওয়া যাচ্ছে না।';
    final missing = customer.problem;
    if (missing != null) return missing;
    if (collection.value <= 0) return 'কাস্টমার কালেকশন এমাউন্ট (COD) লিখুন';
    if (math.profit < 0) {
      return 'কাস্টমার কালেকশন এমাউন্ট প্রোডাক্ট খরচ ও ডেলিভারি চার্জের চেয়ে '
          'বেশি হতে হবে যেন লাভ থাকে';
    }
    return null;
  }

  void next({required bool needsAdvance}) {
    final stopped = _problem();
    problem.value = stopped ?? '';
    ready.value = stopped == null;
    unawaited(
      _repository.recordAttempt({
        'uid': attemptId,
        'outcome': stopped == null ? 'continued' : 'blocked',
        'block_reason': stopped,
        'source': 'quick_order',
        'product_id': item.value?.id,
        'product_name': item.value?.name,
        'attribute_label': variantLabel.isEmpty ? null : variantLabel,
        'quantity': qty.value,
        'collection_amount': collection.value,
        'delivery_charge': customer.charge.value ?? 0,
        'estimated_profit': math.profit,
        'district_name': customer.district.chosen.value?.name,
        'thana_name': customer.thana.chosen.value?.name,
        'requires_advance': needsAdvance,
      }),
    );
    if (stopped == null) root.open(DropshipperPaths.quickCheckout);
  }

  /// The order request, without who orders and the deposit.
  Map<String, dynamic> get body {
    final line = {
      'product_id': item.value!.id,
      'qty': qty.value,
      'attribute_id': variantId,
    };
    return {
      ...customer.body,
      'customer_collection_amount': collection.value,
      'collection_amount': collection.value,
      'note': noteWithVariants(customer.note),
      'checkout_attempt_uid': attemptId,
      ...line,
      'items': [line],
    };
  }

  /// A random (version 4) UUID.
  static String _newId() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = bytes[6] & 0x0f | 0x40;
    bytes[8] = bytes[8] & 0x3f | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }
}
