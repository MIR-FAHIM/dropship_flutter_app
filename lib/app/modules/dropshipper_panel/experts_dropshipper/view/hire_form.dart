import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/choice_box.dart';
import '../../common/search_box.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/hire_form_controller.dart';
import '../model/ad_expert.dart';
import 'widgets/expert_parts.dart';

/// The request to hire: three small parts for an ad expert, one for a service.
class HireForm extends GetView<HireFormController> {
  const HireForm({super.key});

  @override
  Widget build(BuildContext context) => HomeCard(
    accent: AppColors.primaryColor,
    child: Obx(() {
      final expert = controller.expert.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HomeCardTitle(
            'এই এক্সপার্টকে হায়ার করতে ResellerBrain-কে জানান',
          ),
          HomeText(
            'রিকোয়েস্ট পাঠাতে কোনো টাকা লাগে না।'
            '${expert == null ? '' : ' ৩টি ছোট ধাপ, ২–৩ মিনিট লাগবে।'}',
          ),
          const SizedBox(height: 12),
          if (expert != null) ...[
            _parts(),
            const SizedBox(height: 14),
            ...switch (controller.part.value) {
              0 => _page(expert),
              1 => _product(context),
              _ => _budget(expert),
            },
          ],
          if (controller.isLast) ..._brief(isExpert: expert != null),
          AuthButton(
            label: controller.isLast ? 'রিকোয়েস্ট পাঠান' : 'পরের ধাপ',
            loading: controller.sending.value,
            loadingLabel: 'পাঠানো হচ্ছে…',
            onTap: controller.next,
          ),
          if (controller.part.value > 0) ...[
            const SizedBox(height: 8),
            AuthOutlineButton(
              label: 'পেছনে',
              onTap: controller.sending.value
                  ? null
                  : () => controller.go(controller.part.value - 1),
            ),
          ],
          if (controller.isLast) ...[
            const SizedBox(height: 10),
            _hint(
              'রিকোয়েস্টটি ResellerBrain-এর কাছে যাবে। আমরা আপনার সাথে কথা বলে '
              'এক্সপার্টের সাথে কাজ ঠিক করে দেব।'
              '${expert == null ? ' দামও তখন ঠিক হবে।' : ' এখন কোনো টাকা কাটা হবে না।'}',
            ),
          ],
        ],
      );
    }),
  );

  Widget _parts() => Wrap(
    spacing: 6,
    children: [
      for (final (index, title) in HireFormController.parts.indexed)
        ProductChip(
          '${banglaDigits(index + 1)}. $title',
          selected: controller.part.value == index,
          onTap: index > controller.part.value || controller.sending.value
              ? null
              : () => controller.go(index),
        ),
    ],
  );

  /* ------------------------------------------------------------- pieces */

  static Widget _hint(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: HomeText(text, size: 12, color: AppColors.homeTextColor3),
  );

  Widget _field(
    String key,
    String label, {
    bool isRequired = false,
    String? hint,
    String? note,
    int lines = 1,
    int? max,
    TextInputType keyboard = TextInputType.text,
  }) => AuthField(
    label: label,
    note: note,
    isRequired: isRequired,
    controller: controller.texts[key]!,
    hint: hint,
    error: controller.errors[key],
    maxLines: lines,
    maxLength: max,
    keyboardType: lines > 1 ? TextInputType.multiline : keyboard,
    textInputAction: lines > 1 ? TextInputAction.newline : TextInputAction.next,
    onChanged: (_) => controller.typed(key),
  );

  /// A few choices below each other: the words are too long for a row.
  Widget _choices(String key, String label, Map<String, String> choices) {
    final error = controller.errors[key];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthLabel(label, isRequired: true),
          Wrap(
            spacing: 6,
            children: [
              for (final MapEntry(key: value, value: words) in choices.entries)
                ProductChip(
                  words,
                  selected: controller.picked[key] == value,
                  onTap: () => controller.pick(key, value),
                ),
            ],
          ),
          if (error != null)
            HomeText(error, size: 12, color: AppColors.redTextColor),
        ],
      ),
    );
  }

  /* -------------------------------------------------------------- parts */

  List<Widget> _page(AdExpert expert) {
    final purchase = controller.picked['campaign'] == 'purchase';
    return [
      _choices('campaign', 'কী ধরনের ক্যাম্পেইন?', ExpertWords.campaigns),
      _hint(
        purchase
            ? 'কাস্টমার আপনার ওয়েবসাইটে নিজেই অর্ডার করে। ওয়েবসাইট না থাকলে মেসেজ '
                  'বাছাই করুন।'
            : 'কাস্টমার আপনার ইনবক্সে মেসেজ দেয়। দ্রুত উত্তর দিলে বেশি অর্ডার '
                  'পাবেন।',
      ),
      if (expert.platforms.length > 1)
        _choices('platform', 'কোথায় অ্যাড চলবে?', {
          for (final platform in expert.platforms)
            platform: ExpertWords.of(ExpertWords.platforms, platform),
        }),
      _field(
        'page_link',
        'আপনার পেজের লিংক',
        isRequired: true,
        hint: 'facebook.com/yourpage',
        max: 300,
        keyboard: TextInputType.url,
      ),
      _hint(
        'ফোনে আপনার পেজ খুলে ⋯ চাপুন, তারপর Copy link। পেজের পাসওয়ার্ড কখনো দেবেন '
        'না।',
      ),
      _field(
        'website_url',
        'ওয়েবসাইটের লিংক',
        isRequired: purchase,
        note: purchase ? null : '(ঐচ্ছিক)',
        hint: 'yourshop.com',
        max: 300,
        keyboard: TextInputType.url,
      ),
      if (purchase) _hint('পারচেজ ক্যাম্পেইনের জন্য ওয়েবসাইট লাগবে।'),
    ];
  }

  List<Widget> _product(BuildContext context) {
    final product = controller.product.value;
    final hasVideo = product?.hasVideo ?? false;
    final other = controller.fromSourcing.value;
    final problem =
        controller.errors['product_id'] ?? controller.errors['sourcing_id'];
    final video = controller.picked['video'];
    return [
      ChoiceBox<String>(
        label: 'প্রোডাক্টের ধরন',
        isRequired: true,
        hint: 'বাছাই করুন…',
        value: controller.picked['category'],
        choices: ExpertWords.niches,
        error: controller.errors['category'],
        onChanged: (value) => controller.pick('category', value),
      ),
      const AuthLabel('কোন প্রোডাক্টের অ্যাড?', isRequired: true),
      if (other)
        ..._sourcing(context)
      else if (product != null)
        _chosen(product)
      else ...[
        _hint(
          'একটি প্রোডাক্ট দিয়ে শুরু করুন। স্টক আছে এবং লাভ ভালো, এমনটি বাছুন।',
        ),
        _search(),
      ],
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: controller.switchSource,
          child: Text(
            other
                ? 'আমাদের প্রোডাক্ট থেকে বাছাই করুন'
                : 'আমার প্রোডাক্ট তালিকায় নেই',
          ),
        ),
      ),
      if (problem != null)
        HomeText(problem, size: 12, color: AppColors.redTextColor),
      const SizedBox(height: 10),
      if (product != null && !hasVideo) _hint('এই প্রোডাক্টের কোনো ভিডিও নেই।'),
      _choices('video', 'অ্যাডের ভিডিও', {
        for (final MapEntry(:key, :value) in ExpertWords.videos.entries)
          if (key != 'product' || hasVideo) key: value,
      }),
      if (video == 'link') ...[
        _field(
          'video_link',
          'ভিডিও লিংক',
          isRequired: true,
          hint: 'YouTube / Google Drive / Facebook',
          max: 500,
          keyboard: TextInputType.url,
        ),
        _hint('ড্রাইভের লিংক হলে “Anyone with the link” চালু রাখুন।'),
      ],
      if (video == 'needed')
        _hint('ভিডিও কীভাবে হবে, ResellerBrain আপনার সাথে কথা বলে ঠিক করবে।'),
    ];
  }

  List<Widget> _sourcing(BuildContext context) => [
    ChoiceBox<String>(
      label: 'সোর্সিং রিকোয়েস্ট',
      hint: controller.sourcing.isEmpty
          ? 'এখনো কোনো সোর্সিং রিকোয়েস্ট নেই'
          : 'আপনার সোর্সিং রিকোয়েস্ট বাছাই করুন…',
      value: controller.picked['sourcing_id'],
      choices: controller.sourcing,
      onChanged: (value) {
        controller.errors.remove('product_id');
        controller.pick('sourcing_id', value);
      },
    ),
    Wrap(
      spacing: 8,
      children: [
        HomeSmallButton(
          'নতুন সোর্সিং রিকোয়েস্ট পাঠান',
          // What was filled in stays as a draft.
          onTap: () {
            Navigator.pop(context);
            controller.list.root.open(DropshipperPaths.sourcing);
          },
        ),
        HomeSmallButton('তালিকা আপডেট', onTap: controller.loadSourcing),
      ],
    ),
  ];

  Widget _chosen(AdProduct product) => ExpertBox(
    child: Row(
      spacing: 10,
      children: [
        _thumb(product),
        Expanded(child: HomeText(product.name)),
        IconButton(
          tooltip: 'প্রোডাক্ট বদলান',
          onPressed: () => controller.chooseProduct(null),
          icon: Icon(Icons.close_rounded, color: AppColors.homeTextColor3),
        ),
      ],
    ),
  );

  static Widget _thumb(AdProduct product) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox.square(
      dimension: 44,
      child: ProductPhoto(product.image, width: 44),
    ),
  );

  Widget _search() => ExpertBox(
    child: Column(
      children: [
        SearchBox(
          controller.productField,
          hint: 'প্রোডাক্টের নাম বা কোড',
          onChanged: controller.typedProduct,
        ),
        const SizedBox(height: 6),
        if (controller.searching.value)
          const LinearProgressIndicator(minHeight: 2)
        else
          const SizedBox(height: 2),
        if (controller.products.isEmpty && !controller.searching.value)
          Padding(
            padding: const EdgeInsets.all(10),
            child: HomeText(
              controller.productsProblem.isEmpty
                  ? 'কোনো প্রোডাক্ট পাওয়া যায়নি।'
                  : controller.productsProblem.value,
            ),
          )
        else
          SizedBox(
            height: 260,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final product in controller.products)
                  InkWell(
                    onTap: () => controller.chooseProduct(product),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        spacing: 10,
                        children: [
                          _thumb(product),
                          Expanded(child: HomeText(product.name)),
                          if (product.hasVideo)
                            Icon(
                              Icons.play_circle_outline_rounded,
                              size: 19,
                              color: AppColors.primaryColor,
                              semanticLabel: 'ভিডিও আছে',
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );

  List<Widget> _budget(AdExpert expert) => [
    _field(
      'daily_budget_usd',
      'দৈনিক বাজেট (\$)',
      isRequired: true,
      note: expert.minDailyUsd > 0
          ? 'কমপক্ষে ${banglaUsd(expert.minDailyUsd)}'
          : null,
      keyboard: const TextInputType.numberWithOptions(decimal: true),
    ),
    _field(
      'days',
      'কত দিন চলবে',
      isRequired: true,
      keyboard: TextInputType.number,
    ),
    _hint(
      'নতুন প্রোডাক্ট হলে অল্প বাজেটে ৫–৭ দিন চালিয়ে দেখুন। রেজাল্ট ভালো হলে পরে '
      'বাড়াতে পারবেন।',
    ),
    ListenableBuilder(
      listenable: Listenable.merge([
        controller.texts['daily_budget_usd'],
        controller.texts['days'],
      ]),
      builder: (_, _) {
        final estimate = controller.estimate;
        return estimate == null
            ? const SizedBox.shrink()
            : EstimateBox(estimate);
      },
    ),
    _hint(
      'এখন কিছু কাটা হবে না। এক্সপার্ট রাজি হলে আপনি মোট খরচ দেখে সম্মতি দেবেন, '
      'তখন এই টাকা ওয়ালেটে থাকতে হবে।',
    ),
    _choices('experience', 'আগে অ্যাড চালিয়েছেন?', ExpertWords.experience),
    if (controller.picked['experience'] != 'none')
      _field(
        'experience_note',
        'রেজাল্ট',
        note: '(ঐচ্ছিক)',
        hint: 'কেমন রেজাল্ট পেয়েছিলেন?',
        max: 500,
      ),
  ];

  List<Widget> _brief({required bool isExpert}) => [
    _field(
      'brief',
      isExpert ? 'কী রেজাল্ট আশা করছেন?' : 'আপনার কী দরকার?',
      isRequired: true,
      hint: isExpert
          ? 'যেমন: দিনে ১০টি অর্ডার চাই'
          : 'যেমন: স্মার্টওয়াচের জন্য ৫টি ফেসবুক ব্যানার, শুক্রবারের মধ্যে',
      lines: 3,
      max: 3000,
    ),
    if (!isExpert) ...[
      _hint('কোন প্রোডাক্ট, কয়টি কাজ আর কবে লাগবে লিখলে দ্রুত উত্তর পাবেন।'),
      _field(
        'budget_note',
        'বাজেট',
        note: '(ঐচ্ছিক)',
        hint: 'যেমন: ৳৫,০০০ / মাস',
        max: 160,
      ),
    ],
    ChoiceBox<String>(
      label: 'কখন কথা বললে সুবিধা?',
      value: controller.picked['preferred_time'],
      choices: {for (final time in HireFormController.times) time: time},
      onChanged: (value) => controller.pick('preferred_time', value),
    ),
  ];
}
