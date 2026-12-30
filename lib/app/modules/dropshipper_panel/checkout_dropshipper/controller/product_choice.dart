import 'package:get/get.dart';

import '../../products_dropshipper/model/product.dart';

/// The product, variant and quantity of an order that is being made.
mixin ProductChoice on GetxController {
  final item = Rxn<Product>();
  final qty = 1.obs;

  /// Attribute name → chosen variant id
  final chosen = <String, int>{}.obs;

  /// [picked] is what was already chosen on the product page. For the rest the
  /// first one in stock is taken, as on the website.
  void startChoice(Product product, Map<String, int> picked) {
    item.value = product;
    qty.value = 1;
    chosen.value = {
      for (final MapEntry(:key, :value) in product.variants.entries)
        key:
            (value.firstWhereOrNull((v) => v.id == picked[key]) ??
                    value.firstWhereOrNull((v) => v.stock > 0) ??
                    value.first)
                .id,
    };
  }

  void choose(String group, ProductVariant variant) =>
      chosen[group] = variant.id;

  void changeQty(int by) => setQty(qty.value + by);

  void setQty(int value) => qty.value = value < 1 ? 1 : value;

  num get cost => (item.value?.price ?? 0) * qty.value;

  /// The API keeps one variant for each item: that of the first attribute.
  int? get variantId => chosen.isEmpty ? null : chosen.values.first;

  /// "Color: Red, Size: L", or empty.
  String get variantLabel => [
    for (final MapEntry(:key, :value)
        in (item.value?.variants ?? const <String, List<ProductVariant>>{})
            .entries)
      if (value.firstWhereOrNull((v) => v.id == chosen[key]) case final v?)
        '$key: ${v.label}',
  ].join(', ');

  /// [note] with every choice written out when there is more than one, because
  /// the order itself would only show the first.
  String noteWithVariants(String note) => [
    if (chosen.length > 1) 'Variant: $variantLabel',
    if (note.isNotEmpty) note,
  ].join('\n');
}
