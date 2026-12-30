import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../model/product_category.dart';
import '../repository/products_dropshipper_repository.dart';

class CategoriesController extends GetxController {
  CategoriesController(this._repository);

  final ProductsDropshipperRepository _repository;

  final categories = <ProductCategory>[].obs;
  final loading = true.obs;
  final failed = false.obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  Future<void> load() async {
    if (categories.isEmpty) loading.value = true;
    final reply = await _repository.categories();
    if (isClosed) return;
    loading.value = false;
    failed.value = !reply.ok;
    if (reply.ok) {
      categories.value = asRows(
        reply.data,
      ).map(ProductCategory.fromJson).toList();
    }
  }

  /// Also finds a category inside another one.
  ProductCategory? byId(int? id) => _find(categories, id);

  static ProductCategory? _find(List<ProductCategory> list, int? id) {
    for (final item in list) {
      final found = item.id == id ? item : _find(item.children, id);
      if (found != null) return found;
    }
    return null;
  }
}
