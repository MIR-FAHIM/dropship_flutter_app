import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/controller/root_dropshipper_controller.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../controller/categories_controller.dart';
import '../model/product_category.dart';
import 'widgets/product_parts.dart';

/// Every category with the ones inside it.
class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({super.key});

  void _open(ProductCategory category) => Get.find<RootDropshipperController>()
      .open('${DropshipperPaths.categoryProducts}${category.id}');

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: controller.load,
    child: Obx(() {
      final items = controller.categories.toList();
      return ListView(
        key: const PageStorageKey('categories'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          if (controller.loading.value)
            const HomeLoadingRows(count: 5, height: 90)
          else if (items.isEmpty)
            controller.failed.value
                ? ProductMessage(
                    'ক্যাটাগরি আনা যায়নি।',
                    onRetry: controller.load,
                  )
                : const ProductMessage('No categories available.')
          else
            for (final item in items) _card(item),
        ],
      );
    }),
  );

  Widget _card(ProductCategory item) => HomeCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          onTap: () => _open(item),
          contentPadding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 48,
              child: ProductPhoto(item.icon, width: 48),
            ),
          ),
          title: Text(
            item.name,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: HomeText(
            'We have ${item.products} winning products',
            size: 12,
            color: AppColors.homeTextColor3,
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: AppColors.homeTextColor3,
          ),
        ),
        if (item.children.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Wrap(
              spacing: 6,
              children: [
                for (final child in item.children) ...[
                  ProductChip(
                    child.name,
                    selected: false,
                    onTap: () => _open(child),
                  ),
                  for (final inner in child.children)
                    ProductChip(
                      '${child.name} › ${inner.name}',
                      selected: false,
                      onTap: () => _open(inner),
                    ),
                ],
              ],
            ),
          ),
      ],
    ),
  );
}
