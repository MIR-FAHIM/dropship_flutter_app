import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../common/search_box.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/experts_controller.dart';
import '../model/ad_expert.dart';
import 'expert_cards.dart';

class HireExpertsView extends GetView<ExpertsController> {
  const HireExpertsView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'hire-experts',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeText(
                  'ভেরিফায়েড মার্কেটার, ডিজাইনার ও ভিডিও এডিটরদের কাজ দেখুন। কাউকে '
                  'পছন্দ হলে রিকোয়েস্ট পাঠান, ResellerBrain আপনার সাথে কথা বলে কাজ '
                  'ঠিক করে দেবে।',
                  size: 13.5,
                ),
                const SizedBox(height: 8),
                HomeSmallButton(
                  'আমার রিকোয়েস্ট ও কাজ →',
                  onTap: () => controller.root.open(DropshipperPaths.myHires),
                ),
                const SizedBox(height: 12),
                const _HowItWorks(),
                SearchBox(
                  controller.searchField,
                  hint: 'কোন কাজ খুঁজছেন?',
                  onChanged: controller.typed,
                ),
                const SizedBox(height: 8),
                Obx(
                  () => _choices(
                    {'': 'সব', ...ExpertWords.skills},
                    controller.skill.value,
                    controller.chooseSkill,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
      Obx(_experts),
      Obx(_services),
    ],
  );

  static Widget _choices(
    Map<String, String> choices,
    String chosen,
    ValueChanged<String> onTap,
  ) => Wrap(
    spacing: 6,
    children: [
      for (final MapEntry(:key, :value) in choices.entries)
        ProductChip(value, selected: chosen == key, onTap: () => onTap(key)),
    ],
  );

  Widget _experts() {
    if (!controller.wantsAds || controller.allExperts.isEmpty) {
      return const SliverToBoxAdapter();
    }
    final experts = controller.experts;
    return SliverList.list(
      children: [
        const HomeCardTitle('📢 অ্যাড এক্সপার্ট'),
        _choices(
          {'': 'সব প্ল্যাটফর্ম', ...ExpertWords.platforms},
          controller.platform.value,
          controller.platform.call,
        ),
        const SizedBox(height: 4),
        HomeText(
          '💡 কার্ডে চাপলে এক্সপার্টের কাজের প্রমাণ, দাম আর সর্বনিম্ন বাজেট দেখা '
          'যাবে।',
          size: 12,
          color: AppColors.homeTextColor3,
        ),
        const SizedBox(height: 10),
        if (experts.isEmpty)
          const ProductMessage('এই বাছাইয়ে কোনো অ্যাড এক্সপার্ট নেই।')
        else
          for (final expert in experts) ExpertCard(expert),
      ],
    );
  }

