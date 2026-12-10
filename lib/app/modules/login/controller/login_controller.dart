import 'package:dropship_flutter_app/app/common/ui.dart';
import 'package:dropship_flutter_app/app/modules/login/repositories/login_repositories.dart';
import 'package:dropship_flutter_app/app/modules/login/models/login_response.dart';
import 'package:dropship_flutter_app/app/routes/app_pages.dart';
import 'package:dropship_flutter_app/app/services/auth_service.dart';
import 'package:dropship_flutter_app/app/services/location_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:permission_handler/permission_handler.dart';

import '../../../common/Color.dart';

class LoginController extends GetxController {
  LoginController(this._repository);

  final LoginRepositories _repository;
  final _storage = GetStorage();
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();
  final identifierFocusNode = FocusNode();
  final passwordFocusNode = FocusNode();
  final packageInfo = PackageInfo.fromPlatform();
  final mobileNumber = ''.obs;
  final imeiNumber = ''.obs;
  final phoneName = ''.obs;
  final phoneModel = ''.obs;

  final password = ''.obs;
  final deviceToken = ''.obs;
  LoginResponse? loginResponse;

  final hidePassword = true.obs;
  final loginTime = DateTime.now().obs;
  bool rememberMe = true;
  bool isIdentifierFocused = false;
  bool isPasswordFocused = false;
  bool isSupported = true;
  late GlobalKey<FormState> loginFormKey;
  @override
  void onInit() {
    final argument = Get.arguments;
    final routeIdentifier = argument is String ? argument : '';
    rememberMe = _storage.read<bool>('remember_me') ?? true;
    final savedIdentifier = _storage.read<String>('saved_identifier') ?? '';
    final initialIdentifier = routeIdentifier.isNotEmpty
        ? routeIdentifier
        : (rememberMe ? savedIdentifier : '');
    identifierController.text = initialIdentifier;
    passwordController.text = password.value;
    mobileNumber.value = initialIdentifier;
    loginFormKey = GlobalKey<FormState>();
    identifierController.addListener(() {
      mobileNumber.value = identifierController.text.trim();
      update();
    });
    passwordController.addListener(() {
      password.value = passwordController.text;
    });
    identifierFocusNode.addListener(() {
      isIdentifierFocused = identifierFocusNode.hasFocus;
      update();
    });
    passwordFocusNode.addListener(() {
      isPasswordFocused = passwordFocusNode.hasFocus;
      update();
    });
    if (Get.isRegistered<LocationService>()) {
      imeiNumber.value = Get.find<LocationService>().imei.value;
    }
    getDeviceToken();
    askingPhonePermission();
    super.onInit();
  }

  @override
  void onClose() {
    identifierController.dispose();
    passwordController.dispose();
    identifierFocusNode.dispose();
    passwordFocusNode.dispose();
    super.onClose();
  }

  void toggleRememberMe() {
    rememberMe = !rememberMe;
    update();
  }

  Future<void> handleLogin() async {
    if (rememberMe) {
      await _storage.write('remember_me', true);
      await _storage.write(
        'saved_identifier',
        identifierController.text.trim(),
      );
    } else {
      await _storage.write('remember_me', false);
      await _storage.remove('saved_identifier');
    }
    await login();
  }

  void showHelpModal() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF101725),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.homeTextColor3.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      CupertinoIcons.question_circle_fill,
                      color: AppColors.primaryColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account Recovery'.tr,
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Need help accessing your account?'.tr,
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'If you forgot your password or need your login credentials reset, please contact your Dropship operations manager or system administrator.'
                    .tr,
                style: TextStyle(
                  color: AppColors.homeTextColor2,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: Get.back,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: AppColors.textColorBlack,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'Got It'.tr,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Future<String> askingPhonePermission() async {
    final PermissionStatus permissionStatus = await _getPhonePermission();
    return permissionStatus.name;
  }

  Future<PermissionStatus> _getPhonePermission() async {
    final PermissionStatus permission = await Permission.phone.status;

    if (permission != PermissionStatus.granted &&
        permission == PermissionStatus.denied) {
      final Map<Permission, PermissionStatus> permissionStatus = await [
        Permission.phone,
      ].request();
      return permissionStatus[Permission.phone] ?? PermissionStatus.restricted;
    } else {
      final Map<Permission, PermissionStatus> permissionStatus = await [
        Permission.phone,
      ].request();
      getDeviceInfo();

      return permissionStatus[Permission.phone] ?? PermissionStatus.restricted;
    }
  }

  getDeviceInfo() async {
    try {} on PlatformException {
      debugPrint('Failed to get platform version.');
    }
  }

  // getSimNumber()async{
  //  bool isPermissionGranted = await MobileNumber.hasPhonePermission;
  //  if (isPermissionGranted) {
  //    final List<SimCard>? simCards = await MobileNumber.getSimCards;
  //    print("numbe are ${simCards!.first.number}");
  //    return simCards;
  //  } else {
  //    //Request Phone Permission
  //  }
  // }
  // void printSimCardsData() async {
  //   print("phone info is start");
  //   try {
  //
  //     final List<SimDataModel> simData = await _simData.getSimData();
  //     print("sim data info is ${simData.first.countryCode}");
  //     print("sim data info is ${simData.first.phoneNumber}");
  //   } on PlatformException catch (e) {
  //     debugPrint("error! code: ${e.code} - message: ${e.message}");
  //   }
  // }
  Future<String> getDeviceToken() async {
    debugPrint('firebase token 5435435');
    if (Firebase.apps.isEmpty) {
      deviceToken.value = '';
      return '';
    }
    try {
      deviceToken.value = await FirebaseMessaging.instance.getToken() ?? '';
      debugPrint('firebase token is 4753987489: ${deviceToken.value}');
      return deviceToken.value;
    } on FirebaseException catch (error) {
      debugPrint('Could not get a messaging token: ${error.code}');
      deviceToken.value = '';
      return '';
    } catch (error) {
      debugPrint('Could not get a messaging token: $error');
      deviceToken.value = '';
      return '';
    }
  }

  Future<void> login() async {
    final form = loginFormKey.currentState;
    if (form == null || !form.validate()) return;
    form.save();

    Ui.customLoaderDialog();
    try {
      final fcmToken = await getDeviceToken();
      final response = await _repository.userLogin(
        mobileNumber.value,
        password.value,
        deviceToken: fcmToken,
      );
      if (response is! Map) {
        throw const FormatException('Unexpected login response');
      }
      loginResponse = LoginResponse.fromJson(
        Map<String, dynamic>.from(response),
      );
      update();

      final session = loginResponse!.session;
      if (session == null) throw StateError(loginResponse!.message);

      final auth = Get.find<AuthService>();
      await auth.setUser(session);
      await auth.setFirstLoggedOrNot();
    } catch (error) {
      if (Get.isDialogOpen == true) Get.back();
      Get.showSnackbar(
        Ui.ErrorSnackBar(
          message: error is StateError ? error.message : error.toString(),
          title: 'Error'.tr,
        ),
      );
      return;
    }

    if (Get.isDialogOpen == true) Get.back();
    final userType = Get.find<AuthService>().currentUser.value.userType;
    Get.offAllNamed(Routes.forUserType(userType));
  }
}
