import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../checkout_dropshipper/view/add_to_cart_sheet.dart';
import '../../common/page_contents.dart';
import '../../facebook_dropshipper/view/facebook_post_view.dart';
import '../../facebook_dropshipper/view/fb_parts.dart';
import '../../my_store_dropshipper/view/product_page_card.dart';
import '../controller/product_details_controller.dart';
import '../model/product.dart';
import 'product_details_sections.dart';
import 'widgets/photo_viewer.dart';
import 'widgets/product_parts.dart';

/// Everything a dropshipper needs to sell one product.
class ProductDetailsView extends GetView<ProductDetailsController> {
  const ProductDetailsView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final product = controller.product.value;
    if (product == null) {
      return controller.loading.value
          ? const Padding(
              padding: EdgeInsets.all(14),
              child: HomeLoadingRows(count: 4, height: 130),
            )
          : ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.load,
            child: SingleChildScrollView(
              key: PageStorageKey('product-${product.id}'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              child: PageContents(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Photos(product),
                    _Main(product),
                    _Actions(product),
                    if (product.variants.isNotEmpty) _Variants(product),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: FbButton(
                        'Facebook-এ পোস্ট করুন',
                        onTap: () {
                          controller.postToFacebook();
                          openFacebookPost(context, product.id);
                        },
                      ),
                    ),
                    ProductPageCard(product, onChanged: controller.load),
                    ProductGuide(product),
                    if (product.videos.isNotEmpty)
                      ProductSeen('videos', child: ProductVideos(product)),
                    ProductSeen(
                      'description',
                      child: ProductDescription(product),
                    ),
                    ProductSeen('tabs', child: ProductTabs(product)),
                  ],
                ),
              ),
            ),
          ),
        ),
        _OrderBar(product),
      ],
    );
  });
}

class _Photos extends StatefulWidget {
  const _Photos(this.product);

  final Product product;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  final controller = Get.find<ProductDetailsController>();
  late final _pages = PageController(initialPage: controller.photo.value);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.product.images;
    final width = MediaQuery.sizeOf(context).width;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            // Square on a phone, not the whole screen on a tablet.
            height: (width - 24).clamp(0, 420).toDouble(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photos.isEmpty)
                  const ProductPhoto(null)
                else
                  PageView.builder(
                    controller: _pages,
                    itemCount: photos.length,
                    onPageChanged: (index) => controller.photo.value = index,
                    itemBuilder: (_, index) => Semantics(
                      button: true,
                      label: 'Photo ${index + 1} of ${photos.length}',
                      child: GestureDetector(
                        onTap: () => showProductPhotos(
                          context,
                          photos,
                          index,
                          onSave: (url) => controller.savePhotos([url]),
                        ),
                        child: ProductPhoto(photos[index], width: width),
                      ),
                    ),
                  ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: FavouriteButton(widget.product),
                ),
              ],
            ),
          ),
        ),
        if (photos.length > 1)
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) => Obx(
                () => GestureDetector(
                  onTap: () => _pages.jumpToPage(index),
                  child: Container(
                    width: 54,
                    clipBehavior: Clip.antiAlias,
                    foregroundDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        width: 2,
                        color: controller.photo.value == index
                            ? AppColors.primaryColor
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ProductPhoto(photos[index], width: 54),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _Main extends GetView<ProductDetailsController> {
  const _Main(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final max = product.maxResellPrice;
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            product.name,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 18,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => controller.root.open(DropshipperPaths.guideline),
            child: Row(
              children: [
                ProductStarBadge(product.star),
                const SizedBox(width: 8),
                Expanded(
                  child: HomeText(Product.starMeaning[product.star]!, size: 12),
                ),
                Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: AppColors.homeTextColor3,
                  semanticLabel: 'রেটিং মানে কী?',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _fact('আপনার কেনা দাম', taka(product.price), big: true),
              _fact(
                'স্টক',
                product.stock == null ? 'N/A' : '${product.stock}',
                color: product.outOfStock ? AppColors.redTextColor : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _fact(
                'ক্যাটাগরি',
                [
                  product.category,
                  product.subCategory,
                ].where((t) => t.isNotEmpty).join(' › '),
              ),
              _fact('ইউনিট', product.unit),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _fact(
                'SKU',
                product.sku,
                onTap: product.sku.isEmpty ? null : controller.copySku,
              ),
              _fact('জোন', product.district),
            ],
          ),
          if (product.storeId case final store?) ...[
            const SizedBox(height: 8),
            HomeSmallButton(
              'View Shop',
              onTap: () =>
                  controller.root.open(DropshipperPaths.storeProducts(store)),
            ),
          ],
          if (max != null) ...[
            const SizedBox(height: 14),
            AuthBanner(
              'সর্বোচ্চ বিক্রয় মূল্য: ${taka(max)}',
              tone: AuthTone.info,
            ),
          ],
          if (!product.orderable) ...[
            const SizedBox(height: 14),
            const AuthBanner(
              'এই পণ্যটি এখন পাওয়া যাচ্ছে না। এখন এই পণ্যের অর্ডার নেওয়া '
              'হচ্ছে না। অন্য পণ্য দেখুন।',
            ),
          ],
        ],
      ),
    );
  }

  Widget _fact(
    String label,
    String value, {
    bool big = false,
    Color? color,
    VoidCallback? onTap,
  }) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.homeTextColor3, fontSize: 11.5),
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  value.isEmpty ? 'N/A' : value,
                  style: TextStyle(
                    color:
                        color ??
                        (big
                            ? AppColors.primaryColor
                            : AppColors.homeTextColor1),
                    fontSize: big ? 21 : 14,
                    fontWeight: big ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 5),
                Icon(
                  Icons.copy_rounded,
                  size: 14,
                  color: AppColors.homeTextColor3,
                ),
              ],
            ],
          ),
        ],
      ),
    ),
  );
}

