import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../home_dropshipper/view/home_side_cards.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/notices_controller.dart';

class NoticesView extends GetView<NoticesController> {
  const NoticesView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'notices',
    scroll: controller.notices.scroll,
    onRefresh: () => controller.notices.load(quiet: true),
    slivers: [
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: HomeText('Latest reseller updates and announcements.'),
        ),
      ),
      PagedSliver<Map<String, dynamic>>(
        controller.notices,
        empty: () => const ProductMessage('No notices available'),
        builder: _card,
      ),
    ],
  );

  /// product_update → Product Update
  static String _label(Object? value, String none) {
    final text = '${value ?? ''}'.replaceAll('_', ' ').trim();
    return (text.isEmpty ? none : text).capitalize!;
  }

  Widget _card(Map<String, dynamic> notice) {
    final priority = '${notice['priority'] ?? 'normal'}'.toLowerCase();
    final published = shortDateTime(notice['published_at']);
    final expires = shortDateTime(notice['expires_at']);
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            '${notice['title'] ?? 'Untitled notice'}',
            trailing: OrderTag(
              _label(priority, 'Normal'),
              color: HomeNoticesCard.priorityColor(priority),
            ),
          ),
          HomeText('${notice['message'] ?? '-'}', size: 13.5),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              OrderTag(
                _label(notice['notice_type'], 'General'),
                color: AppColors.homeTextColor3,
              ),
              if (published.isNotEmpty)
                OrderTag('Published: $published', color: AppColors.accentBlue),
              if (expires.isNotEmpty)
                OrderTag('Expires: $expires', color: AppColors.golden),
            ],
          ),
        ],
      ),
    );
  }
}
