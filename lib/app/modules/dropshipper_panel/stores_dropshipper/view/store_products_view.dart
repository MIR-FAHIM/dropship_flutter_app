import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/page_contents.dart';
import '../../common/search_box.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_grid.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/store_products_controller.dart';

class StoreProductsView extends GetView<StoreProductsController> {
  const StoreProductsView({super.key});

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () => controller.products.load(quiet: true),
    child: CustomScrollView(
      key: const PageStorageKey('store-products'),
      controller: controller.products.scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: PageContents(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => HomeCardTitle('Store s${controller.storeId.value}'),
                  ),
                  SearchBox(
                    controller.searchField,
                    hint: 'পণ্য খুঁজুন...',
                    onChanged: controller.typed,
                  ),
                ],
              ),
            ),
          ),
        ),
        Obx(_products),
        SliverToBoxAdapter(child: Obx(_end)),
      ],
    ),
  );

  Widget _products() {
    final rows = controller.products;
    final visible = controller.visible;
    final problem = rows.problem.value;
    if (rows.loading.value) {
      return const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverToBoxAdapter(
          child: HomeLoadingRows(count: 4, height: 170),
        ),
      );
    }
    if (rows.items.isEmpty) {
      return SliverToBoxAdapter(
        child: problem.isEmpty
            ? const ProductMessage('এই স্টোরে এখনো কোনো পণ্য নেই।')
            : ProductMessage(problem, onRetry: rows.load),
      );
    }
    if (visible.isEmpty) {
      return SliverToBoxAdapter(
        child: rows.loadingMore.value
            ? const SizedBox.shrink()
            : const ProductMessage('কোনো পণ্য পাওয়া যায়নি।'),
      );
    }
    return ProductGrid(visible, onOpen: controller.open);
  }

  Widget _end() {
    final rows = controller.products;
    if (rows.loadingMore.value) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return rows.problem.isNotEmpty && rows.items.isNotEmpty
        ? Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: HomeSmallButton('আরও দেখুন', onTap: rows.loadMore),
            ),
          )
        : const SizedBox(height: 20);
  }
}
