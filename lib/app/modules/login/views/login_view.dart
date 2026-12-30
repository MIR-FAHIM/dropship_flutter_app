import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/Color.dart';
import '../../../common/custom_widget/app_version_label.dart';
import '../../../common/site_links.dart';
import '../../../routes/app_pages.dart';
import '../controller/login_controller.dart';
import 'widgets/auth_widgets.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      children: [
        const AuthHeader(
          icon: Icons.local_shipping_rounded,
          title: 'লগইন',
          subtitle: 'আপনার অ্যাকাউন্টে লগইন করুন',
        ),
        const SizedBox(height: 24),
        AuthCard(
          children: [
            Obx(
              () => Column(
                children: [
                  if (controller.authNotice.isNotEmpty)
                    AuthBanner(
                      controller.authNotice.value,
                      tone: AuthTone.warning,
                    ),
                  if (controller.successNotice.isNotEmpty)
                    AuthBanner(
                      controller.successNotice.value,
                      tone: AuthTone.success,
                    ),
                ],
              ),
            ),
            AutofillGroup(child: _form()),
            _options(),
            const SizedBox(height: 10),
            _policy(),
            const SizedBox(height: 16),
            Obx(
              () => controller.formError.isEmpty
                  ? const SizedBox.shrink()
                  : AuthBanner(controller.formError.value),
            ),
            Obx(
              () => AuthButton(
                label: 'লগইন করুন',
                loading: controller.loading.value,
                loadingLabel: 'লগইন হচ্ছে...',
                onTap: controller.agreedToPolicy.value
                    ? controller.login
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            _support(),
            const AuthDivider(),
            Text(
              'এখনো অ্যাকাউন্ট নেই?',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.homeTextColor3, fontSize: 13),
            ),
            const SizedBox(height: 10),
            AuthOutlineButton(
              label: 'এখনই রেজিস্টার করুন',
              icon: Icons.person_add_alt_1_rounded,
              onTap: () => Get.toNamed(Routes.REGISTER),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => SiteLinks.openSite('/partner/register'),
              child: Text(
                'মার্কেটিং পার্টনার হতে চান? পার্টনার হিসেবে আবেদন করুন →',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.accentBlue,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        const AuthFooter(),
        const SizedBox(height: 12),
        const AppVersionLabel(),
      ],
    );
  }

  Widget _form() {
    return Column(
      children: [
        AuthField(
          label: 'ইমেইল অথবা মোবাইল নম্বর',
          hint: 'ইমেইল বা 017XXXXXXXX',
          icon: Icons.person_outline_rounded,
          controller: controller.identifierController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username],
          onChanged: (_) => controller.clearError(),
        ),
        Obx(
          () => AuthField(
            label: 'পাসওয়ার্ড',
            hint: 'আপনার পাসওয়ার্ড দিন',
            icon: Icons.lock_outline_rounded,
            controller: controller.passwordController,
            obscure: controller.hidePassword.value,
            onToggleObscure: controller.hidePassword.toggle,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onChanged: (_) => controller.clearError(),
            onSubmitted: controller.login,
          ),
        ),
      ],
    );
  }

  Widget _options() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        InkWell(
          onTap: controller.rememberMe.toggle,
          borderRadius: BorderRadius.circular(8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => _Tick(
                  value: controller.rememberMe.value,
                  onChanged: controller.rememberMe.toggle,
                ),
              ),
              Flexible(
                child: Text(
                  'আমাকে মনে রাখুন',
                  style: TextStyle(
                    color: AppColors.homeTextColor2,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: controller.openForgotPassword,
          child: Text(
            'পাসওয়ার্ড ভুলে গেছেন?',
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _policy() {
    TextStyle style(Color color) =>
        TextStyle(color: color, fontSize: 12.5, height: 1.5);
    Widget link(String label, String path) => InkWell(
      onTap: () => SiteLinks.openSite(path),
      child: Text(
        label,
        style: style(
          AppColors.primaryColor,
        ).copyWith(fontWeight: FontWeight.w700),
      ),
    );
    final plain = style(AppColors.homeTextColor2);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => _Tick(
            key: const ValueKey('agree-policy'),
            value: controller.agreedToPolicy.value,
            onChanged: controller.agreedToPolicy.toggle,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              children: [
                Text('আমি ', style: plain),
                link('Privacy Policy', '/privacy-policy'),
                Text(' এবং ', style: plain),
                link('Terms & Conditions', '/terms-and-conditions'),
                Text(' পড়েছি এবং সম্মত আছি।', style: plain),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _support() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'লগইন করতে সমস্যা হচ্ছে? সাহায্যের জন্য আমাদের WhatsApp-এ '
            'মেসেজ করুন।',
            style: TextStyle(
              color: AppColors.homeTextColor3,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.filled(
          tooltip: 'WhatsApp',
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFF25D366),
            foregroundColor: Colors.white,
          ),
          onPressed: () => SiteLinks.openWhatsApp(
            'আমি ResellerBrain-এ লগইন করতে পারছি না। দয়া করে সাহায্য করবেন?',
          ),
          icon: const Icon(Icons.chat_rounded, size: 20),
        ),
      ],
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({super.key, required this.value, required this.onChanged});

  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Checkbox(
    value: value,
    onChanged: (_) => onChanged(),
    visualDensity: VisualDensity.compact,
    activeColor: AppColors.primaryColor,
    checkColor: AppColors.textColorBlack,
    side: const BorderSide(color: Color(0xFF4B6080), width: 1.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
  );
}
