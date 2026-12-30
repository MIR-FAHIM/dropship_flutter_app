import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/my_hires_controller.dart';
import '../model/ad_expert.dart';
import '../model/hire.dart';
import '../model/hire_words.dart';

class MyHiresView extends GetView<MyHiresController> {
  const MyHiresView({super.key});

  void _findExperts() => controller.root.open(DropshipperPaths.hireExperts);

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'my-hires',
    scroll: controller.hires.scroll,
    onRefresh: () => controller.hires.load(quiet: true),
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeSmallButton('+ নতুন এক্সপার্ট খুঁজুন', onTap: _findExperts),
                const SizedBox(height: 6),
                Obx(() {
                  final open = controller.openCount.value;
                  return Wrap(
                    spacing: 6,
                    children: [
                      for (final MapEntry(:key, :value)
                          in MyHiresController.filters.entries)
                        ProductChip(
                          key == 'open' && open > 0
                              ? '$value · ${banglaDigits(open)}'
                              : value,
                          selected: controller.status.value == key,
                          onTap: () => controller.choose(key),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      PagedSliver(
        controller.hires,
        empty: () => ProductMessage(
          controller.status.value == 'all'
              ? 'এখনো কোনো রিকোয়েস্ট পাঠাননি।'
              : 'এখানে কোনো কাজ নেই।',
          onRetry: _findExperts,
          action: 'এক্সপার্ট খুঁজুন',
        ),
        builder: _HireCard.new,
      ),
    ],
  );
}

class HireStatusTag extends StatelessWidget {
  const HireStatusTag(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) => OrderTag(
    ExpertWords.of(Hire.statuses, status),
    color: switch (status) {
      'requested' => AppColors.golden,
      'contacted' || 'active' => AppColors.accentBlue,
      'completed' => AppColors.greenTextColor,
      'declined' => AppColors.redTextColor,
      _ => AppColors.homeTextColor3,
    },
  );
}

class _HireCard extends GetView<MyHiresController> {
  const _HireCard(this.hire);

  final Hire hire;

  @override
  Widget build(BuildContext context) {
    final now = HireWords.of(hire);
    final next = hire.next;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => controller.open(hire),
      child: HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(
              hire.title,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 14.5,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
            HireStatusTag(hire.status),
            if (now != null && next!.who.isNotEmpty)
              HomeText(
                next.isMine ? '✋ আপনার পালা: ${now.title}' : '🕒 ${now.title}',
                color: next.isMine ? AppColors.golden : null,
              ),
            HomeText(
              [
                hire.viaAdmin
                    ? 'ResellerBrain-এর মাধ্যমে'
                    : hire.partner?.name ?? '',
                ExpertWords.of(ExpertWords.skills, hire.skill),
                shortDateTime(hire.created, year: false),
                '💬 ${banglaDigits(hire.messages)}',
              ].where((part) => part.isNotEmpty).join(' · '),
              size: 12,
              color: AppColors.homeTextColor3,
            ),
          ],
        ),
      ),
    );
  }
}
