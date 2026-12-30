import 'dart:async';

import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../services/auth_service.dart';
import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../common/bangla.dart';
import '../model/product.dart';
import '../repository/products_dropshipper_repository.dart';

typedef Favourite = ({int id, Product product});

/// Favourite products, shared by the hearts on every product page.
class FavouritesController extends GetxController {
  FavouritesController(this._repository, this.root);

  final ProductsDropshipperRepository _repository;
  final RootDropshipperController root;

  final items = <Favourite>[].obs;
  final loading = true.obs;
  final failed = false.obs;

  /// Products whose heart is being saved.
  final _saving = <int>{};

  int? get _userId => Get.find<AuthService>().currentUser.value.id;

  @override
  void onInit() {
    super.onInit();
    unawaited(load());
  }

  bool has(int productId) => items.any((f) => f.product.id == productId);

  Future<void> load() async {
    final userId = _userId;
    if (userId == null) return;
    final reply = await _repository.favourites(userId);
    if (isClosed) return;
    loading.value = false;
    failed.value = !reply.ok;
    if (!reply.ok) return;
    items.value = [
      for (final row in asRows(reply.body['items']))
        // A deleted product leaves its row behind without a product.
        if (row['product'] is Map)
          (
            id: asNumber(row['id']).toInt(),
            product: Product.fromJson(asMap(row['product'])),
          ),
    ];
  }

  Future<void> toggle(Product product) async {
    final userId = _userId;
    if (userId == null || !_saving.add(product.id)) return;
    final old = items.firstWhereOrNull((f) => f.product.id == product.id);
    final reply = old == null
        ? await _repository.addFavourite(product.id, userId)
        : await _repository.removeFavourite(old.id);
    _saving.remove(product.id);
    if (isClosed) return;
    if (!reply.ok) {
      showLeadSnack(reply.problem('Failed to update favourites'), error: true);
      return;
    }
    root.tracker.track(
      old == null ? 'product.favourite_add' : 'product.favourite_remove',
      subjectId: product.id,
    );
    if (old == null) {
      final id = asNumber(asMap(reply.body['wishlist'])['id']).toInt();
      items.insert(0, (id: id, product: product));
    } else {
      items.removeWhere((f) => f.product.id == product.id);
    }
    showLeadSnack(
      old == null ? 'প্রিয় পণ্যে যোগ হয়েছে' : 'প্রিয় পণ্য থেকে সরানো হয়েছে',
    );
  }
}
