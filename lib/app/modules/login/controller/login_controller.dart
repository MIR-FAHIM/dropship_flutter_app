import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../routes/app_pages.dart';
import '../../../services/auth_service.dart';
import '../../../services/firebase_messaging_service.dart';
import '../models/login_identifier.dart';
import '../models/login_response.dart';
import '../repositories/login_repositories.dart';
import '../views/widgets/account_activation_sheet.dart';

/// Same rules as the website's login page. All account types sign in here.
class LoginController extends GetxController {
  LoginController(this._repository);

  final LoginRepositories _repository;
  final _storage = GetStorage();

  final identifierController = TextEditingController();
  final passwordController = TextEditingController();

  final hidePassword = true.obs;
  final rememberMe = true.obs;
  final agreedToPolicy = false.obs;
  final loading = false.obs;
  final formError = ''.obs;

  /// Why the user was signed out, shown once.
  final authNotice = ''.obs;

  /// Good news from the page before, e.g. "Password reset successfully".
  final successNotice = ''.obs;
  final deviceToken = ''.obs;

  static const _rememberKey = 'remember_me';
  static const _identifierKey = 'saved_identifier';
  static const _policyKey = 'agreed_policy';

  /// Arguments: `{'email': …, 'notice': …}`, both optional.
  @override
  void onInit() {
    super.onInit();
    rememberMe.value = _storage.read<bool>(_rememberKey) ?? true;
    agreedToPolicy.value = _storage.read<bool>(_policyKey) ?? false;

    final arguments = Get.arguments;
    final email = arguments is Map ? arguments['email']?.toString() ?? '' : '';
    identifierController.text = email.isNotEmpty
        ? email
        : rememberMe.value
        ? _storage.read<String>(_identifierKey) ?? ''
        : '';
    if (arguments is Map) {
      successNotice.value = arguments['notice']?.toString() ?? '';
    }
    authNotice.value = Get.find<AuthService>().takeLoginNotice() ?? '';
    unawaited(getDeviceToken());
  }

  @override
  void onClose() {
    identifierController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void clearError() => formError.value = '';

  /// Back to the login page from register or forgot password.
  static void reopen({required String email, String notice = ''}) {
    if (!Get.isRegistered<LoginController>()) {
      Get.offAllNamed(
        Routes.LOGIN,
        arguments: {'email': email, 'notice': notice},
      );
      return;
    }
    final login = Get.find<LoginController>()
      ..clearError()
      ..successNotice.value = notice
      ..authNotice.value = '';
    if (email.isNotEmpty) login.identifierController.text = email;
    login.passwordController.clear();
    Get.until((route) => route.settings.name == Routes.LOGIN || route.isFirst);
  }

  void openForgotPassword() {
    final typed = identifierController.text.trim();
    Get.toNamed(
      Routes.FORGOT_PASSWORD,
      arguments: {'email': typed.contains('@') ? typed : ''},
    );
  }

  Future<String> getDeviceToken() async {
    if (Firebase.apps.isEmpty) return deviceToken.value = '';
    try {
      final token = await FireBaseMessagingService.token().timeout(
        const Duration(seconds: 6),
      );
      return deviceToken.value = token ?? '';
    } catch (error) {
      // Login works without it; only push messages are missing.
      debugPrint('Could not get a messaging token: ${error.runtimeType}');
      return deviceToken.value = '';
    }
  }

  Future<void> login() async {
    if (loading.value || !agreedToPolicy.value) return;
    clearError();

    final typed = identifierController.text.trim();
    final password = passwordController.text;
    final identifier = LoginIdentifier.parse(typed);
    if (identifier == null) {
      formError.value = 'সঠিক ইমেইল অথবা মোবাইল নম্বর দিন (যেমন: 017XXXXXXXX)।';
      return;
    }
    if (password.isEmpty) {
      formError.value = 'আপনার পাসওয়ার্ড দিন।';
      return;
    }

    loading.value = true;
    try {
      final reply = await _repository.userLogin(
        identifier,
        password,
        deviceToken: await getDeviceToken(),
      );
      if (isClosed) return;

      final session = LoginResponse.fromJson(reply.body).session;
      if (reply.ok && session != null) {
        await _rememberLogin(typed);
        final auth = Get.find<AuthService>();
        await auth.setUser(session);
        await auth.setFirstLoggedOrNot();
        Get.offAllNamed(Routes.forUserType(session.userType));
      } else if (needsActivation(reply.message)) {
        showAccountActivationSheet(
          message: reply.message,
          identifier: identifier.value,
        );
      } else if (reply.status == 401) {
        formError.value =
            'ইমেইল/মোবাইল নম্বর অথবা পাসওয়ার্ড ভুল হয়েছে। আবার চেষ্টা করুন।';
      } else {
        formError.value = reply.problem('লগইন ব্যর্থ হয়েছে!');
      }
    } finally {
      if (!isClosed) loading.value = false;
    }
  }

  static bool needsActivation(String message) {
    final text = message.toLowerCase();
    return text.contains('activate your account') ||
        text.contains('activate account') ||
        text.contains('account activation') ||
        text.contains('need to activate');
  }

  /// The password itself is never stored; the phone's password manager may.
  Future<void> _rememberLogin(String typed) async {
    await _storage.write(_rememberKey, rememberMe.value);
    if (rememberMe.value) {
      await _storage.write(_identifierKey, typed);
      await _storage.write(_policyKey, true);
    } else {
      await _storage.remove(_identifierKey);
      await _storage.remove(_policyKey);
    }
  }
}
