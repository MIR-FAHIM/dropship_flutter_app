import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/take_care_controller.dart';
import '../controller/take_care_form_controller.dart';
import '../model/take_care_questions.dart';
import 'widgets/link_boxes.dart';

class TakeCareFormView extends GetView<TakeCareController> {
  const TakeCareFormView({super.key});

  TakeCareFormController get form => controller.form;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(() {
      final step = form.step.value;
      final last = step == TakeCareQuestions.steps.length - 1;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle('Take Care Me ফর্ম'),
          const HomeText(
            'মাত্র ২ মিনিট। আপনার উত্তর দেখে আমরা বুঝব কোথা থেকে আপনাকে সাহায্য '
            'শুরু করব।',
          ),
          const SizedBox(height: 12),
          if (form.restored.value)
            AuthBanner(
              'আপনার আগের উত্তরগুলো সেভ করা আছে। যেখানে থেমেছিলেন, সেখান থেকে '
              'শুরু করুন।',
              tone: AuthTone.success,
              child: HomeSmallButton('নতুন করে শুরু', onTap: form.startOver),
            ),
          _StepBar(step),
          const SizedBox(height: 14),
          ...switch (step) {
            0 => _about(),
            1 => _channels(),
            _ => [for (final key in TakeCareQuestions.skills) _yesNo(key)],
          },
          if (form.problem.isNotEmpty) AuthBanner(form.problem.value),
          AuthButton(
            label: last ? 'জমা দিন' : 'পরের ধাপ',
            icon: last ? Icons.check_rounded : Icons.arrow_forward_rounded,
            loading: form.sending.value,
            loadingLabel: 'পাঠানো হচ্ছে…',
            onTap: last ? controller.sendForm : form.next,
          ),
          if (step > 0)
            TextButton(
              onPressed: form.sending.value ? null : form.back,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
              ),
              child: const Text('← আগের ধাপ'),
            ),
          if (controller.editing.value)
            TextButton(
              onPressed: form.sending.value ? null : controller.cancelEdit,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.homeTextColor3,
              ),
              child: const Text('বাতিল'),
            ),
        ],
      );
    }),
  );

  List<Widget> _about() => [
    _choices('age_range', 'আপনার বয়স'),
    _choices('gender', 'লিঙ্গ', isRequired: false),
    _choices('time_available', 'প্রথম সেল করতে দিনে কতটা সময় দিতে পারবেন?'),
    _Question(
      'আপনার সেলস অভিজ্ঞতাকে কত রেটিং দেবেন? (১ = একদম নতুন, ৫ = অনেক অভিজ্ঞ)',
      child: Row(
        children: [
          for (var star = 1; star <= 5; star++)
            Flexible(
              child: IconButton(
                tooltip: banglaDigits(star),
                onPressed: () => form.pick('sales_rating', star),
                icon: Icon(
                  star <= asNumber(form.picked['sales_rating'])
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 32,
                  color: AppColors.golden,
                ),
              ),
            ),
        ],
      ),
    ),
    _text(
      'interest_categories',
      'কোন ধরনের পণ্য বিক্রিতে আগ্রহী?',
      hint: 'যেমন: গ্যাজেট, পোশাক, বিউটি',
      maxLength: 500,
    ),
    _text(
      'best_call_time',
      'কখন ফোন করলে আপনাকে পাওয়া যাবে?',
      hint: 'যেমন: সন্ধ্যা ৭টার পর',
      maxLength: 100,
    ),
  ];

  List<Widget> _channels() => [
    for (final key in TakeCareQuestions.channels)
      _yesNo(
        key,
        below: switch ((key, form.picked[key])) {
          ('has_facebook_page', true) => _pages(),
          ('has_facebook_page', false) => HomeText(
            'কোনো সমস্যা নেই — পেজ খুলতে আমরা আপনাকে সাহায্য করব।',
            color: AppColors.greenTextColor,
          ),
          ('has_ecommerce', true) => _box(
            'ecommerce_link',
            hint: 'ওয়েবসাইটের লিংক, যেমন: myshop.com',
            maxLength: 500,
            keyboard: TextInputType.url,
          ),
          _ => null,
        },
      ),
  ];

  Widget _pages() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AuthLabel('কয়টি পেজ আছে?', isRequired: true),
      _box(
        'facebook_page_count',
        hint: 'যেমন: ১',
        maxLength: 3,
        keyboard: TextInputType.number,
      ),
      const SizedBox(height: 12),
      const AuthLabel('পেজের লিংক'),
      LinkBoxes(
        form.links,
        onChanged: form.changed,
        onAdd: form.addLink,
        onRemove: form.removeLink,
      ),
    ],
  );

  Widget _box(
    String key, {
    required String hint,
    required int maxLength,
    TextInputType? keyboard,
  }) => TextField(
    key: ValueKey(key),
    controller: form.texts[key],
    onChanged: (_) => form.changed(),
    keyboardType: keyboard,
    maxLength: maxLength,
    style: authInputStyle,
    decoration: authDecoration(hint: hint),
  );

  Widget _text(
    String key,
    String label, {
    required String hint,
    required int maxLength,
  }) => _Question(
    label,
    isRequired: false,
    child: _box(key, hint: hint, maxLength: maxLength),
  );

  Widget _choices(String key, String label, {bool isRequired = true}) =>
      _Question(
        label,
        isRequired: isRequired,
        child: Wrap(
          spacing: 6,
          children: [
            for (final MapEntry(key: value, value: name)
                in TakeCareQuestions.choices[key]!.entries)
              ProductChip(
                name,
                selected: form.picked[key] == value,
                onTap: () => form.pick(key, value),
              ),
          ],
        ),
      );

  Widget _yesNo(String key, {Widget? below}) => _Question(
    TakeCareQuestions.yesNo[key]!,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          children: [
            for (final (name, value) in const [('হ্যাঁ', true), ('না', false)])
              ProductChip(
                name,
                selected: form.picked[key] == value,
                onTap: () => form.pick(key, value),
              ),
          ],
        ),
        if (below != null) ...[const SizedBox(height: 8), below],
      ],
    ),
  );
}

class _Question extends StatelessWidget {
  const _Question(this.label, {required this.child, this.isRequired = true});

  final String label;
  final bool isRequired;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
    decoration: BoxDecoration(
      color: const Color(0xFF0B111C),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthLabel(label, isRequired: isRequired),
        child,
      ],
    ),
  );
}

class _StepBar extends StatelessWidget {
  const _StepBar(this.step);

  final int step;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      Row(
        spacing: 6,
        children: [
          for (var i = 0; i < TakeCareQuestions.steps.length; i++)
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: i <= step
                      ? AppColors.primaryColor
                      : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      ),
      HomeText(
        'ধাপ ${banglaDigits(step + 1)}/'
        '${banglaDigits(TakeCareQuestions.steps.length)}: '
        '${TakeCareQuestions.steps[step]}',
        color: AppColors.homeTextColor1,
      ),
    ],
  );
}
