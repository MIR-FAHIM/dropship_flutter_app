import 'package:get/get.dart';

import '../../dropshipper_panel/checkout_dropshipper/binding/checkout_dropshipper_binding.dart';
import '../../dropshipper_panel/claude_dropshipper/binding/claude_binding.dart';
import '../../dropshipper_panel/content_dropshipper/binding/content_binding.dart';
import '../../dropshipper_panel/experts_dropshipper/binding/experts_binding.dart';
import '../../dropshipper_panel/facebook_dropshipper/binding/facebook_binding.dart';
import '../../dropshipper_panel/help_dropshipper/binding/help_dropshipper_binding.dart';
import '../../dropshipper_panel/home_dropshipper/binding/home_dropshipper_binding.dart';
import '../../dropshipper_panel/money_dropshipper/binding/money_dropshipper_binding.dart';
import '../../dropshipper_panel/my_store_dropshipper/binding/my_store_binding.dart';
import '../../dropshipper_panel/orders_dropshipper/binding/orders_dropshipper_binding.dart';
import '../../dropshipper_panel/partnership_dropshipper/binding/partnership_binding.dart';
import '../../dropshipper_panel/products_dropshipper/binding/products_dropshipper_binding.dart';
import '../../dropshipper_panel/profile_dropshipper/binding/profile_dropshipper_binding.dart';
import '../../dropshipper_panel/sourcing_dropshipper/binding/sourcing_binding.dart';
import '../../dropshipper_panel/stores_dropshipper/binding/stores_dropshipper_binding.dart';
import '../../dropshipper_panel/take_care_dropshipper/binding/take_care_binding.dart';
import '../../dropshipper_panel/team_dropshipper/binding/team_dropshipper_binding.dart';
import '../../dropshipper_panel/website_dropshipper/binding/website_binding.dart';
import '../controller/root_dropshipper_controller.dart';
import '../repository/root_dropshipper_repository.dart';

/// Each dropshipper feature adds its own binding here.
class RootDropshipperBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => const RootDropshipperRepository(), fenix: true);
    Get.lazyPut(
      () => RootDropshipperController(Get.find<RootDropshipperRepository>()),
      fenix: true,
    );
    HomeDropshipperBinding().dependencies();
    ProductsDropshipperBinding().dependencies();
    CheckoutDropshipperBinding().dependencies();
    OrdersDropshipperBinding().dependencies();
    MoneyDropshipperBinding().dependencies();
    HelpDropshipperBinding().dependencies();
    TakeCareBinding().dependencies();
    TeamDropshipperBinding().dependencies();
    StoresDropshipperBinding().dependencies();
    SourcingBinding().dependencies();
    ContentBinding().dependencies();
    ExpertsBinding().dependencies();
    PartnershipBinding().dependencies();
    MyStoreBinding().dependencies();
    FacebookBinding().dependencies();
    WebsiteBinding().dependencies();
    ClaudeBinding().dependencies();
    ProfileDropshipperBinding().dependencies();
  }
}
