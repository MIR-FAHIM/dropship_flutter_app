import 'package:get/get.dart';

class RootController extends GetxController {
  final adminTabIndex = 0.obs;
  final selectedDrawerPage = RxnString();
  final isAccountsExpanded = true.obs;

  void toggleAccountsExpanded() {
    isAccountsExpanded.toggle();
  }

  void selectAdminTab(int index) {
    adminTabIndex.value = index;
    selectedDrawerPage.value = null;
  }

  void selectDrawerPage(String page) {
    selectedDrawerPage.value = page;
  }

  void returnToDashboard() {
    adminTabIndex.value = 0;
    selectedDrawerPage.value = null;
  }
}