class _Actions extends GetView<ProductDetailsController> {
  const _Actions(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
    child: Obx(() {
      final busy = controller.busy.value;
      return Row(
        children: [
          _button(
            Icons.download_rounded,
            busy ? 'অপেক্ষা করুন' : 'ছবি সেভ',
            busy || product.images.isEmpty
                ? null
                : () => controller.savePhotos(product.images),
          ),
          _button(
            Icons.share_rounded,
            'শেয়ার',
            busy ? null : controller.share,
          ),
          _button(Icons.title_rounded, 'টাইটেল কপি', controller.copyTitle),
          _button(Icons.notes_rounded, 'বিবরণ কপি', controller.copyDescription),
          _button(
            Icons.support_agent_rounded,
            'সাপোর্ট',
            controller.askSupport,
          ),
        ],
      );
    }),
  );

  Widget _button(IconData icon, String label, VoidCallback? onTap) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryColor, size: 22),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.homeTextColor2,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Variants extends GetView<ProductDetailsController> {
  const _Variants(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: group, value: items)
            in product.variants.entries) ...[
          Text(
            group,
            style: TextStyle(
              color: AppColors.homeTextColor1,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          Obx(
            () => Wrap(
              spacing: 8,
              children: [
                for (final item in items)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.color != null)
                        Container(
                          width: 16,
                          height: 16,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(item.color!),
                            border: Border.all(color: Colors.white38),
                          ),
                        ),
                      ProductChip(
                        item.stock > 0 ? item.label : '${item.label} (শেষ)',
                        selected: controller.chosen[group] == item.id,
                        onTap: item.stock > 0
                            ? () => controller.chooseVariant(group, item)
                            : null,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _OrderBar extends GetView<ProductDetailsController> {
  const _OrderBar(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: const BoxDecoration(
      color: Color(0xFF0E1521),
      border: Border(top: BorderSide(color: Color(0xFF1E293B))),
    ),
    child: Row(
      children: [
        Text(
          taka(product.price),
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          tooltip: 'Add to Cart',
          onPressed: product.orderable
              ? () => showAddToCart(context, product, controller.chosen)
              : null,
          style: IconButton.styleFrom(
            backgroundColor: const Color(0xFF1A2333),
            fixedSize: const Size.square(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: Icon(
            Icons.add_shopping_cart_rounded,
            color: product.orderable
                ? AppColors.primaryColor
                : AppColors.homeTextColor3,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: AuthButton(
            label: product.orderable ? 'Quick Order' : 'এখন পাওয়া যাচ্ছে না',
            icon: Icons.bolt_rounded,
            onTap: product.orderable ? controller.quickOrder : null,
          ),
        ),
      ],
    ),
  );
}
