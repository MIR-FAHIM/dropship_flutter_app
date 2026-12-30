import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/Color.dart';
import '../../login/views/widgets/auth_widgets.dart';
import '../controller/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      maxWidth: 560,
      children: [
        const AuthHeader(
          icon: Icons.person_add_alt_1_rounded,
          title: 'ড্রপশিপার রেজিস্ট্রেশন',
          subtitle:
              'আমাদের প্ল্যাটফর্মে ড্রপশিপার হিসেবে যুক্ত হয়ে শূন্য '
              'ইনভেস্টমেন্টে আপনার অনলাইন ব্যবসা শুরু করুন',
        ),
        const SizedBox(height: 24),
        AuthCard(
          children: [
            Obx(_fields),
            Obx(_sellerCode),
            Obx(_passwords),
            Obx(_location),
            Obx(_address),
            const AuthBanner(
              'আবেদন জমা দেওয়ার পর আমাদের টিম পর্যালোচনা করে আপনার ড্রপশিপার '
              'অ্যাকাউন্টটি সক্রিয় করে দেবে। অ্যাকাউন্ট সক্রিয় হলে SMS এবং '
              'WhatsApp-এর মাধ্যমে জানতে পারবেন।',
              tone: AuthTone.info,
            ),
            Obx(_problems),
            Obx(
              () => AuthButton(
                label: 'আবেদন জমা দিন',
                loading: controller.submitting.value,
                loadingLabel: 'আবেদন জমা দেওয়া হচ্ছে...',
                onTap: controller.submit,
              ),
            ),
            const AuthDivider(),
            Text(
              'ইতোমধ্যে ড্রপশিপার অ্যাকাউন্ট রয়েছে?',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.homeTextColor3, fontSize: 13),
            ),
            const SizedBox(height: 10),
            AuthOutlineButton(
              label: 'লগইন করুন',
              icon: Icons.login_rounded,
              onTap: controller.goToLogin,
            ),
          ],
        ),
        const AuthFooter(),
      ],
    );
  }

  Widget _fields() {
    final errors = Map.of(controller.errors);
    return Column(
      children: [
        AuthField(
          label: 'পুরো নাম (Full Name)',
          isRequired: true,
          hint: 'যেমন: ইউনুস মোহাম্মদ',
          controller: controller.name,
          maxLength: 191,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          error: errors['name'],
          onChanged: (_) => controller.edited('name'),
        ),
        AuthField(
          label: 'ব্যবসা / পেজের নাম (Business Name)',
          note: '(ঐচ্ছিক)',
          hint: 'যেমন: ইউনিক মার্ট বা আপনার পেজের নাম',
          controller: controller.businessName,
          maxLength: 255,
          error: errors['business_name'],
          onChanged: (_) => controller.edited('business_name'),
        ),
        AuthField(
          label: 'ইমেইল ঠিকানা (Email)',
          isRequired: true,
          hint: 'example@email.com',
          controller: controller.email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          error: errors['email'],
          helper: 'লগইন ইউজারনেম হিসেবে ব্যবহার হবে',
          onChanged: (_) => controller.edited('email'),
        ),
        AuthField(
          label: 'ফোন নম্বর (Phone Number)',
          isRequired: true,
          hint: '017XXXXXXXX',
          controller: controller.phone,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          error: errors['phone'],
          helper: 'অ্যাকাউন্ট অ্যাক্টিভেশন ও বিজ্ঞপ্তির জন্য আবশ্যক',
          onChanged: (_) => controller.edited('phone'),
        ),
      ],
    );
  }

  Widget _sellerCode() {
    const wrong = 'এই সেলার কোডটি সঠিক নয় বা এখন সক্রিয় নেই।';
    final state = controller.codeState.value;
    return AuthField(
      label: 'সেলার কোড (Seller Code)',
      note: '(ঐচ্ছিক)',
      hint: 'যেমন: RS-AB12CD',
      controller: controller.sellerCode,
      maxLength: 12,
      textCapitalization: TextCapitalization.characters,
      error:
          controller.errors['seller_code'] ??
          (state == CodeState.invalid ? wrong : null),
      helper: switch (state) {
        CodeState.checking => 'কোড যাচাই হচ্ছে…',
        CodeState.valid =>
          '✓ আপনি ${controller.codeOwner.value}-এর টিমে যোগ দিচ্ছেন',
        _ =>
          'কোনো সেলার আপনাকে আমন্ত্রণ জানালে তার কোডটি দিন। '
              'পরে আর যোগ করা যাবে না।',
      },
      helperColor: state == CodeState.valid ? AppColors.greenTextColor : null,
      onChanged: (_) => controller.edited('seller_code'),
    );
  }

  Widget _passwords() {
    final hasPassword = controller.hasPassword.value;
    return Column(
      children: [
        AuthField(
          label: 'পাসওয়ার্ড (Password)',
          note: '(ঐচ্ছিক, Min 4)',
          hint: 'কমপক্ষে ৪ ডিজিট বা পিন',
          controller: controller.password,
          obscure: controller.hidePassword.value,
          onToggleObscure: controller.hidePassword.toggle,
          autofillHints: const [AutofillHints.newPassword],
          error: controller.errors['password'],
          helper: 'খালি রাখলে ফোন নম্বর দিয়ে স্বয়ংক্রিয় পাসওয়ার্ড তৈরি হবে',
          onChanged: (_) => controller.edited('password'),
        ),
        AuthField(
          label: 'পাসওয়ার্ড নিশ্চিত করুন (Confirm Password)',
          hint: 'পুনরায় পাসওয়ার্ড লিখুন',
          controller: controller.confirmPassword,
          enabled: hasPassword,
          obscure: controller.hideConfirm.value,
          onToggleObscure: hasPassword ? controller.hideConfirm.toggle : null,
          error: controller.errors['password_confirmation'],
          onChanged: (_) => controller.edited('password_confirmation'),
        ),
      ],
    );
  }

  Widget _location() {
    final loading = controller.loadingPlaces.value;
    final noDivision = controller.divisionId.value == null;
    final noDistrict = controller.districtId.value == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AuthLabel('অবস্থান ও এলাকা (Location)', note: '(ঐচ্ছিক)'),
        _PlaceField(
          hint: loading == 'division'
              ? 'বিভাগ লোড হচ্ছে...'
              : 'বিভাগ বাছুন (Division)',
          places: controller.divisions.toList(),
          value: controller.divisionId.value,
          error: controller.errors['division_id'],
          onChanged: controller.chooseDivision,
        ),
        _PlaceField(
          hint: loading == 'district'
              ? 'জেলা লোড হচ্ছে...'
              : noDivision
              ? 'আগে বিভাগ বাছুন'
              : 'জেলা বাছুন (District)',
          places: controller.districts.toList(),
          value: controller.districtId.value,
          error: controller.errors['district_id'],
          onChanged: controller.chooseDistrict,
        ),
        _PlaceField(
          hint: loading == 'upazila'
              ? 'উপজেলা লোড হচ্ছে...'
              : noDistrict
              ? 'আগে জেলা বাছুন'
              : 'উপজেলা/থানা (Upazila)',
          places: controller.upazilas.toList(),
          value: controller.upazilaId.value,
          error: controller.errors['upazila_id'],
          onChanged: (id) => controller.upazilaId.value = id,
        ),
        const SizedBox(height: 6),
      ],
    );
  }

  Widget _address() {
    return AuthField(
      label: 'বিস্তারিত ঠিকানা (Street / Local Address)',
      note: '${controller.addressLength.value}/300',
      hint: 'রোড, বাড়ি নম্বর, সেক্টর বা এলাকার নাম লিখুন...',
      controller: controller.address,
      maxLines: 2,
      maxLength: 300,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      error: controller.errors['address'],
      onChanged: (_) => controller.edited('address'),
    );
  }

  Widget _problems() {
    final duplicate = controller.duplicateMessage.value;
    if (duplicate.isEmpty) {
      return controller.generalError.isEmpty
          ? const SizedBox.shrink()
          : AuthBanner(controller.generalError.value);
    }
    final waiting = controller.awaitingActivation;
    return AuthBanner(
      duplicate,
      tone: AuthTone.warning,
      title: waiting
          ? 'অ্যাকাউন্টটি অনুমোদনের অপেক্ষায় আছে'
          : 'এই ইমেইলে আগে থেকেই অ্যাকাউন্ট আছে',
      child: Column(
        children: [
          if (waiting) ...[
            AuthOutlineButton(
              label: 'সরাসরি WhatsApp-এ জানান',
              icon: Icons.chat_rounded,
              color: const Color(0xFF25D366),
              onTap: controller.askForActivation,
            ),
            const SizedBox(height: 8),
          ],
          AuthOutlineButton(
            label: 'লগইন পেজে যান',
            icon: Icons.login_rounded,
            onTap: controller.goToLogin,
          ),
        ],
      ),
    );
  }
}

class _PlaceField extends StatelessWidget {
  const _PlaceField({
    required this.hint,
    required this.places,
    required this.value,
    required this.onChanged,
    this.error,
  });

  final String hint;
  final List<Place> places;
  final int? value;
  final String? error;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InputDecorator(
        decoration: authDecoration(
          error: error,
        ).copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 14)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            isExpanded: true,
            value: value,
            dropdownColor: const Color(0xFF172033),
            iconEnabledColor: AppColors.homeTextColor3,
            style: authInputStyle,
            hint: Text(
              hint,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.homeTextColor3, fontSize: 13.5),
            ),
            disabledHint: Text(
              hint,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.homeTextColor3.withValues(alpha: 0.6),
                fontSize: 13.5,
              ),
            ),
            onChanged: places.isEmpty ? null : onChanged,
            items: [
              for (final place in places)
                DropdownMenuItem(
                  value: place.id,
                  child: Text(place.label, overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
