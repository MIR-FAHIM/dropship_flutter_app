import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modules/admin_panel/order_details_admin/binding/order_details_admin_binding.dart';
import '../modules/admin_panel/order_details_admin/view/order_details_admin_view.dart';
import '../modules/admin_panel/potential_dropshippers_admin/binding/potential_dropshippers_binding.dart';
import '../modules/admin_panel/potential_dropshippers_admin/view/potential_dropshippers_view.dart';
import '../modules/forgot_password/binding/forgot_password_binding.dart';
import '../modules/forgot_password/view/forgot_password_view.dart';
import '../modules/login/binding/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/register/binding/register_binding.dart';
import '../modules/register/view/register_view.dart';
import '../modules/root/views/root_view.dart';
import '../modules/root/binding/root_binding.dart';
import '../modules/root/binding/root_dropshipper_binding.dart';
import '../modules/root/views/root_admin_view.dart';
import '../modules/root/views/root_dropshipper_view.dart';
import '../modules/root/views/root_supplier_view.dart';
import '../modules/splash/binding/splash_binding.dart';
import '../modules/splash/view/splash_screen_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASHSCREEN;

  static final routes = <GetPage>[
    GetPage(
      name: _Paths.SPLASHSCREEN,
      page: () => const SplashscreenView(),
      binding: SplashscreenBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: _Paths.FORGOT_PASSWORD,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: _Paths.ROOT,
      page: () => const RootView(),
      binding: RootBinding(),
    ),
    GetPage(
      name: _Paths.ROOT_ADMIN,
      page: () => const RootAdminView(),
      binding: RootBinding(),
    ),
    GetPage(
      name: _Paths.ROOT_DROPSHIPPER,
      page: () => const RootDropshipperView(),
      binding: RootDropshipperBinding(),
    ),
    GetPage(
      name: _Paths.ROOT_SUPPLIER,
      page: () => const RootSupplierView(),
      binding: RootBinding(),
    ),
    GetPage(
      name: _Paths.ORDER_DETAILS_ADMIN,
      page: () => const OrderDetailsAdminView(),
      binding: OrderDetailsAdminBinding(),
    ),
    // The admin menu shows the same page inside ROOT_ADMIN.
    GetPage(
      name: _Paths.POTENTIAL_DROPSHIPPERS_ADMIN,
      page: () => Scaffold(
        appBar: AppBar(title: const Text('Potential Dropshippers')),
        body: const PotentialDropshippersView(),
      ),
      binding: PotentialDropshippersBinding(),
    ),
  ];
}
