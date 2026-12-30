import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../common/choice_box.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/sourcing_form_controller.dart';
import '../model/sourcing_request.dart';

class SourcingForm extends GetView<SourcingFormController> {
  const SourcingForm({super.key});

  String _t(String en, String bn) => controller.list.t(en, bn);

  Map<String, String> _names(Map<String, TwoNames> choices) => {
    for (final MapEntry(:key, :value) in choices.entries)
      key: controller.list.name(value),
  };

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeCardTitle(
            _t(
              'Submit Product Sourcing Request',
              'প্রোডাক্ট সোর্সিং রিকোয়েস্ট পাঠান',
            ),
          ),
          AuthField(
            label: _t('Product Name', 'পণ্যের নাম'),
            isRequired: true,
            controller: controller.nameField,
            hint: 'Portable Rechargeable Mini Fan',
            maxLength: 255,
            error: controller.errors['product_name'],
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => controller.errors.remove('product_name'),
          ),
          AuthLabel(_t('Product Image', 'পণ্যের ছবি'), isRequired: true),
          _photo(),
          const SizedBox(height: 16),
          ChoiceBox(
            label: _t('Ad Platform', 'অ্যাড প্ল্যাটফর্ম'),
            isRequired: true,
            value: controller.platform.value,
            choices: _names(SourcingRequest.platforms),
            onChanged: controller.platform.call,
          ),
          AuthField(
            label: _t(r'Daily Budget ($)', r'দৈনিক বাজেট ($)'),
            isRequired: true,
            controller: controller.budgetField,
            hint: '50',
            icon: Icons.attach_money_rounded,
            error: controller.errors['daily_budget'],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => controller.errors.remove('daily_budget'),
          ),
          ChoiceBox(
            label: _t('Campaign Status', 'ক্যাম্পেইনের অবস্থা'),
            isRequired: true,
            value: controller.campaign.value,
            choices: _names(SourcingRequest.campaigns),
            onChanged: controller.campaign.call,
          ),
          ChoiceBox(
            label: _t('Confirmation Deadline', 'কনফার্মেশনের সময়সীমা'),
            isRequired: true,
            value: controller.deadline.value,
            choices: _names(SourcingRequest.deadlines),
            onChanged: controller.chooseDeadline,
          ),
          if (controller.deadline.value == 'days')
            AuthField(
              label: _t('Number of days', 'কত দিনের মধ্যে'),
              controller: controller.daysField,
              error: controller.errors['deadline_days'],
              keyboardType: TextInputType.number,
              onChanged: (_) => controller.errors.remove('deadline_days'),
            ),
          if (controller.deadline.value == 'date') _date(context),
          if (controller.urgent)
            AuthBanner(
              _t(
                'Marked urgent: the sourcing team is alerted right away.',
                'জরুরি হিসেবে চিহ্নিত: সোর্সিং টিমকে সাথে সাথে জানানো হবে।',
              ),
              tone: AuthTone.warning,
            ),
          AuthField(
            label: _t('Requirement Note', 'রিকোয়ারমেন্ট নোট'),
            controller: controller.noteField,
            hint: _t(
              'Target price, daily volume, packaging specs...',
              'টার্গেট প্রাইস, দৈনিক অর্ডার, প্যাকেজিং...',
            ),
            maxLines: 3,
            maxLength: 2000,
            error: controller.errors['special_note'],
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            textCapitalization: TextCapitalization.sentences,
          ),
          AuthButton(
            label: _t('Submit Request', 'রিকোয়েস্ট জমা দিন'),
            loading: controller.sending.value,
            loadingLabel: _t('Sending…', 'পাঠানো হচ্ছে…'),
            onTap: controller.submit,
          ),
          const SizedBox(height: 8),
          HomeText(
            _t(
              "You'll get a notification when the price is confirmed.",
              'প্রাইস কনফার্ম হলে আপনাকে নোটিফিকেশন পাঠানো হবে।',
            ),
            size: 12,
            color: AppColors.homeTextColor3,
          ),
        ],
      ),
    ),
  );

  Widget _photo() {
    final photo = controller.photo.value;
    final error = controller.errors['product_image'];
    return Material(
      color: const Color(0xFF090E17),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: error == null
              ? const Color(0xFF1E2B3E)
              : AppColors.redTextColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: controller.sending.value ? null : controller.choosePhoto,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            spacing: 12,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox.square(
                  dimension: 64,
                  child: photo == null
                      ? ColoredBox(
                          color: const Color(0xFF1A2333),
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: AppColors.primaryColor,
                          ),
                        )
                      : Image.memory(
                          photo.bytes,
                          fit: BoxFit.cover,
                          cacheWidth: 256,
                        ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      photo == null
                          ? _t('Choose a photo', 'ছবি বাছাই করুন')
                          : _t('Change photo', 'ছবি বদলান'),
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    HomeText(
                      error ??
                          _t(
                            'JPG, PNG or WEBP · up to 5 MB',
                            'JPG, PNG বা WEBP · ৫ MB পর্যন্ত',
                          ),
                      size: 12,
                      color: error == null
                          ? AppColors.homeTextColor3
                          : AppColors.redTextColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _date(BuildContext context) {
    final day = controller.date.value!;
    final error = controller.errors['deadline_date'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthLabel(_t('Answer needed by', 'যে তারিখের মধ্যে উত্তর চাই')),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              final now = DateTime.now();
              final chosen = await showDatePicker(
                context: context,
                initialDate: day,
                firstDate: DateTime(now.year, now.month, now.day),
                lastDate: DateTime(now.year + 1, now.month, now.day),
              );
              if (chosen != null) controller.date.value = chosen;
            },
            child: InputDecorator(
              decoration: authDecoration(
                icon: Icons.event_rounded,
                error: error,
              ),
              child: Text(
                shortDateTime(day.toIso8601String()).split(',').first,
                style: authInputStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
