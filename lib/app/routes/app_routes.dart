part of 'app_pages.dart';

abstract class Routes {
  Routes._();

  static const ROOT = _Paths.ROOT;
  static const ROOT_ADMIN = _Paths.ROOT_ADMIN;
  static const ROOT_DROPSHIPPER = _Paths.ROOT_DROPSHIPPER;
  static const ROOT_SUPPLIER = _Paths.ROOT_SUPPLIER;
  static const SPLASHSCREEN = _Paths.SPLASHSCREEN;
  static const LOGIN = _Paths.LOGIN;
  static const REGISTER = _Paths.REGISTER;
  static const FORGOT_PASSWORD = _Paths.FORGOT_PASSWORD;
  static const ORDER_DETAILS_ADMIN = _Paths.ORDER_DETAILS_ADMIN;
  static const POTENTIAL_DROPSHIPPERS_ADMIN =
      _Paths.POTENTIAL_DROPSHIPPERS_ADMIN;

  static String forUserType(String? userType) {
    switch (userType?.trim().toLowerCase()) {
      case 'admin':
      case 'root_admin':
        return ROOT_ADMIN;
      case 'dropshipper':
      case 'root_dropshipper':
        return ROOT_DROPSHIPPER;
      case 'supplier':
      case 'root_supplier':
        return ROOT_SUPPLIER;
      default:
        return ROOT;
    }
  }
}

abstract class _Paths {
  static const ROOT = '/root';
  static const ROOT_ADMIN = '/root/admin';
  static const ROOT_DROPSHIPPER = '/root/dropshipper';
  static const ROOT_SUPPLIER = '/root/supplier';
  static const SPLASHSCREEN = '/splash';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const FORGOT_PASSWORD = '/forgot-password';
  static const ORDER_DETAILS_ADMIN = '/root/admin/order-details';
  static const POTENTIAL_DROPSHIPPERS_ADMIN =
      '/root/admin/potential-dropshippers';
}
