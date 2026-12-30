import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../../common/site_links.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/number_step.dart';
import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/product_details_sections.dart'
    show ProductFold;
import '../controller/ecommerce_controller.dart';
import '../model/ecommerce_texts.dart';

/// Why and how to take a ready ecommerce website from ResellerBrain.
class EcommerceView extends GetView<EcommerceController> {
  const EcommerceView({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const PageStorageKey('ecommerce'),
    padding: const EdgeInsets.all(12),
    child: PageContents(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _top(),
          _ask(),
          _card(
            'আপনার অনলাইন ব্যবসাকে দিন একটি নিজস্ব পরিচয়',
            'শুধু ফেসবুক পেজ বা মার্কেটপ্লেসের ওপর নির্ভর না করে নিজের একটি ই-কমার্স '
                'ওয়েবসাইট তৈরি করুন। এখানে পণ্য ক্যাটাগরি অনুযায়ী সাজানো থাকবে, আর '
                'কাস্টমাররা সহজেই পছন্দের পণ্য খুঁজে অর্ডার করতে পারবেন।\n\n'
                'ResellerBrain-এর মাধ্যমে সহজে, তুলনামূলক কম খরচে এবং প্রয়োজনীয় সব '
                'ফিচারসহ নিজের ই-কমার্স ওয়েবসাইট তৈরি করুন।',
          ),
          _card(
            'কেন আপনার ব্যবসার জন্য একটি ই-কমার্স ওয়েবসাইট প্রয়োজন?',
            'কাস্টমারের কেনাকাটা সহজ করুন, নিজের ব্র্যান্ড গড়ুন এবং ব্যবসার '
                'গুরুত্বপূর্ণ তথ্য এক জায়গায় রাখুন।',
            _points(EcommerceTexts.reasons),
          ),
          _catalog(),
          _card(
            'একটি গুরুত্বপূর্ণ বিষয়',
            'শুধু ওয়েবসাইট তৈরি করলেই অর্ডার আসতে শুরু করবে, এমন নয়। বিক্রির জন্য '
                'সঠিক মার্কেটিং, নিয়মিত পণ্য প্রচার, কাস্টমার ম্যানেজমেন্ট এবং অর্ডার '
                'প্রসেস সম্পর্কে ধারণা থাকা জরুরি।\n\n'
                'আপনি যদি ওয়েবসাইটের মাধ্যমে ব্যবসা পরিচালনা করতে প্রস্তুত থাকেন এবং '
                'সোশ্যাল মিডিয়ার পাশাপাশি নিজের অনলাইন সেলস চ্যানেল তৈরি করতে চান, '
                'ResellerBrain-এর মাধ্যমে নিজের ই-কমার্স ওয়েবসাইট তৈরি করতে পারেন।',
            const [],
            AppColors.golden,
          ),
          _card(
            'যে কাজগুলো নিয়ে ভাবতে হবে না',
            'আপনি এই ই-কমার্স সাইটটি নিয়ে শুধু মার্কেটিংয়ের কথা ভাবুন, আর অর্ডার '
                'বাড়াতে কাজ করুন। পেছনের কঠিন কাজগুলো আমরা করে দেব।',
            _points(EcommerceTexts.benefits),
          ),
          _card(
            'আপনার দোকান কেমন হতে পারে?',
            'চালু ওয়েবসাইটটি ঘুরে দেখুন। এবার কল্পনা করুন, এখানে নামটি আপনার '
                'ব্র্যান্ডের।',
            [
              AuthOutlineButton(
                label: 'যশোরব্রো — লাইভ ডেমো দেখুন',
                icon: Icons.storefront_rounded,
                onTap: EcommerceController.openDemo,
              ),
              const SizedBox(height: 6),
              const HomeText('jashorebro.resellerbrain.com', size: 12),
            ],
          ),
          _card(
            'আপনি কি এদের মধ্যে একজন?',
            null,
            _points(EcommerceTexts.audience),
          ),
          _card(
            'আপনার সাইটে অর্ডার। আমাদের হাতে বাকি কাজ।',
            null,
            _steps(EcommerceTexts.orderSteps),
          ),
          _card(
            'মাত্র ৩ ধাপে শুরু করার অনুরোধ',
            'অনুরোধ জানাতে মাত্র ১০ মিনিট। এরপর আপনার ব্র্যান্ডে ব্যবসা শুরু।',
            _steps(EcommerceTexts.buySteps),
          ),
          _package(),
          _questions(),
        ],
      ),
    ),
  );

  Widget _card(
    String title,
    String? text, [
    List<Widget> children = const [],
    Color? accent,
  ]) => HomeCard(
    accent: accent,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCardTitle(title),
        if (text != null) HomeText(text),
        if (text != null && children.isNotEmpty) const SizedBox(height: 14),
        ...children,
      ],
    ),
  );

  List<Widget> _points(List<Point> points) => [
    for (final point in points)
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Icon(point.icon, color: AppColors.primaryColor, size: 22),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    point.title,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  HomeText(point.text, size: 12.5),
                ],
              ),
            ),
          ],
        ),
      ),
  ];

  List<Widget> _steps(List<(String, String)> steps) => [
    for (final (index, (title, text)) in steps.indexed)
      NumberStep(index + 1, title, text: text),
  ];

  List<Widget> _checks(List<String> texts) => [
    for (final text in texts)
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.greenTextColor,
              size: 18,
            ),
            Expanded(child: HomeText(text)),
          ],
        ),
      ),
  ];

  Widget _top() => HomeCard(
    accent: AppColors.primaryColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'ব্র্যান্ড আপনার।\nওয়েবসাইট আপনার।\nবাকি দায়িত্ব আমাদের।',
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 24,
            height: 1.4,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const HomeText(
          'পণ্য কেনা, স্টক রাখা বা প্যাকিং-ডেলিভারির চিন্তা ছাড়াই আজই শুরু করুন। '
          'আপনার ওয়েবসাইটে থাকবে ResellerBrain-এর পুরো ক্যাটালগ, স্টক অ্যালার্ট সহ, '
          'আপনার রিসেলার দামে।',
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset(
            'assets/ecommerce/promo.jpg',
            semanticLabel:
                'ResellerBrain অটোমেটেড ই-কমার্স: পণ্য অটো-সিঙ্ক, স্টক অ্যালার্ট, '
                'ডেলিভারি অটোমেশন, ফ্রড চেকার ও SMS সুবিধা',
          ),
        ),
        const SizedBox(height: 12),
        const HomeText(
          'শুধু একটি ই-কমার্স সাইট থাকাই যথেষ্ট নয়—সাইট বিভিন্ন জায়গা থেকেই তৈরি '
          'করানো যায়। কিন্তু ResellerBrain আপনাকে একটি ব্যবসা-প্রস্তুত ও স্বয়ংক্রিয় '
          'ই-কমার্স সাইট দিয়ে সহযোগিতা করতে চায়, যাতে উভয় পক্ষ একসঙ্গে একটি সুন্দর ও '
          'হালাল ব্যবসা গড়ে তুলতে পারে।',
        ),
        const SizedBox(height: 12),
        const AuthOutlineButton(
          label: 'আগে ডেমো দেখি',
          icon: Icons.open_in_new_rounded,
          onTap: EcommerceController.openDemo,
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => controller.root.open(DropshipperPaths.myWebsite),
          child: const Text('আগেই ওয়েবসাইট আছে?'),
        ),
      ],
    ),
  );

  Widget _ask() => HomeCard(
    accent: AppColors.greenTextColor,
    child: Obx(() {
      final sending = controller.sending.value;
      final asking = controller.asking.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          const HomeCardTitle('আপনার সুবিধাজনক সময়ে আমাদের টিম যোগাযোগ করবে'),
          AuthOutlineButton(
            label: 'আগ্রহী — পরে কথা বলব',
            icon: Icons.thumb_up_outlined,
            onTap: sending ? null : controller.interested,
          ),
          AuthOutlineButton(
            label: 'আমার প্রশ্ন আছে',
            icon: Icons.help_outline_rounded,
            onTap: controller.asking.toggle,
          ),
          if (asking) ...[
            AuthField(
              label: 'আপনার প্রশ্ন',
              controller: controller.questionField,
              hint: 'আপনার প্রশ্নটি এখানে লিখুন…',
              maxLines: 3,
              maxLength: 2000,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
            ),
            AuthButton(
              label: 'প্রশ্ন পাঠান',
              icon: Icons.send_rounded,
              loading: sending,
              onTap: controller.ask,
            ),
          ],
          AuthOutlineButton(
            label: 'WhatsApp: +88${SiteLinks.supportNumber}',
            icon: Icons.chat_rounded,
            color: AppColors.greenTextColor,
            onTap: EcommerceController.whatsApp,
          ),
        ],
      );
    }),
  );

  Widget _catalog() => _card(
    'একটি ওয়েবসাইট। ResellerBrain-এর সব পণ্য।',
    'শত শত পণ্য খোঁজা, ছবি আপলোড করা কিংবা প্রতিটি পণ্যের তথ্য আলাদাভাবে যোগ করার '
        'ঝামেলা নেই। আমাদের ক্যাটালগ সরাসরি আপনার ওয়েবসাইটে যুক্ত থাকবে।',
    [
      ..._checks(const [
        'নতুন পণ্য যোগ হলে স্বয়ংক্রিয় আপডেট',
        'স্টক শেষ হলে সাইটেও স্টক আপডেট',
        'স্টক অ্যালার্টে থাকুন আপডেট',
      ]),
      const SizedBox(height: 8),
      const HomeText(
        'কোন পণ্যের চাহিদা বেশি, বাজারে কোন পণ্য জনপ্রিয় এবং ক্রেতারা কী খুঁজছেন—এসব '
        'নিয়মিত বিশ্লেষণ করে ResellerBrain-এর টিম সম্ভাবনাময় ও ডিমান্ডিং পণ্য স্টক '
        'করে।',
      ),
      const SizedBox(height: 10),
      AuthOutlineButton(
        label: 'ক্যাটালগের পণ্যগুলো দেখুন',
        onTap: () => controller.root.open(DropshipperPaths.products),
      ),
    ],
  );

  Widget _package() => _card(
    'দাম জানতে যোগাযোগ করুন',
    'প্যাকেজ ও আপনার প্রয়োজন নিয়ে কথা বলুন আমাদের টিমের সঙ্গে। একসঙ্গে যা যা পাবেন:',
    [
      ..._checks(EcommerceTexts.included),
      const SizedBox(height: 10),
      const AuthButton(
        label: 'WhatsApp-এ প্যাকেজের দাম জানুন',
        icon: Icons.chat_rounded,
        onTap: EcommerceController.whatsApp,
      ),
    ],
    AppColors.primaryColor,
  );

  Widget _questions() => HomeCard(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        for (final (question, answer) in EcommerceTexts.questions)
          ProductFold(title: question, child: HomeText(answer)),
      ],
    ),
  );
}
