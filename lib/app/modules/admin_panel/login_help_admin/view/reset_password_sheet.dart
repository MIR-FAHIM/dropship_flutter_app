import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../controller/login_help_controller.dart';
import '../controller/reset_password_controller.dart';
import '../model/login_help_model.dart';

const _sheetBg = Color(0xFF101725);
const _fieldBg = Color(0xFF090D13);
const _border = Color(0xFF1E293B);

/// Admin sets a new password for one dropshipper (web: AdminResetPasswordCard).
/// Returns the new password when it was changed, so it can be sent to them.
Future<String?> showResetPasswordSheet(
  BuildContext context,
  LoginHelpController help,
  LoginHelpPerson person,
) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _sheetBg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: _border),
    ),
    builder: (_) => GetBuilder<ResetPasswordController>(
      init: ResetPasswordController(),
      global: false,
      dispose: (state) => state.controller?.onDelete(),
      builder: (form) =>
          _ResetPasswordSheet(form: form, help: help, person: person),
    ),
  );
}

class _ResetPasswordSheet extends StatelessWidget {
  const _ResetPasswordSheet({
    required this.form,
    required this.help,
    required this.person,
  });

  final ResetPasswordController form;
  final LoginHelpController help;
  final LoginHelpPerson person;

  Future<void> _submit(BuildContext context) async {
    if (form.isSaving.value || !form.validate()) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: _sheetBg,
        title: Text(
          'পাসওয়ার্ড পরিবর্তন করবেন?',
          style: TextStyle(color: AppColors.homeTextColor1, fontSize: 17),
        ),
        content: Text(
          '${person.displayName}-কে সব ডিভাইস থেকে লগআউট করা হবে।',
          style: TextStyle(color: AppColors.homeTextColor2, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('না'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.redColor),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('হ্যাঁ, পরিবর্তন করুন'),
          ),
        ],
      ),
    );
    if (sure != true) return;

    final password = form.password.text;
    form.isSaving.value = true;
    final error = await help.resetPassword(
      person,
      password: password,
      confirmation: form.confirmation.text,
      note: form.note.text,
    );
    if (!context.mounted) return;
    form.isSaving.value = false;
    form.serverError.value = error;
    if (error == null) Navigator.pop(context, password);
  }

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.homeTextColor3;

    Widget field(
      String label,
      TextEditingController controller, {
      String? error,
      bool secret = false,
      String? hint,
      int? maxLength,
    }) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: TextField(
        controller: controller,
        obscureText: secret && form.isHidden.value,
        enableSuggestions: !secret,
        autocorrect: !secret,
        maxLength: maxLength,
        style: TextStyle(color: AppColors.homeTextColor1, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: muted, fontSize: 13.5),
          hintText: hint,
          hintStyle: TextStyle(color: muted, fontSize: 12.5),
          errorText: error,
          filled: true,
          fillColor: _fieldBg,
          counterStyle: TextStyle(color: muted, fontSize: 11),
          suffixIcon: secret
              ? IconButton(
                  tooltip: form.isHidden.value ? 'Show' : 'Hide',
                  onPressed: form.isHidden.toggle,
                  icon: Icon(
                    form.isHidden.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: muted,
                    size: 20,
                  ),
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _border),
          ),
        ),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.key_rounded, color: AppColors.golden),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reset password',
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          [
                            person.displayName,
                            person.phone.isEmpty ? person.email : person.phone,
                          ].where((v) => v.isNotEmpty).join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.golden.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'নতুন পাসওয়ার্ড সেট করলে ড্রপশিপারকে সব ডিভাইস থেকে লগআউট করা হবে। পাসওয়ার্ডটি নিরাপদ উপায়ে তাকে জানিয়ে দিন। এই কাজটি লগে আপনার নামে রেকর্ড হবে।',
                  style: TextStyle(
                    color: AppColors.golden,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),
              field(
                'নতুন পাসওয়ার্ড',
                form.password,
                error: form.passwordError.value,
                secret: true,
              ),
              field(
                'পাসওয়ার্ড নিশ্চিত করুন',
                form.confirmation,
                error: form.confirmationError.value,
                secret: true,
              ),
              field(
                'কারণ / নোট (ঐচ্ছিক)',
                form.note,
                hint: 'যেমন: ফোনে অনুরোধ করেছেন',
                maxLength: 250,
              ),
              if (form.serverError.value != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    form.serverError.value!,
                    style: TextStyle(color: AppColors.redTextColor, fontSize: 13),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.redColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: form.isSaving.value ? null : () => _submit(context),
                icon: form.isSaving.value
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.key_rounded, size: 18),
                label: const Text('নতুন পাসওয়ার্ড সেট করুন'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
