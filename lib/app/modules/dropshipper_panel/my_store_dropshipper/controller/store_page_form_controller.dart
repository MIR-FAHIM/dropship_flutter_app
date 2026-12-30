import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../common/bangla.dart';
import '../../products_dropshipper/model/product.dart';
import '../model/store_page.dart';
import '../repository/my_store_repository.dart';

/// Makes a landing page for a product, or changes one.
class StorePageFormController extends GetxController {
  StorePageFormController(this._repository);

  final MyStoreRepository _repository;

  final titleField = TextEditingController();
  final slugField = TextEditingController();
  final priceField = TextEditingController();
  final discountField = TextEditingController();
  final textField = TextEditingController();
  final published = true.obs;

  final priceError = ''.obs;
  final discountError = ''.obs;
  final saving = false.obs;

  late Product product;

  /// Null for a new page.
  StorePage? page;

  /// The description as HTML and as the text in the box. While the text stays
  /// the same, the HTML goes back as it is, with its colours and bold words.
  String _html = '';
  String _text = '';

  @override
  void onClose() {
    for (final field in [
      titleField,
      slugField,
      priceField,
      discountField,
      textField,
    ]) {
      field.dispose();
    }
    super.onClose();
  }

  /// Before the form opens.
  void start(Product product, StorePage? page) {
    this.product = product;
    this.page = page;
    final own = '${page?.json['custom_description'] ?? ''}';
    final title = page?.title ?? '';
    _html = _clean(own.isEmpty ? '${product.json['description'] ?? ''}' : own);
    _text = plainText(_html);
    titleField.text = title.isEmpty ? product.name : title;
    slugField.text = page?.slug ?? '';
    priceField.text = plainNumber(page?.price ?? product.price);
    discountField.text = (page?.discountPrice ?? 0) > 0
        ? plainNumber(page!.discountPrice)
        : '';
    textField.text = _text;
    published.value = page?.published ?? true;
    priceError.value = '';
    discountError.value = '';
    saving.value = false;
  }

  static String _clean(String html) => html
      .replaceAll(
        RegExp(
          r'<(script|style)\b.*?</\1\s*>',
          caseSensitive: false,
          dotAll: true,
        ),
        '',
      )
      .replaceAll(RegExp('<!--.*?-->', dotAll: true), '');

  num get _least => product.price;

  void priceTyped(String _) => _check();

  bool _check() {
    final price = typedTaka(priceField.text);
    final offer = discountField.text.trim();
    final discount = typedTaka(offer);
    priceError.value = price == null || price < _least
        ? 'Minimum admin/base price is ${taka(_least)}'
        : '';
    discountError.value =
        offer.isEmpty || (discount != null && discount >= _least)
        ? ''
        : 'Discount price must be at least ${taka(_least)}';
    return priceError.isEmpty && discountError.isEmpty;
  }

  /// The saved page, or null when it did not work.
  Future<StorePage?> save() async {
    final userId = Get.find<AuthService>().currentUser.value.id;
    if (saving.value || userId == null || !_check()) return null;
    final old = page;
    final offer = discountField.text.trim();
    final text = textField.text;
    final form = {
      'reseller_id': userId,
      'product_id': old?.productId ?? product.id,
      if (old != null) 'slug': slugField.text.trim(),
      'selling_price': typedTaka(priceField.text),
      'discount_price': offer.isEmpty ? null : typedTaka(offer),
      'custom_title': titleField.text.trim(),
      'custom_description': text.trim() == _text.trim()
          ? _html
          : textToHtml(text),
      'delivery_charge': asNumber(old?.json['delivery_charge']),
      'published_status': published.value ? 'published' : 'draft',
      if (old == null) 'template_id': 'default',
    };
    saving.value = true;
    final reply = old == null
        ? await _repository.addPage(form)
        : await _repository.updatePage(old.id, form);
    if (isClosed) return null;
    saving.value = false;
    if (!reply.ok) {
      final taken = reply.fieldErrors.containsKey('product_id');
      final text = reply.problem(
        old == null
            ? 'Product page creation failed'
            : 'Product page update failed',
      );
      showLeadSnack(
        old == null &&
                (taken ||
                    RegExp(
                      'already|exists|duplicate',
                      caseSensitive: false,
                    ).hasMatch(text))
            ? '$text Check My Store > Product Pages.'
            : text,
        error: true,
      );
      return null;
    }
    showLeadSnack(
      old == null
          ? 'Product page created successfully'
          : 'Product page updated',
    );
    return StorePage.fromJson({
      ...?old?.json,
      ...form,
      ...reply.dataMap,
      // The answer after a change has less of the product than before.
      'product': product.json,
    });
  }
}
