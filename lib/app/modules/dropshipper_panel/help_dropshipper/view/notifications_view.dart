import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../common/bangla.dart';
import '../../common/money_boxes.dart';
import '../../common/page_contents.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'notifications',
    scroll: controller.rows.scroll,
    onRefresh: () => controller.rows.load(quiet: true),
    slivers: [
      const SliverToBoxAdapter(child: PageContents(child: _Header())),
      PagedSliver<Map<String, dynamic>>(
        controller.rows,
        empty: () => controller.hasFilter
            ? ProductMessage(
                'No notifications found.',
                action: 'Clear filters',
                onRetry: controller.clearFilters,
              )
            : const ProductMessage('No notifications found.'),
        builder: _NotificationCard.new,
      ),
    ],
  );
}

class _Header extends GetView<NotificationsController> {
  const _Header();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Obx(() {
      final counts = controller.counts.value;
      final marking = controller.markingAll.value;
      final type = controller.type.value;
      final module = controller.module.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          MoneyBoxes(format: groupDigits, [
            ('Total', counts?.total, AppColors.homeTextColor1),
            ('Unread', counts?.unread, AppColors.accentBlue),
            ('Read', counts?.read, AppColors.greenTextColor),
          ]),
          AuthOutlineButton(
            label: marking ? 'Marking…' : 'Mark all as read',
            icon: Icons.done_all_rounded,
            onTap: marking || (counts?.unread ?? 0) == 0
                ? null
                : controller.markAllRead,
          ),
          TextField(
            controller: controller.searchField,
            onChanged: controller.typed,
            onSubmitted: controller.submit,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            style: authInputStyle,
            decoration: authDecoration(
              hint: 'Search notifications',
              icon: Icons.search_rounded,
            ),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final MapEntry(:key, :value)
                  in NotificationsController.tabs.entries)
                ProductChip(
                  value,
                  selected: controller.tab.value == key,
                  onTap: () => controller.chooseTab(key),
                ),
            ],
          ),
          if (type.isNotEmpty || module.isNotEmpty)
            Wrap(
              spacing: 6,
              children: [
                if (type.isNotEmpty)
                  ProductChip(
                    'Type: ${notificationWord(type)}  ✕',
                    selected: true,
                    onTap: () => controller.chooseType(''),
                  ),
                if (module.isNotEmpty)
                  ProductChip(
                    'Module: ${notificationWord(module)}  ✕',
                    selected: true,
                    onTap: () => controller.chooseModule(''),
                  ),
              ],
            ),
        ],
      );
    }),
  );
}

String notificationWord(String code) => code.replaceAll('_', ' ');

class _NotificationCard extends GetView<NotificationsController> {
  const _NotificationCard(this.item);

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final read = RootDropshipperController.isRead(item);
    final linked = RootDropshipperController.notificationPage(item) != null;
    final type = '${item['type'] ?? ''}';
    final module = '${item['module'] ?? ''}';
    return HomeCard(
      accent: read ? null : AppColors.primaryColor,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  '${item['title'] ?? 'Notification'}',
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (!read) OrderTag('Unread', color: AppColors.primaryColor),
            ],
          ),
          const SizedBox(height: 4),
          HomeText('${item['subtitle'] ?? item['message'] ?? '-'}'),
          const SizedBox(height: 4),
          HomeText(
            shortDateTime(item['created_at']),
            size: 11.5,
            color: AppColors.homeTextColor3,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (type.isNotEmpty)
                OrderTag(
                  notificationWord(type),
                  color: AppColors.homeTextColor3,
                  onTap: () => controller.chooseType(type),
                ),
              if (module.isNotEmpty && module != type)
                OrderTag(
                  notificationWord(module),
                  color: AppColors.homeTextColor3,
                  onTap: () => controller.chooseModule(module),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (linked)
                HomeSmallButton(
                  type == 'product_campaign' ? 'প্রোডাক্ট দেখুন →' : 'দেখুন →',
                  onTap: () => controller.open(item),
                ),
              Obx(() {
                final busy = controller.busy.contains(
                  NotificationsController.idOf(item),
                );
                return TextButton(
                  onPressed: busy ? null : () => controller.toggle(item),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.homeTextColor2,
                    disabledForegroundColor: AppColors.homeTextColor3,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(
                    read ? 'Mark unread' : 'Mark read',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}
