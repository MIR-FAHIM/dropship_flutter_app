import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../common/Color.dart';
import '../../login/views/widgets/auth_widgets.dart';
import '../controller/forgot_password_controller.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final codeSent = controller.codeSent.value;
      return AuthScaffold(
        showBack: true,
        children: [
          AuthHeader(
            icon: codeSent
                ? Icons.verified_user_outlined
                : Icons.mail_outline_rounded,
            title: codeSent ? 'Verify OTP' : 'Forgot Password',
            subtitle: codeSent
                ? 'Set a new password for your account'
                : 'Enter your login email to receive a verification OTP code',
          ),
          const SizedBox(height: 24),
          AuthCard(
            children: [
              if (controller.message.isNotEmpty)
                AuthBanner(controller.message.value, tone: AuthTone.success),
              if (codeSent)
                const AuthBanner(
                  'Verification emails can sometimes be filtered by Gmail. '
                  'Please check your Spam / Junk folder if not found in your '
                  'inbox.',
                  title:
                      'Check code in your spam mail if you do not find it in '
                      'your Gmail inbox',
                  tone: AuthTone.warning,
                ),
              if (controller.error.isNotEmpty)
                AuthBanner(controller.error.value),
              if (codeSent) ..._resetForm() else ..._emailForm(),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: const Text('Back to login'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.homeTextColor2,
                ),
              ),
            ],
          ),
          const AuthFooter(),
        ],
      );
    });
  }

  List<Widget> _emailForm() => [
    AuthField(
      label: 'Email',
      hint: 'example@email.com',
      icon: Icons.mail_outline_rounded,
      controller: controller.email,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      onChanged: (_) => controller.error.value = '',
      onSubmitted: controller.sendCode,
    ),
    AuthButton(
      label: 'Send OTP',
      loading: controller.sending.value,
      loadingLabel: 'Sending OTP...',
      onTap: controller.sendCode,
    ),
  ];

  List<Widget> _resetForm() {
    final expires = controller.expiresIn.value;
    final resend = controller.resendIn.value;
    return [
      AuthBanner(
        expires > 0
            ? 'Expires in ${ForgotPasswordController.clock(expires)}.'
            : 'Code expired. Please request a new OTP.',
        title: 'OTP code sent to ${controller.email.text.trim()}',
        tone: AuthTone.info,
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AuthLabel('OTP'),
            TextField(
              controller: controller.otp,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              style: authInputStyle.copyWith(letterSpacing: 4),
              cursorColor: AppColors.primaryColor,
              decoration: authDecoration(
                hint: '6 digit OTP',
                icon: Icons.key_rounded,
              ),
            ),
          ],
        ),
      ),
      AuthField(
        label: 'New Password',
        hint: 'Minimum 5 characters',
        controller: controller.password,
        obscure: controller.hidePassword.value,
        onToggleObscure: controller.hidePassword.toggle,
        autofillHints: const [AutofillHints.newPassword],
      ),
      AuthField(
        label: 'Confirm Password',
        hint: 'Re-enter new password',
        controller: controller.confirmPassword,
        obscure: controller.hideConfirm.value,
        onToggleObscure: controller.hideConfirm.toggle,
        textInputAction: TextInputAction.done,
        onSubmitted: controller.resetPassword,
      ),
      AuthButton(
        label: 'Reset Password',
        loading: controller.resetting.value,
        loadingLabel: 'Resetting Password...',
        onTap: controller.resetPassword,
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: AuthOutlineButton(
              label: controller.sending.value
                  ? 'Sending...'
                  : resend > 0
                  ? 'Resend in ${ForgotPasswordController.clock(resend)}'
                  : 'Resend OTP',
              onTap: controller.sending.value || resend > 0
                  ? null
                  : controller.sendCode,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AuthOutlineButton(
              label: 'Change email',
              color: AppColors.homeTextColor2,
              onTap: controller.changeEmail,
            ),
          ),
        ],
      ),
    ];
  }
}
