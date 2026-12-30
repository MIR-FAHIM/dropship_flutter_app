import 'package:get/get.dart';

import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';

enum StoreTab {
  information('information', 'Information'),
  pages('product-pages', 'Product Pages'),
  orders('orders', 'Orders');

  const StoreTab(this.code, this.label);

  /// As in the page's address.
  final String code;
  final String label;
}

/// My Store: which of its three tabs is open. The address says it, so Back
/// returns to the same tab.
class MyStoreController extends GetxController {
  MyStoreController(this.root);

  final RootDropshipperController root;

  final tab = StoreTab.information.obs;

  static bool owns(String path) =>
      path.split('?').first == DropshipperPaths.storeProfile;

  static StoreTab tabIn(String path) {
    final code = Uri.tryParse(path)?.queryParameters['tab'];
    return StoreTab.values.firstWhere(
      (tab) => tab.code == code,
      orElse: () => StoreTab.information,
    );
  }

  static String address(StoreTab tab) => tab == StoreTab.information
      ? DropshipperPaths.storeProfile
      : '${DropshipperPaths.storeProfile}?tab=${tab.code}';

  @override
  void onInit() {
    super.onInit();
    ever(root.path, _opened);
    _opened(root.path.value);
  }

  void _opened(String path) {
    if (owns(path)) tab.value = tabIn(path);
  }

  void choose(StoreTab chosen) {
    if (chosen == tab.value) return;
    root.tracker.track('store.tab_change', value: chosen.code);
    // Not root.open: a tab is no page to go back to.
    root.path.value = address(chosen);
  }
}
