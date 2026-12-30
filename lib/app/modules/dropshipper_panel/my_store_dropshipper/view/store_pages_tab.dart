import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/ask_first.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/store_pages_controller.dart';
import '../model/page_design.dart';
import '../model/store_page.dart';
import 'my_store_view.dart';
import 'page_design_view.dart';
import 'store_page_form.dart';

class StorePagesTab extends GetView<StorePagesController> {
  const StorePagesTab({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'store-pages',
    scroll: controller.pages.scroll,
    onRefresh: () => controller.pages.load(quiet: true),
    slivers: [
      const StoreTabs(),
      PagedSliver<StorePage>(
        controller.pages,
        empty: () => Column(
          children: [
            const ProductMessage('No product pages created yet.'),
            const HomeText(
              'যেকোনো পণ্যের পেজ থেকে ল্যান্ডিং পেজ তৈরি করা যায়।',
            ),
            const SizedBox(height: 12),
            AuthOutlineButton(
              label: 'All Products',
              icon: Icons.inventory_2_outlined,
              onTap: () => controller.root.open(DropshipperPaths.products),
            ),
          ],
        ),
        builder: (page) => _PageCard(page, key: ValueKey(page.id)),
      ),
    ],
  );
}

class _PageCard extends GetView<StorePagesController> {
  const _PageCard(this.page, {super.key});

  final StorePage page;

  Future<void> _remove() async {
    final yes = await askFirst(
      'Delete this product page?',
      text: 'লিংকটি আর কাজ করবে না।',
      yes: 'Delete',
    );
    if (yes) await controller.remove(page);
  }

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(
                dimension: 56,
                child: ProductPhoto(page.product.image, width: 56),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    page.title.isEmpty ? page.product.name : page.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.homeTextColor1,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (page.title.isNotEmpty && page.title != page.product.name)
                    HomeText(page.product.name, size: 12),
                  HomeText(
                    '/${page.slug}',
                    size: 11.5,
                    color: AppColors.accentBlue,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            HomeText('Price ${taka(page.price)}'),
            if (page.discountPrice > 0)
              HomeText(
                'Discount ${taka(page.discountPrice)}',
                color: AppColors.greenTextColor,
              ),
            OrderTag(
              PageDesign.templates[page.template]!,
              color: AppColors.accentBlue,
            ),
          ],
        ),
        Obx(() {
          final busy = controller.busy.value == page.id;
          return Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: AppColors.primarydeepLightColor,
                value: page.published,
                onChanged: busy ? null : (_) => controller.toggle(page),
                title: HomeText(
                  page.published ? 'Published' : 'Draft',
                  color: page.published
                      ? AppColors.greenTextColor
                      : AppColors.golden,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _button(
                    'View',
                    Icons.open_in_new_rounded,
                    () => StorePagesController.view(page),
                  ),
                  _button(
                    'Copy link',
                    Icons.link_rounded,
                    () => StorePagesController.copyLink(page),
                  ),
                  _button('Edit', Icons.edit_outlined, () async {
                    final saved = await openStorePageForm(
                      context,
                      page.product,
                      page,
                    );
                    if (saved != null) controller.changed(saved);
                  }),
                  _button('Design', Icons.palette_outlined, () async {
                    final saved = await openPageDesign(context, page);
                    if (saved != null) controller.changed(saved);
                  }),
                  _button(
                    'Delete',
                    Icons.delete_outline_rounded,
                    busy ? null : _remove,
                    color: AppColors.redTextColor,
                  ),
                ],
              ),
            ],
          );
        }),
      ],
    ),
  );

  Widget _button(
    String label,
    IconData icon,
    VoidCallback? onTap, {
    Color? color,
  }) => IconButton(
    tooltip: label,
    onPressed: onTap,
    icon: Icon(icon, size: 21, color: color ?? AppColors.primaryColor),
  );
}
