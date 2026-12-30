import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/favourites_controller.dart';
import 'widgets/product_grid.dart';
import 'widgets/product_parts.dart';

class FavouritesView extends GetView<FavouritesController> {
  const FavouritesView({super.key});

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: controller.load,
    child: Obx(() {
      final items = controller.items.toList();
      return CustomScrollView(
        key: const PageStorageKey('favourites'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (items.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.all(12),
              sliver: SliverToBoxAdapter(
                child: controller.loading.value
                    ? const HomeLoadingRows(count: 4, height: 170)
                    : controller.failed.value
                    ? ProductMessage(
                        'প্রিয় পণ্যের তালিকা আনা যায়নি।',
                        onRetry: controller.load,
                      )
                    : ProductMessage(
                        'এখনো কোনো প্রিয় পণ্য নেই। পণ্যের ♡ চিহ্নে চাপ দিয়ে '
                        'যোগ করুন।',
                        action: 'পণ্য দেখুন',
                        onRetry: () =>
                            controller.root.open(DropshipperPaths.products),
                      ),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              sliver: SliverToBoxAdapter(
                child: HomeText(
                  '${items.length} items',
                  color: AppColors.homeTextColor3,
                ),
              ),
            ),
            ProductGrid(
              [for (final item in items) item.product],
              onOpen: (product) =>
                  controller.root.open(DropshipperPaths.product(product.id)),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ],
      );
    }),
  );
}
