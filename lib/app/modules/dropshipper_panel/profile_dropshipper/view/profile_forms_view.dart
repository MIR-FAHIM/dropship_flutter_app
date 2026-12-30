import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/profile_dropshipper_controller.dart';
import 'profile_form_page.dart';

/// Shows [child] once the profile is there, so an empty form is never saved
/// over real values.
class _WhenLoaded extends GetView<ProfileDropshipperController> {
  const _WhenLoaded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.profile.isNotEmpty) return child;
    return Center(
      child: controller.loading.value
          ? const CircularProgressIndicator()
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const HomeText('প্রোফাইল তথ্য লোড করা যায়নি।'),
                  TextButton(
                    onPressed: controller.load,
                    child: const Text('আবার চেষ্টা করুন'),
                  ),
                ],
              ),
            ),
    );
  });
}

/// Name, shop name (printed on invoices) and address.
class ProfileInfoView extends GetView<ProfileDropshipperController> {
  const ProfileInfoView({super.key});

  @override
  Widget build(BuildContext context) => _WhenLoaded(
    child: ProfileFormPage(
      icon: Icons.person_outline_rounded,
      title: 'ব্যক্তিগত তথ্য',
      note: 'আপনার নাম, শপ বা পেইজ নাম ও ঠিকানা।',
      children: [
        AuthField(
          label: 'আপনার নাম',
          isRequired: true,
          controller: controller.name,
          maxLength: 255,
          textCapitalization: TextCapitalization.words,
        ),
        AuthField(
          label: 'শপ বা পেইজ নাম',
          isRequired: true,
          controller: controller.businessName,
          maxLength: 255,
          hint: 'যেমন: Fahim Shop',
          helper: 'ইনভয়েসে আপনার এই পেজ নেম উল্লেখ থাকবে।',
        ),
        AuthField(
          label: 'ঠিকানা',
          controller: controller.address,
          maxLength: 1000,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
        ),
        _SaveArea(error: controller.infoError, onSave: controller.saveInfo),
      ],
    ),
  );
}

/// Support number, WhatsApp, and whether the support number is on the invoice.
class ProfileContactView extends GetView<ProfileDropshipperController> {
  const ProfileContactView({super.key});

  @override
  Widget build(BuildContext context) => _WhenLoaded(
    child: ProfileFormPage(
      icon: Icons.phone_outlined,
      title: 'যোগাযোগ',
      note: 'লগইন নাম্বার বা ইমেইল বদলাতে আমাদের সাপোর্টে যোগাযোগ করুন।',
      children: [
        _locked('লগইন মোবাইল নাম্বার', 'phone'),
        _locked('লগইন ইমেইল', 'email'),
        const SizedBox(height: 8),
        AuthField(
          label: 'সাপোর্ট নাম্বার',
          controller: controller.supportPhone,
          keyboardType: TextInputType.phone,
          hint: '017XXXXXXXX',
          helper:
              'যে নাম্বারে আপনাকে সব সময় পাওয়া যাবে। WhatsApp থাকলে ভালো।',
        ),
        _useMain(controller.supportPhone),
        AuthField(
          label: 'WhatsApp নাম্বার',
          controller: controller.whatsapp,
          keyboardType: TextInputType.phone,
          hint: '017XXXXXXXX',
          textInputAction: TextInputAction.done,
        ),
        _useMain(controller.whatsapp),
        Obx(
          () => SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: controller.supportOnInvoice.value,
            onChanged: (on) => controller.supportOnInvoice.value = on,
            activeTrackColor: AppColors.primaryColor,
            inactiveTrackColor: const Color(0xFF0B111C),
            inactiveThumbColor: AppColors.homeTextColor3,
            title: Text(
              'সাপোর্ট নাম্বার ইনভয়েসে দেখাবেন?',
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: HomeText(
              'ডেলিভারিম্যান কাস্টমারকে কল করে না পেলে আপনার নাম্বারে কল '
              'করবে। এতে রিটার্ন কমবে।',
              size: 12,
              color: AppColors.homeTextColor3,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _SaveArea(
          error: controller.contactError,
          onSave: controller.saveContact,
        ),
      ],
    ),
  );

  Widget _useMain(TextEditingController field) => Align(
    alignment: Alignment.centerRight,
    child: Transform.translate(
      offset: const Offset(0, -12),
      child: HomeSmallButton(
        'মেইন নাম্বার দিন',
        onTap: () => controller.useLoginNumber(field),
      ),
    ),
  );

  Widget _locked(String label, String key) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Icon(
          Icons.lock_outline_rounded,
          size: 15,
          color: AppColors.homeTextColor3,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label: ${controller.profile[key] ?? '—'}',
            style: TextStyle(
              color: AppColors.homeTextColor2,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SaveArea extends GetView<ProfileDropshipperController> {
  const _SaveArea({required this.error, required this.onSave});

  final RxString error;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => Obx(
    () => Column(
      children: [
        if (error.isNotEmpty) AuthBanner(error.value),
        AuthButton(
          label: 'সেভ করুন',
          icon: Icons.check_rounded,
          loading: controller.saving.value,
          loadingLabel: 'সেভ হচ্ছে...',
          onTap: onSave,
        ),
      ],
    ),
  );
}
