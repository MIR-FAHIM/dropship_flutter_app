import 'dart:async';

import 'package:get/get.dart';

import '../../../../services/auth_service.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../repository/my_store_repository.dart';
import 'store_profile_controller.dart';

/// Whether they have a shop: only then a product can get a landing page.
class ProductPageCardController extends GetxController {
  ProductPageCardController(this._repository, this.root);

  final MyStoreRepository _repository;
  final RootDropshipperController root;

  /// Null while it is not known.
  final hasShop = Rxn<bool>();
  final failed = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  /// Again with every product until there is a shop.
  void _opened(String path) {
    if (path.startsWith('/app/productdetails/') && hasShop.value != true) {
      unawaited(load());
    }
  }

  Future<void> load() async {
    final userId = Get.find<AuthService>().currentUser.value.id;
    if (userId == null) return;
    failed.value = false;
    final reply = await _repository.profile(userId);
    if (isClosed) return;
    if (reply.ok || reply.status == 404) {
      hasShop.value =
          StoreProfileController.profileIn(reply.data)['id'] != null;
    } else {
      failed.value = true;
    }
  }

  void setUpShop() => root.open(DropshipperPaths.storeProfile);
}
