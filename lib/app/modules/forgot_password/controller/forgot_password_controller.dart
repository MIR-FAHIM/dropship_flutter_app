import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../login/controller/login_controller.dart';
import '../../login/models/login_identifier.dart';
import '../repository/forgot_password_repository.dart';

/// Step 1: email → code. Step 2: code + new password → back to login.
class ForgotPasswordController extends GetxController {
  ForgotPasswordController(this._repository);

  final ForgotPasswordRepository _repository;

  final email = TextEditingController();
  final otp = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  final codeSent = false.obs;
  final sending = false.obs;
  final resetting = false.obs;
  final message = ''.obs;
  final error = ''.obs;
  final hidePassword = true.obs;
  final hideConfirm = true.obs;

  /// Seconds left until the code expires / a new one can be asked for.
  final expiresIn = 0.obs;
  final resendIn = 0.obs;
  DateTime? _expiresAt;
  DateTime? _resendAt;
  Timer? _clock;

  @override
  void onInit() {
    super.onInit();
    final arguments = Get.arguments;
    if (arguments is Map) email.text = arguments['email']?.toString() ?? '';
  }

  @override
  void onClose() {
    _clock?.cancel();
    email.dispose();
    otp.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.onClose();
  }

  static String clock(int seconds) =>
      '${seconds ~/ 60}:${'${seconds % 60}'.padLeft(2, '0')}';

  void _tick() {
    int left(DateTime? until) {
      if (until == null) return 0;
      final ms = until.difference(DateTime.now()).inMilliseconds;
      return ms <= 0 ? 0 : (ms / 1000).ceil();
    }

    expiresIn.value = left(_expiresAt);
    resendIn.value = left(_resendAt);
    if (expiresIn.value == 0 && resendIn.value == 0) _clock?.cancel();
  }

  Future<void> sendCode() async {
    if (sending.value) return;
    final address = email.text.trim();
    if (address.isEmpty) {
      error.value = 'Email is required';
      return;
    }
    if (!LoginIdentifier.isEmail(address)) {
      error.value = 'Please enter a valid email address';
      return;
    }
    error.value = '';
    message.value = '';
    sending.value = true;
    final reply = await _repository.sendCode(address);
    if (isClosed) return;
    sending.value = false;
    if (!reply.ok) {
      error.value = reply.problem('Could not send password reset OTP');
      return;
    }

    final now = DateTime.now();
    int seconds(String key, int fallback) =>
        int.tryParse('${reply.dataMap[key]}') ?? fallback;
    _expiresAt = now.add(Duration(seconds: seconds('expires_in_seconds', 300)));
    _resendAt = now.add(
      Duration(seconds: seconds('resend_available_in_seconds', 60)),
    );
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _tick();
    codeSent.value = true;
    message.value =
        'If this email is registered, a password reset code has been sent.';
  }

  void changeEmail() {
    _clock?.cancel();
    _expiresAt = null;
    _resendAt = null;
    otp.clear();
    password.clear();
    confirmPassword.clear();
    message.value = '';
    error.value = '';
    codeSent.value = false;
  }

  String? _problem() {
    if (!RegExp(r'^\d{6}$').hasMatch(otp.text)) {
      return 'OTP must be exactly 6 digits';
    }
    if (password.text.isEmpty) return 'New password is required';
    if (password.text.length < 5) {
      return 'Password must be at least 5 characters';
    }
    if (confirmPassword.text != password.text) {
      return 'Confirm password must match new password';
    }
    return null;
  }

  Future<void> resetPassword() async {
    if (resetting.value) return;
    message.value = '';
    error.value = _problem() ?? '';
    if (error.isNotEmpty) return;

    resetting.value = true;
    final reply = await _repository.resetPassword(
      email: email.text.trim(),
      otp: otp.text,
      password: password.text,
      confirmation: confirmPassword.text,
    );
    if (isClosed) return;
    resetting.value = false;
    if (!reply.ok) {
      error.value = reply.problem('Password reset failed');
      return;
    }
    LoginController.reopen(
      email: email.text.trim(),
      notice:
          'Password reset successfully. '
          'Please login with your new password.',
    );
  }
}
