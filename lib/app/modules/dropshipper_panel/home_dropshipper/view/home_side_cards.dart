import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../controller/home_dropshipper_controller.dart';
import 'home_card.dart';

class HomeNoticesCard extends GetView<HomeDropshipperController> {
  const HomeNoticesCard({super.key});

  static Color priorityColor(String priority) => switch (priority) {
    'urgent' => AppColors.redTextColor,
    'high' => const Color(0xFFFB923C),
    'low' => AppColors.homeTextColor3,
    _ => AppColors.accentBlue,
  };

  @override
  Widget build(BuildContext context) {
    return HomeCard(
      child: Obx(() {
        final notices = controller.notices.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeCardTitle(
              controller.root.inBangla.value
                  ? '📢 বিজ্ঞপ্তি বোর্ড'
                  : '📢 Notice Board',
              trailing: HomeSmallButton(
                'View All',
                onTap: () => controller.shortcut(
                  DropshipperPaths.notices,
                  'notice board',
                ),
              ),
            ),
            if (controller.noticesLoading.value && notices.isEmpty)
              const HomeLoadingRows()
            else if (controller.noticesFailed.value && notices.isEmpty)
              _Retry('Failed to load notices.', onRetry: controller.loadNotices)
            else if (notices.isEmpty)
              HomeText('No notices available', color: AppColors.homeTextColor3)
            else
              for (final notice in notices) _notice(notice),
          ],
        );
      }),
    );
  }

  Widget _notice(Map<String, dynamic> notice) {
    final priority = '${notice['priority'] ?? 'normal'}'.toLowerCase();
    final color = priorityColor(priority);
    final date = shortDateTime(notice['published_at']);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B111C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${notice['title'] ?? 'Untitled notice'}',
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  priority.capitalizeFirst ?? priority,
                  style: TextStyle(
                    color: color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${notice['message'] ?? '-'}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.homeTextColor2,
              fontSize: 12.5,
              height: 1.45,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (date.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              date,
              style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class HomeTipsCard extends GetView<HomeDropshipperController> {
  const HomeTipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    Widget tip(String text, {String? action, String? path, String? name}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeText(text),
              if (action != null)
                InkWell(
                  onTap: () => controller.shortcut(path!, name!),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '$action →',
                      style: TextStyle(
                        color: AppColors.greenTextColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
    return HomeCard(
      accent: AppColors.greenTextColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => HomeCardTitle(
              controller.root.inBangla.value
                  ? '💡 টিপস বোর্ড'
                  : '💡 Tips Board',
            ),
          ),
          tip(
            '🔗 আপনার Facebook Page-এর সঙ্গে কাজ আরও সহজ করতে পেজগুলো সরাসরি '
            'ResellerBrain-এর সঙ্গে কানেক্ট করে নিন। তাহলে এখান থেকেই এক '
            'ক্লিকে পণ্যের ছবি ও বিবরণসহ পোস্ট করতে পারবেন।',
            action: 'Facebook Page কানেক্ট করুন',
            path: DropshipperPaths.facebookPages,
            name: 'guide: facebook pages',
          ),
          tip(
            '📣 কীভাবে ভালো Facebook Content তৈরি করবেন বুঝতে:',
            action: 'এই Facebook Content-গুলো দেখুন',
            path: DropshipperPaths.content,
            name: 'guide: content',
          ),
          tip(
            '🛍️ বিক্রি বাড়াতে ই-কমার্স ওয়েবসাইট অনেক উপকারী, আর দীর্ঘমেয়াদি '
            'ব্যবসা গড়তেও সহায়তা করে। অটোমেটেড ই-কমার্স কীভাবে পাবেন জানতে:',
            action: 'এখানে দেখুন',
            path: DropshipperPaths.ecommerce,
            name: 'guide: ecommerce website',
          ),
          tip(
            '📞 অর্ডার পেলে কাস্টমারকে ফোন করে অর্ডারটি নিশ্চিত করুন। এতে '
            'রিটার্নের ঝুঁকি কমে।',
          ),
        ],
      ),
    );
  }
}

class HomeLeaderboardCard extends GetView<HomeDropshipperController> {
  const HomeLeaderboardCard({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeCard(
      accent: AppColors.accentBlue,
      child: Obx(() {
        final period = controller.period.value;
        final rows = controller.leaderboard.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeCardTitle(
              controller.root.inBangla.value
                  ? '🏆 পণ্য লিডারবোর্ড'
                  : '🏆 Product Leaderboard',
              trailing: HomeSmallButton(
                'View All',
                onTap: () => controller.shortcut(
                  DropshipperPaths.leaderboard,
                  'product leaderboard',
                ),
              ),
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final entry in HomeDropshipperController.periods.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: entry.key == period,
                    onSelected: (_) => controller.choosePeriod(entry.key),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    backgroundColor: const Color(0xFF0B111C),
                    selectedColor: const Color(0xFF1E3A5F),
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      color: entry.key == period
                          ? AppColors.homeTextColor1
                          : AppColors.homeTextColor3,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (controller.leaderboardLoading.value)
              const HomeLoadingRows(count: 5, height: 30)
            else if (controller.leaderboardFailed.value)
              _Retry(
                'Failed to load leaderboard data.',
                onRetry: controller.loadLeaderboard,
              )
            else if (rows.isEmpty) ...[
              HomeText(
                'No product sales data for this period.',
                color: AppColors.homeTextColor3,
              ),
              if (period != 'all')
                TextButton(
                  onPressed: () => controller.choosePeriod('all'),
                  child: const Text('View All Time'),
                ),
            ] else ...[
              _row('Rank', 'Product', 'Sales', header: true),
              for (final (index, item) in rows.indexed) _product(index, item),
            ],
          ],
        );
      }),
    );
  }

  Widget _product(int index, Map<String, dynamic> item) {
    final product = asMap(item['product']);
    final id = asNumber(item['product_id'] ?? product['id']).toInt();
    final row = _row(
      '#${item['rank'] ?? index + 1}',
      '${product['name'] ?? 'Product #${id > 0 ? id : index + 1}'}',
      groupDigits(asNumber(item['total_clicks'])),
    );
    if (id <= 0) return row;
    return InkWell(
      onTap: () => controller.root.open(DropshipperPaths.product(id)),
      child: row,
    );
  }

  Widget _row(String rank, String name, String sales, {bool header = false}) {
    final style = TextStyle(
      color: header ? AppColors.homeTextColor3 : AppColors.homeTextColor1,
      fontSize: header ? 11.5 : 13,
      fontWeight: header ? FontWeight.w600 : FontWeight.w500,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.07)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Text(
              rank,
              style: style.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          const SizedBox(width: 10),
          Text(sales, style: style.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry(this.text, {required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: HomeText(text, color: AppColors.redTextColor)),
      TextButton(onPressed: onRetry, child: const Text('Retry')),
    ],
  );
}
