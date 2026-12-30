import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart';
import '../controller/product_page_card_controller.dart';
import '../controller/store_pages_controller.dart';
import '../model/store_page.dart';
import 'page_design_view.dart';
import 'store_page_form.dart';

/// Inside the product details: the dropshipper's own landing page for this
/// product, or the way to make one.
class ProductPageCard extends GetView<ProductPageCardController> {
  const ProductPageCard(this.product, {super.key, required this.onChanged});

  final Product product;

  /// Loads the product again, with its page.
  final Future<void> Function() onChanged;

  Future<void> _form(BuildContext context, StorePage? page) async {
    if (await openStorePageForm(context, product, page) != null) {
      await onChanged();
    }
  }

  Future<void> _design(BuildContext context, StorePage page) async {
    if (await openPageDesign(context, page) != null) await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final page = StorePage.of(product);
    return HomeCard(
      child: page == null
          ? Obx(() => _none(context))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeCardTitle(
                  'Product Page',
                  trailing: OrderTag(
                    page.published ? 'published' : 'draft',
                    color: page.published
                        ? AppColors.greenTextColor
                        : AppColors.golden,
                  ),
                ),
                HomeText(
                  'Title: ${page.title.isEmpty ? product.name : page.title}\n'
                  'Theme: ${page.template}\n'
                  'Selling: ${taka(page.price)}'
                  '${page.discountPrice > 0 ? '\nDiscount: ${taka(page.discountPrice)}' : ''}',
                ),
                if (page.slug.isNotEmpty)
                  InkWell(
                    onTap: () => StorePagesController.copyLink(page),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: HomeText(
                              page.link,
                              size: 12.5,
                              color: AppColors.accentBlue,
                            ),
                          ),
                          Icon(
                            Icons.copy_rounded,
                            size: 16,
                            color: AppColors.accentBlue,
                          ),
                        ],
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  children: [
                    if (page.slug.isNotEmpty)
                      HomeSmallButton(
                        'View Public Page',
                        onTap: () => StorePagesController.view(page),
                      ),
                    HomeSmallButton(
                      'Edit Product Page',
                      onTap: () => _form(context, page),
                    ),
                    HomeSmallButton(
                      'Customize Design',
                      onTap: () => _design(context, page),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _none(BuildContext context) {
    final hasShop = controller.hasShop.value;
    final failed = controller.failed.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        HomeText(
          hasShop == false
              ? 'After Setup your shop you can generate product landing page.'
              : 'নিজের দাম দিয়ে এই পণ্যের ল্যান্ডিং পেজ বানান।',
          size: 12.5,
        ),
        if (hasShop == null)
          AuthOutlineButton(
            label: failed ? 'আবার চেষ্টা করুন' : 'Checking shop setup...',
            onTap: failed ? controller.load : null,
          )
        else if (hasShop)
          AuthOutlineButton(
            label: 'Make Product Page',
            icon: Icons.web_rounded,
            onTap: product.orderable ? () => _form(context, null) : null,
          )
        else
          AuthOutlineButton(
            label: 'Setup your own shop',
            icon: Icons.storefront_rounded,
            onTap: controller.setUpShop,
          ),
      ],
    );
  }
}
