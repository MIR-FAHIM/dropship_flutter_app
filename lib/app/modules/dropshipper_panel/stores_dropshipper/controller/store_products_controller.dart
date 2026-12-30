import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/paged_rows.dart';
import '../../products_dropshipper/model/product.dart';
import '../repository/stores_dropshipper_repository.dart';

/// The products of one store. Coming back from a product keeps the list.
class StoreProductsController extends GetxController {
  StoreProductsController(this._repository, this.root);

  final StoresDropshipperRepository _repository;
  final RootDropshipperController root;

  final storeId = 0.obs;
  final searchField = TextEditingController();
  final search = ''.obs;

  late final products = PagedRows<Product>(
    fetch: (page) => _repository.products(storeId.value, page),
    page: (reply) => reply.dataMap,
    parse: Product.fromJson,
    idOf: (product) => product.id,
    failed: 'স্টোরের পণ্য লোড করা যায়নি।',
  );

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    searchField.dispose();
    products.dispose();
    super.onClose();
  }

  void _opened(String path) {
    final id = DropshipperPaths.storeIn(path);
    if (id == null || id == storeId.value) return;
    storeId.value = id;
    searchField.clear();
    search.value = '';
    products.items.clear();
    unawaited(products.load());
  }

  List<Product> get visible {
    final wanted = search.value.trim().toLowerCase();
    return [
      for (final product in products.items)
        if ([
          product.name,
          product.sku,
          '${product.json['barcode'] ?? ''}',
          product.category,
        ].join(' ').toLowerCase().contains(wanted))
          product,
    ];
  }

  /// The server can not search inside a store, so the other pages are loaded
  /// while something is searched.
  Future<void> typed(String text) async {
    search.value = text;
    while (!isClosed &&
        search.value == text &&
        text.trim().isNotEmpty &&
        products.hasMore &&
        products.problem.isEmpty &&
        !products.loading.value &&
        !products.loadingMore.value) {
      await products.loadMore();
    }
  }

  void open(Product product) => root.open(DropshipperPaths.product(product.id));
}
