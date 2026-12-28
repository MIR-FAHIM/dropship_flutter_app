import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Fields of one "Reset password" sheet.
class ResetPasswordController extends GetxController {
  static const minLength = 5; // same as the API

  final password = TextEditingController();
  final confirmation = TextEditingController();
  final note = TextEditingController();
  final passwordError = RxnString();
  final confirmationError = RxnString();
  final serverError = RxnString();
  final isHidden = true.obs;
  final isSaving = false.obs;

  bool validate() {
    passwordError.value = password.text.isEmpty
        ? 'নতুন পাসওয়ার্ড দিন।'
        : password.text.length < minLength
        ? 'পাসওয়ার্ড কমপক্ষে $minLength অক্ষরের হতে হবে।'
        : null;
    confirmationError.value = password.text == confirmation.text
        ? null
        : 'দুটি পাসওয়ার্ড মিলছে না।';
    serverError.value = null;
    return passwordError.value == null && confirmationError.value == null;
  }

  @override
  void onClose() {
    password.dispose();
    confirmation.dispose();
    note.dispose();
    super.onClose();
  }
}
