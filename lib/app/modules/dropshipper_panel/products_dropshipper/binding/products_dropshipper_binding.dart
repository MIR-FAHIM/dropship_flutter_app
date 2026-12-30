import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../controller/categories_controller.dart';
import '../controller/favourites_controller.dart';
import '../controller/leaderboard_controller.dart';
import '../controller/product_details_controller.dart';
import '../controller/product_list_controller.dart';
import '../repository/products_dropshipper_repository.dart';
import '../service/product_files.dart';

class ProductsDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    ProductsDropshipperRepository repository() => Get.find();
    RootDropshipperController root() => Get.find();

    Get.lazyPut(() => const ProductsDropshipperRepository(), fenix: true);
    Get.lazyPut(() => const ProductFiles(), fenix: true);
    Get.lazyPut(() => CategoriesController(repository()), fenix: true);
    Get.lazyPut(() => FavouritesController(repository(), root()), fenix: true);
    for (final kind in ProductListKind.values) {
      Get.lazyPut(
        () => ProductListController(repository(), root(), kind),
        tag: kind.name,
        fenix: true,
      );
    }
    Get.lazyPut(
      () => ProductDetailsController(
        repository(),
        root(),
        Get.find<ProductFiles>(),
      ),
      fenix: true,
    );
    Get.lazyPut(() => LeaderboardController(repository(), root()), fenix: true);
  }
}
