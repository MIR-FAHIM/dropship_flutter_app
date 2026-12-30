import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../dropshipper_panel/common/bangla.dart';
import '../../controller/root_dropshipper_controller.dart';
import '../../model/dropshipper_menu.dart';

void showDropshipperNotifications(BuildContext context) {
  unawaited(Get.find<RootDropshipperController>().loadNotifications());
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF101725),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.75,
    ),
    builder: (_) => const _NotificationsSheet(),
  );
}

/// The latest 5 notifications.
class _NotificationsSheet extends GetView<RootDropshipperController> {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Obx(() {
        final items = controller.notifications.toList();
        final unread = controller.unreadCount.value;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notifications',
                          style: TextStyle(
                            color: AppColors.homeTextColor1,
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$unread unread',
                          style: TextStyle(
                            color: AppColors.homeTextColor3,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: unread == 0 ? null : controller.markAllRead,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryColor,
                      disabledForegroundColor: AppColors.homeTextColor3,
                    ),
                    child: const Text('Mark all read'),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.dividerColor),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  controller.notificationsLoading.value
                      ? 'Loading notifications...'
                      : 'No notifications found.',
                  style: TextStyle(color: AppColors.homeTextColor3),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final item in items)
                      _NotificationTile(
                        item,
                        onTap: () {
                          // Pages open behind the sheet, so it goes away first.
                          if (RootDropshipperController.notificationPage(
                                item,
                              ) !=
                              null) {
                            Navigator.pop(context);
                          }
                          controller.openNotification(item);
                        },
                      ),
                  ],
                ),
              ),
            Divider(height: 1, color: AppColors.dividerColor),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                controller.open(DropshipperPaths.notifications);
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('View all notifications'),
            ),
          ],
        );
      }),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile(this.item, {required this.onTap});

  final Map<String, dynamic> item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final read = RootDropshipperController.isRead(item);
    final linked = RootDropshipperController.notificationPage(item) != null;
    final tags = {
      for (final key in ['type', 'module'])
        if ('${item[key] ?? ''}'.isNotEmpty)
          '${item[key]}'.replaceAll('_', ' '),
    };
    return Material(
      color: read
          ? Colors.transparent
          : AppColors.primaryColor.withValues(alpha: 0.07),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item['title'] ?? 'Notification'}',
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${item['subtitle'] ?? item['message'] ?? '-'}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor2,
                        fontSize: 12.5,
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [
                        ...tags,
                        shortDateTime(item['created_at'], year: false),
                      ].where((text) => text.isNotEmpty).join('  ·  '),
                      style: TextStyle(
                        color: AppColors.homeTextColor3,
                        fontSize: 11,
                      ),
                    ),
                    if (linked) ...[
                      const SizedBox(height: 4),
                      Text(
                        item['type'] == 'product_campaign'
                            ? 'প্রোডাক্ট দেখুন →'
                            : 'দেখুন →',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!read)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(left: 10, top: 5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryColor,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
