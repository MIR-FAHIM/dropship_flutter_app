import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../common/page_contents.dart';
import '../controller/categories_controller.dart';
import '../controller/product_list_controller.dart';
import '../model/product_category.dart';
import 'widgets/product_grid.dart';
import 'widgets/product_parts.dart';

/// All Products, Weekly Top Products, or the products of one category.
class ProductListView extends GetView<ProductListController> {
  const ProductListView(this.kind, {super.key});

  final ProductListKind kind;

  @override
  String get tag => kind.name;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => controller.load(quiet: true),
      child: CustomScrollView(
        key: PageStorageKey('products-${kind.name}'),
        controller: controller.scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: PageContents(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (kind == ProductListKind.weekly) const _WeeklyNote(),
                    _Search(controller),
                    const SizedBox(height: 8),
                    _Categories(controller),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ),
          Obx(() => _list()),
          SliverToBoxAdapter(child: Obx(() => _end())),
        ],
      ),
    );
  }

  Widget _list() {
    final products = controller.products.toList();
    if (controller.loading.value) {
      return const SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverToBoxAdapter(
          child: HomeLoadingRows(count: 4, height: 170),
        ),
      );
    }
    if (products.isEmpty) {
      return SliverToBoxAdapter(
        child: controller.failed.value
            ? ProductMessage(
                'পণ্যের তালিকা আনা যায়নি।',
                onRetry: controller.load,
              )
            : ProductMessage(_emptyText),
      );
    }
    return ProductGrid(products, onOpen: controller.open);
  }

  String get _emptyText {
    final filtered =
        controller.search.isNotEmpty || controller.categoryId.value != null;
    if (kind != ProductListKind.weekly) return 'কোনো পণ্য পাওয়া যায়নি।';
    return filtered
        ? 'এই ফিল্টারে এই সপ্তাহের কোনো প্রস্তাবিত পণ্য নেই।'
        : 'এই সপ্তাহের প্রস্তাবিত পণ্য এখনো যোগ করা হয়নি।';
  }

  Widget _end() {
    if (controller.loading.value || controller.products.isEmpty) {
      return const SizedBox.shrink();
    }
    if (controller.loadingMore.value) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (controller.failed.value) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: HomeSmallButton('আরও দেখুন', onTap: controller.loadMore),
        ),
      );
    }
    return const SizedBox(height: 20);
  }
}

class _Search extends StatelessWidget {
  const _Search(this.controller);

  final ProductListController controller;

  @override
  Widget build(BuildContext context) => Obx(
    () => TextField(
      controller: controller.searchField,
      onChanged: controller.typed,
      onSubmitted: controller.submit,
      textInputAction: TextInputAction.search,
      style: authInputStyle,
      decoration: authDecoration(
        hint: 'Search by name or SKU…',
        icon: Icons.search_rounded,
        suffix: controller.search.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: controller.clearSearch,
                icon: Icon(
                  Icons.close_rounded,
                  color: AppColors.homeTextColor3,
                ),
              ),
      ),
    ),
  );
}

class _Categories extends GetView<CategoriesController> {
  const _Categories(this.list);

  final ProductListController list;

  @override
  Widget build(BuildContext context) => Obx(() {
    final chosen = list.categoryId.value;
    final List<ProductCategory> choices;
    if (list.kind == ProductListKind.category) {
      // The category that was opened, with what is inside it.
      final opened = controller.byId(chosen);
      if (opened == null) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              opened.name,
              style: TextStyle(
                color: AppColors.homeTextColor1,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (opened.children.isNotEmpty)
            _row([
              for (final child in opened.children)
                ProductChip(
                  child.name,
                  selected: false,
                  onTap: () => list.root.open('/app/productlist/${child.id}'),
                ),
            ]),
        ],
      );
    }
    choices = controller.categories.toList();
    return _row([
      ProductChip(
        'All Products',
        selected: chosen == null,
        onTap: () => list.chooseCategory(null),
      ),
      for (final category in choices)
        ProductChip(
          category.name,
          selected: category.id == chosen,
          onTap: () => list.chooseCategory(category.id),
        ),
    ]);
  });

  Widget _row(List<Widget> chips) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: 6, children: chips),
  );
}

class _WeeklyNote extends GetView<ProductListController> {
  const _WeeklyNote();

  @override
  String get tag => ProductListKind.weekly.name;

  @override
  Widget build(BuildContext context) => HomeCard(
    accent: AppColors.primaryColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeCardTitle(
          'এই সপ্তাহের প্রস্তাবিত পণ্য',
          trailing: Obx(
            () => controller.loading.value
                ? const SizedBox.shrink()
                : Text(
                    '${banglaNumber(controller.total.value)} টি পণ্য',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
        const HomeText(
          'এই সপ্তাহে বাছাই করা পণ্যগুলো নিয়ে কাজ করলে ভালো ফল পাওয়ার '
          'সম্ভাবনা আছে।',
        ),
      ],
    ),
  );
}
