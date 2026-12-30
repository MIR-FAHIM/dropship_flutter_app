import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/my_store_controller.dart';
import 'store_orders_tab.dart';
import 'store_pages_tab.dart';
import 'store_profile_tab.dart';

/// My Store: the shop's information, its landing pages and their orders.
class MyStoreView extends GetView<MyStoreController> {
  const MyStoreView({super.key});

  @override
  Widget build(BuildContext context) => Obx(
    () => switch (controller.tab.value) {
      StoreTab.information => const StoreProfileTab(),
      StoreTab.pages => const StorePagesTab(),
      StoreTab.orders => const StoreOrdersTab(),
    },
  );
}

/// The top of every tab.
class StoreTabs extends GetView<MyStoreController> {
  const StoreTabs({super.key, this.below});

  final Widget? below;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: PageContents(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HomeText(
              'Set up the shop information shown for your reseller business.',
            ),
            const SizedBox(height: 8),
            Obx(
              () => Wrap(
                spacing: 8,
                children: [
                  for (final tab in StoreTab.values)
                    ProductChip(
                      tab.label,
                      selected: controller.tab.value == tab,
                      onTap: () => controller.choose(tab),
                    ),
                ],
              ),
            ),
            if (below != null) ...[const SizedBox(height: 10), below!],
          ],
        ),
      ),
    ),
  );
}
