import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../products_dropshipper/model/product.dart';
import '../model/order_math.dart';
import 'cart_controller.dart';
import 'product_choice.dart';

/// The "Add to Cart" sheet: selling price, variant, quantity.
class AddToCartController extends GetxController with ProductChoice {
  AddToCartController(this._cart);

  final CartController _cart;

  final priceField = TextEditingController();
  final price = Rx<num>(0);
  final problem = ''.obs;
  final adding = false.obs;

  num get profit =>
      toPaisa((price.value - (item.value?.price ?? 0)) * qty.value);

  @override
  void onClose() {
    priceField.dispose();
    super.onClose();
  }

  void start(Product product, Map<String, int> picked) {
    startChoice(product, picked);
    price.value = product.price;
    priceField.text = plainNumber(product.price);
    problem.value = '';
  }

  void typePrice(String text) =>
      price.value = toPaisa(num.tryParse(text.trim()) ?? 0);

  /// True when it is in the cart, so the sheet can close.
  Future<bool> submit() async {
    final product = item.value;
    if (product == null || adding.value) return false;
    if (price.value < product.price) {
      problem.value = 'বিক্রয়মূল্য কমপক্ষে ${taka(product.price)} হতে হবে';
      return false;
    }
    adding.value = true;
    final note = noteWithVariants('');
    final failed = await _cart.add({
      'product_id': product.id,
      'qty': qty.value,
      'reseller_price': price.value,
      if (variantId != null) 'attribute_id': variantId,
      if (note.isNotEmpty) 'note': note,
    });
    adding.value = false;
    problem.value = failed ?? '';
    if (failed != null) return false;
    showLeadSnack('কার্টে যোগ হয়েছে');
    return true;
  }
}
