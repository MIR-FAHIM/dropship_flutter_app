import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../controller/home_dropshipper_controller.dart';
import 'campaign_products_card.dart';
import 'home_card.dart';
import '../../common/page_contents.dart';
import 'home_side_cards.dart';
import 'reseller_journey_card.dart';

/// Same blocks, in the same order, as the website's dropshipper dashboard.
class HomeDropshipperView extends GetView<HomeDropshipperController> {
  const HomeDropshipperView({super.key});

  static final _journeyKey = GlobalKey();

  void _showJourney() {
    final target = _journeyKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: SingleChildScrollView(
        key: const PageStorageKey('dropshipper-home'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        child: PageContents(
          child: Column(
            children: [
              const _WeeklyCard(),
              const CampaignProductsCard(),
              _WelcomeCard(onShowJourney: _showJourney),
              const _TakeCareCard(),
              const _MenuGrid(),
              const _EcommerceCard(),
              const HomeNoticesCard(),
              const HomeTipsCard(),
              const HomeLeaderboardCard(),
              ResellerJourneyCard(key: _journeyKey),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyCard extends GetView<HomeDropshipperController> {
  const _WeeklyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF084739), Color(0xFF096451)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => controller.root.open(DropshipperPaths.weeklyTop),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCDEFE1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.trending_up_rounded,
                    color: Color(0xFF085041),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '✨ সাপ্তাহিক পরামর্শ',
                        style: TextStyle(
                          color: Color(0xFFD1FAE5),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'এই সপ্তাহের প্রস্তাবিত পণ্য',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: 3),
                      HomeText(
                        'এই সপ্তাহে বাছাই করা পণ্যগুলো নিয়ে কাজ করলে ভালো ফল '
                        'পাওয়ার সম্ভাবনা আছে।',
                        color: Color(0xFFECFDF5),
                        size: 12.5,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'পণ্যের তালিকা দেখুন →',
                        style: TextStyle(
                          color: Color(0xFFA7F3D0),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeCard extends GetView<HomeDropshipperController> {
  const _WelcomeCard({required this.onShowJourney});

  final VoidCallback onShowJourney;

  static const _can = [
    (
      '💰 যেকোনো পণ্য নিজের দামে বিক্রি করে লাভ করুন।',
      'পণ্য দেখুন',
      DropshipperPaths.products,
    ),
    (
      '🖼️ পণ্যের ছবি ও কনটেন্ট ফ্রি ডাউনলোড করুন।',
      'কনটেন্ট দেখুন',
      DropshipperPaths.content,
    ),
    (
      '📘 আপনার Facebook পেজ ResellerBrain-এর সাথে কানেক্ট করুন — এক ক্লিকে একাধিক পেজে পণ্যের পোস্ট দিন।',
      'পেজ কানেক্ট করুন',
      DropshipperPaths.facebookPages,
    ),
    (
      '🤖 আপনার নিজের Claude AI-এর সাথে ResellerBrain যুক্ত করুন — চ্যাটে জিজ্ঞেস করেই পণ্য খুঁজুন, লাভ হিসাব করুন, অর্ডার ও ব্যালেন্স দেখুন।',
      'Claude যুক্ত করুন',
      DropshipperPaths.claudeAi,
    ),
    (
      '🔗 আপনার নিজের ই-কমার্স সাইট ResellerBrain-এর সাথে কানেক্ট করুন — স্টক ও অর্ডার অটোমেটিক চলবে।',
      'সাইট কানেক্ট করুন',
      DropshipperPaths.myWebsite,
    ),
    (
      '🛍️ ResellerBrain-এর পণ্যসহ সম্পূর্ণ রেডিমেড ই-কমার্স ওয়েবসাইট নিন — নিজের দাম বসিয়ে বিক্রি করুন।',
      'বিস্তারিত দেখুন',
      DropshipperPaths.ecommerce,
    ),
    (
      '📦 আপনার পছন্দের কোনো পণ্য নিয়ে কাজ করতে চাইলে ResellerBrain-এ প্রোডাক্ট সোর্সিং রিকোয়েস্ট করুন — আমরা দ্রুত আপনার জন্য পণ্যটি সোর্স করে দেব।',
      'রিকোয়েস্ট করুন',
      DropshipperPaths.sourcing,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'স্বাগতম, রিসেলার! 🚀',
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.4,
            ),
          ),
          HomeText(
            'ResellerBrain দিয়ে আপনি যা যা করতে পারবেন:',
            color: AppColors.homeTextColor3,
          ),
          const SizedBox(height: 12),
          for (final (index, (text, action, path)) in _can.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: const Color(0xFF0B111C),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => controller.shortcut(path, action),
                  child: Padding(
                    padding: const EdgeInsets.all(11),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: AppColors.primarydeepLightColor,
                          child: Text(
                            banglaDigits(index + 1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              HomeText(text),
                              const SizedBox(height: 3),
                              Text(
                                '$action →',
                                style: TextStyle(
                                  color: AppColors.primaryColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          FilledButton(
            onPressed: onShowJourney,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              '🛣️ ResellerBrain-এর সাথে আমার জার্নি দেখুন ↓',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _TakeCareCard extends GetView<HomeDropshipperController> {
  const _TakeCareCard();

  @override
  Widget build(BuildContext context) {
    const pink = Color(0xFFF472B6);
    return Obx(() {
      final card = controller.takeCare.value;
      if (card == null) return const SizedBox.shrink();
      return GestureDetector(
        onTap: () => controller.root.open(card.path),
        child: HomeCard(
          accent: pink,
          child: Row(
            children: [
              const CircleAvatar(
                radius: 21,
                backgroundColor: Color(0xFFDB2777),
                child: Icon(
                  Icons.volunteer_activism_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.title,
                      style: const TextStyle(
                        color: Color(0xFFFBCFE8),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        height: 1.4,
                      ),
                    ),
                    HomeText(card.note, size: 12.5),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: pink, size: 20),
            ],
          ),
        ),
      );
    });
  }
}

class _MenuGrid extends GetView<HomeDropshipperController> {
  const _MenuGrid();

  static const _items = [
    ('All Products', 'সমস্ত পণ্য', '📦', DropshipperPaths.products),
    ('All Store', 'All Store', '🏬', DropshipperPaths.stores),
    ('Winning Products', 'জয়ী পণ্য', '🏆', DropshipperPaths.weeklyTop),
    ('Facebook Content', 'ফেসবুক কনটেন্ট', '🚀', DropshipperPaths.content),
    ('Sales Guideline', 'বিক্রয় গাইডলাইন', '📗', DropshipperPaths.guideline),
    ('Learning Video', 'শিক্ষণ ভিডিও', '🎬', DropshipperPaths.learningVideo),
    (
      'Ecommerce Website',
      'ইকমার্স ওয়েবসাইট',
      '🛒',
      DropshipperPaths.ecommerce,
    ),
    (
      'Sales Dashboard',
      'বিক্রয় ড্যাশবোর্ড',
      '📊',
      DropshipperPaths.salesAndProfit,
    ),
    (
      'Balance Statement',
      'ব্যালেন্স স্টেটমেন্ট',
      '👛',
      DropshipperPaths.billing,
    ),
    ('Passive Income', 'প্যাসিভ ইনকাম', '💸', DropshipperPaths.passiveIncome),
    ('Support Center', 'সাপোর্ট সেন্টার', '🎧', DropshipperPaths.support),
    ('General Questions', 'সাধারণ প্রশ্ন', '❓', DropshipperPaths.faq),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: controller.searchField,
          onChanged: (text) => controller.search.value = text.trim(),
          style: TextStyle(color: AppColors.homeTextColor1, fontSize: 14),
          cursorColor: AppColors.primaryColor,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: const Color(0xFF101725),
            hintText: 'মেনু খুঁজুন…',
            hintStyle: TextStyle(
              color: AppColors.homeTextColor3,
              fontSize: 13.5,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: AppColors.homeTextColor3,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF1E293B)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.primaryColor),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final bangla = controller.root.inBangla.value;
          final wanted = controller.search.value.toLowerCase();
          final items = _items
              .where((i) => '${i.$1} ${i.$2}'.toLowerCase().contains(wanted))
              .toList();
          return LayoutBuilder(
            builder: (context, box) {
              const gap = 10.0;
              final columns = box.maxWidth >= 560 ? 3 : 2;
              final width = (box.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (name, banglaName, emoji, path) in items)
                    SizedBox(
                      width: width,
                      child: Material(
                        color: const Color(0xFF101725),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: Color(0xFF1E293B)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => controller.shortcut(path, name),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 64),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  emoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    bangla ? banglaName : name,
                                    style: TextStyle(
                                      color: AppColors.homeTextColor1,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        }),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _EcommerceCard extends GetView<HomeDropshipperController> {
  const _EcommerceCard();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.root.open(DropshipperPaths.ecommerce),
      child: HomeCard(
        accent: AppColors.primaryColor,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF085041),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.storefront_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'আপনার ব্যবসার জন্য স্বয়ংক্রিয় ই-কমার্স',
                    style: TextStyle(
                      color: AppColors.primaryLightColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const HomeText(
                    'আপনার ফেসবুক পেজ বা ব্যবসার জন্য কি একটি স্বয়ংক্রিয় '
                    'ই-কমার্স ওয়েবসাইট প্রয়োজন? রিসেলারব্রেইনের সব পণ্য, '
                    'স্টক ও অর্ডার স্বয়ংক্রিয়ভাবে পরিচালিত হবে—সম্পূর্ণ '
                    'ব্যবসার জন্য প্রস্তুত একটি অনলাইন স্টোর।',
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'বিস্তারিত জানতে যোগাযোগ করুন →',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
