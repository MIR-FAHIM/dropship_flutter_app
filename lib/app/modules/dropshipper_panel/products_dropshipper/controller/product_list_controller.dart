import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../model/product.dart';
import '../repository/products_dropshipper_repository.dart';

enum ProductListKind {
  /// All Products
  all,

  /// Weekly Top Products: only those the admin marked as featured.
  weekly,

  /// One category, opened from All Categories
  category;

  /// This list's page, or false.
  bool owns(String path) => switch (this) {
    all => path == DropshipperPaths.products,
    weekly => path == DropshipperPaths.weeklyTop,
    category => path.startsWith(DropshipperPaths.categoryProducts),
  };
}

/// A product list with search and category. One per [ProductListKind], and it
/// stays while the panel is open: coming back from a product shows the same
/// place in the list.
class ProductListController extends GetxController {
  ProductListController(this._repository, this.root, this.kind);

  final ProductsDropshipperRepository _repository;
  final RootDropshipperController root;
  final ProductListKind kind;

  final products = <Product>[].obs;
  final total = 0.obs;

  /// The first page is on its way.
  final loading = true.obs;
  final loadingMore = false.obs;
  final failed = false.obs;

  final search = ''.obs;
  final categoryId = RxnInt();

  final searchField = TextEditingController();
  final scroll = ScrollController();

  Timer? _typing;
  int _page = 0;
  int _lastPage = 1;

  /// Goes up with every new search, so a late answer to an old one is dropped.
  int _request = 0;
  String? _openedPath;

  bool get hasMore => _page < _lastPage;

  @override
  void onInit() {
    super.onInit();
    scroll.addListener(_nearEnd);
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  @override
  void onClose() {
    _typing?.cancel();
    searchField.dispose();
    scroll.dispose();
    super.onClose();
  }

  /// Applies `?search=` and `?category_id=` of a link, or the category in the
  /// address. The same address again keeps the list as it is.
  void _opened(String path) {
    final uri = Uri.parse(path);
    if (!kind.owns(uri.path) || path == _openedPath) return;
    final first = _openedPath == null;
    _openedPath = path;
    final category = kind == ProductListKind.category
        ? int.tryParse(uri.pathSegments.last)
        : int.tryParse(uri.queryParameters['category_id'] ?? '');
    // The plain page again after a link with a search: the person's own
    // choices stay.
    if (!first && category == null && !uri.hasQuery) return;
    categoryId.value = category;
    search.value = (uri.queryParameters['search'] ?? '').trim();
    searchField.text = search.value;
    unawaited(load());
  }

  void typed(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () => submit(text));
  }

  void submit(String text) {
    _typing?.cancel();
    final wanted = text.trim();
    if (wanted == search.value) return;
    if (wanted.length >= 2) {
      root.tracker.track('catalog.search', value: wanted);
    }
    search.value = wanted;
    unawaited(load());
  }

  void clearSearch() {
    searchField.clear();
    submit('');
  }

  void chooseCategory(int? id) {
    if (id == categoryId.value && search.isEmpty) return;
    root.tracker.track(
      'catalog.category_select',
      subjectId: id,
      value: id == null ? 'all' : null,
    );
    _typing?.cancel();
    categoryId.value = id;
    search.value = '';
    searchField.clear();
    unawaited(load());
  }

  /// The first page. [quiet] keeps the list on the screen while it loads.
  Future<void> load({bool quiet = false}) async {
    _request++;
    loadingMore.value = false;
    if (!quiet) {
      loading.value = true;
      if (scroll.hasClients) scroll.jumpTo(0);
    }
    await _fetch(1);
  }

  Future<void> loadMore() async {
    if (loading.value || loadingMore.value || !hasMore) return;
    loadingMore.value = true;
    await _fetch(_page + 1);
  }

  Future<void> _fetch(int page) async {
    final request = _request;
    final reply = await _repository.products(
      page: page,
      categoryId: categoryId.value,
      search: search.value,
      featured: kind == ProductListKind.weekly,
    );
    if (isClosed || request != _request) return;
    loading.value = false;
    loadingMore.value = false;
    failed.value = !reply.ok;
    if (!reply.ok) {
      if (page == 1) products.clear();
      return;
    }
    final data = reply.dataMap;
    final rows = asRows(data).map(Product.fromJson);
    _page = page;
    _lastPage = asNumber(data['last_page'] ?? 1).toInt();
    total.value = asNumber(data['total']).toInt();
    if (page == 1) {
      products.value = rows.toList();
    } else {
      // A product added meanwhile moves the others: show each only once.
      final shown = {for (final product in products) product.id};
      products.addAll(rows.where((product) => shown.add(product.id)));
    }
  }

  void _nearEnd() {
    if (scroll.position.extentAfter < 900 && !failed.value) {
      unawaited(loadMore());
    }
  }

  void open(Product product) => root.open(DropshipperPaths.product(product.id));
}