  Widget _services() {
    final services = controller.services.toList();
    final hasExperts = controller.wantsAds && controller.allExperts.isNotEmpty;
    if (controller.loading.value) {
      return const SliverToBoxAdapter(child: HomeLoadingRows(height: 90));
    }
    if (controller.problem.isNotEmpty) {
      return SliverToBoxAdapter(
        child: ProductMessage(
          controller.problem.value,
          onRetry: controller.load,
        ),
      );
    }
    if (services.isEmpty) {
      return SliverToBoxAdapter(
        child: hasExperts
            ? null
            : const ProductMessage('এই মুহূর্তে কোনো এক্সপার্ট পাওয়া যায়নি।'),
      );
    }
    return SliverList.list(
      children: [
        if (hasExperts) const HomeCardTitle('এক্সপার্টদের সার্ভিস'),
        for (final service in services) ServiceCard(service),
      ],
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  static const _steps = [
    ('রিকোয়েস্ট পাঠান', 'কী দরকার লিখুন। কোনো টাকা লাগে না।'),
    (
      'আমরা এক্সপার্ট ঠিক করি',
      'ResellerBrain আপনার সাথে কথা বলে এক্সপার্টকে কাজ দেয়।',
    ),
    (
      'মোট খরচে সম্মতি দিন',
      'অ্যাডের কাজে টাকা আপনার ওয়ালেটে লক থাকে, তখনো কাটা হয় না।',
    ),
    ('কাজ চলে, আপডেট পান', 'খরচ ও মেসেজ ‘আমার রিকোয়েস্ট ও কাজ’ পেজে দেখবেন।'),
    (
      'কাজ শেষ, হিসাব শেষ',
      'আসল খরচ কাটা হয়, বাকি টাকা আনলক হয়। তারপর রেটিং দিন।',
    ),
  ];
  static const _questions = [
    (
      'কাকে বেছে নেব?',
      'আপনার প্রোডাক্টের ক্যাটাগরিতে কাজ করেছে এমন এক্সপার্ট দেখুন। তাঁর স্ক্রিনশট, '
          'রেটিং আর সর্বনিম্ন বাজেট মিলিয়ে নিন। বুঝতে না পারলে যাকে ভালো লাগে '
          'তাঁকেই রিকোয়েস্ট পাঠান, আমরা কথা বলে সাহায্য করব।',
    ),
    (
      'ডলার রেট আর সার্ভিস চার্জ কী?',
      'ডলার রেট হলো অ্যাডে প্রতি \$১ খরচের জন্য আপনি যত টাকা দেবেন। সার্ভিস চার্জ '
          'হলো কাজটি ঠিক করা ও দেখাশোনার জন্য ResellerBrain-এর চার্জ। ফর্মে বাজেট লিখলে মোট খরচ সাথে সাথে দেখা যায়।',
    ),
    (
      'টাকা কখন কাটা হয়?',
      'রিকোয়েস্ট পাঠালে বা এক্সপার্ট রাজি হলেও কিছু কাটা হয় না। অ্যাডের কাজ শেষ হলে '
          'যাচাই করা আসল অ্যাড খরচ আর সার্ভিস চার্জ কাটা হয়। ডিজাইন বা ভিডিওর মতো '
          'কাজের দাম ও পেমেন্ট আমরা কথা বলে ঠিক করি।',
    ),
    (
      'মাঝপথে কাজ বন্ধ করলে?',
      'অ্যাডের কাজে শুধু যা খরচ হয়েছে সেটাই কাটা হয়। সার্ভিস চার্জ পুরোটা আনলক হয়।',
    ),
    (
      'এক্সপার্টের ফোন নাম্বার নেই কেন?',
      'সব কথা ও টাকা ResellerBrain-এর মাধ্যমে হয়। তাই আপনার টাকা নিরাপদ থাকে, আর '
          'কোনো সমস্যা হলে আমরা সমাধান করি। সরাসরি কাউকে টাকা দেবেন না।',
    ),
  ];

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Column(
        children: [
          _fold('কীভাবে কাজ করে', [
            for (final (index, (title, text)) in _steps.indexed)
              _answer('${banglaDigits(index + 1)}. $title', text),
          ]),
          _fold(
            'টাকা, দাম ও নিয়ম নিয়ে সাধারণ প্রশ্ন '
            '(${banglaDigits(_questions.length)}টি)',
            [for (final (title, text) in _questions) _answer(title, text)],
          ),
        ],
      ),
    ),
  );

  static Widget _fold(String title, List<Widget> children) => ExpansionTile(
    tilePadding: const EdgeInsets.symmetric(horizontal: 12),
    childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
    expandedCrossAxisAlignment: CrossAxisAlignment.start,
    iconColor: AppColors.primaryColor,
    collapsedIconColor: AppColors.homeTextColor3,
    title: Text(
      title,
      style: TextStyle(
        color: AppColors.homeTextColor1,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ),
    children: children,
  );

  static Widget _answer(String title, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        HomeText(text),
      ],
    ),
  );
}
