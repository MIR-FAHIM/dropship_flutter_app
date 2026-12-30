import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../admin_panel/lead_admin/view/lead_admin_helpers.dart'
    show showLeadSnack;
import '../repository/profile_dropshipper_repository.dart';

/// Same rules as the website. Other devices are signed out, this one stays in.
class ChangePasswordController extends GetxController {
  ChangePasswordController(this._repository);

  final ProfileDropshipperRepository _repository;

  static const minLength = 5;

  final current = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();

  final hidden = true.obs;
  final saving = false.obs;

  /// Field name (as in the API) → message.
  final errors = <String, String>{}.obs;
  final generalError = ''.obs;

  @override
  void onClose() {
    current.dispose();
    password.dispose();
    confirmation.dispose();
    super.onClose();
  }

  void edited(String field) {
    errors.remove(field);
    generalError.value = '';
  }

  Map<String, String> _validate() {
    final next = password.text;
    return {
      if (current.text.isEmpty) 'current_password': 'বর্তমান পাসওয়ার্ড দিন।',
      if (next.isEmpty)
        'password': 'নতুন পাসওয়ার্ড দিন।'
      else if (next.length < minLength)
        'password': 'পাসওয়ার্ড কমপক্ষে $minLength অক্ষরের হতে হবে।'
      else if (next == current.text)
        'password': 'নতুন পাসওয়ার্ড বর্তমান পাসওয়ার্ড থেকে আলাদা হতে হবে।',
      if (confirmation.text.isEmpty)
        'password_confirmation': 'নতুন পাসওয়ার্ডটি আবার লিখুন।'
      else if (next.isNotEmpty && confirmation.text != next)
        'password_confirmation': 'দুটি পাসওয়ার্ড মিলছে না।',
    };
  }

  Future<void> save() async {
    if (saving.value) return;
    generalError.value = '';
    errors.value = _validate();
    if (errors.isNotEmpty) return;
    saving.value = true;
    final reply = await _repository.changePassword({
      'current_password': current.text,
      'password': password.text,
      'password_confirmation': confirmation.text,
    });
    if (isClosed) return;
    saving.value = false;
    if (!reply.ok) {
      errors.value = reply.fieldErrors;
      if (errors.isEmpty) {
        generalError.value = reply.problem('পাসওয়ার্ড পরিবর্তন করা যায়নি');
      }
      return;
    }
    current.clear();
    password.clear();
    confirmation.clear();
    showLeadSnack('পাসওয়ার্ড পরিবর্তন হয়েছে');
  }
}
