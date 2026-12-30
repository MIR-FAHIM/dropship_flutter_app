import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../login/views/widgets/auth_widgets.dart';
import '../controller/change_password_controller.dart';
import 'profile_form_page.dart';

class ChangePasswordView extends GetView<ChangePasswordController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) => ProfileFormPage(
    icon: Icons.key_rounded,
    title: 'পাসওয়ার্ড পরিবর্তন',
    note: 'পাসওয়ার্ড কমপক্ষে ৫ অক্ষরের হতে হবে।',
    children: [
      Obx(
        () => Column(
          children: [
            _field(
              'বর্তমান পাসওয়ার্ড',
              controller.current,
              'current_password',
              AutofillHints.password,
            ),
            _field(
              'নতুন পাসওয়ার্ড',
              controller.password,
              'password',
              AutofillHints.newPassword,
            ),
            _field(
              'নতুন পাসওয়ার্ড নিশ্চিত করুন',
              controller.confirmation,
              'password_confirmation',
              AutofillHints.newPassword,
            ),
            const AuthBanner(
              'পাসওয়ার্ড পরিবর্তনের পর অন্য সব ডিভাইস থেকে আপনাকে লগআউট করা '
              'হবে। এই ডিভাইসে আপনি লগইন থাকবেন।',
              tone: AuthTone.info,
            ),
            if (controller.generalError.isNotEmpty)
              AuthBanner(controller.generalError.value),
            AuthButton(
              label: 'পাসওয়ার্ড পরিবর্তন করুন',
              icon: Icons.check_rounded,
              loading: controller.saving.value,
              loadingLabel: 'পরিবর্তন হচ্ছে...',
              onTap: controller.save,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _field(
    String label,
    TextEditingController text,
    String key,
    String autofill,
  ) => AuthField(
    label: label,
    controller: text,
    icon: Icons.lock_outline_rounded,
    error: controller.errors[key],
    obscure: controller.hidden.value,
    onToggleObscure: controller.hidden.toggle,
    autofillHints: [autofill],
    onChanged: (_) => controller.edited(key),
  );
}
