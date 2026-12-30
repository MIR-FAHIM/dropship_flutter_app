import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../common/search_box.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/stores_controller.dart';
import '../model/vendor_store.dart';

class StoresView extends GetView<StoresController> {
  const StoresView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'stores',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Obx(_top),
          ),
        ),
      ),
      Obx(_stores),
    ],
  );

  Widget _top() {
    final all = controller.stores.value?.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCardTitle(all == null ? 'All Stores' : '$all Verified Stores'),
        const HomeText(
          'আপনার পছন্দের ভেন্ডর ও পাইকারি স্টোর সিলেক্ট করে কালেকশন এক্সপ্লোর '
          'করুন',
        ),
        const SizedBox(height: 10),
        SearchBox(
          controller.searchField,
          hint: 'স্টোর বা ক্যাটাগরি সার্চ করুন...',
          onChanged: controller.search.call,
        ),
        const SizedBox(height: 8),
        if (controller.types.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 6,
              children: [
                ProductChip(
                  'All Types ($all)',
                  selected: controller.type.isEmpty,
                  onTap: () => controller.type.value = '',
                ),
                for (final MapEntry(:key, :value) in controller.types.entries)
                  ProductChip(
                    '${key.capitalizeFirst} ($value)',
                    selected: controller.type.value == key,
                    onTap: () => controller.type.value = key,
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _stores() {
    final stores = controller.visible;
    if (controller.stores.value == null) {
      return SliverToBoxAdapter(
        child: controller.loading.value
            ? const HomeLoadingRows(count: 4, height: 150)
            : ProductMessage(
                'স্টোর লোড করা যায়নি। ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।',
                onRetry: controller.load,
              ),
      );
    }
    if (stores.isEmpty) {
      final search = controller.search.value.trim();
      final filtered = search.isNotEmpty || controller.type.isNotEmpty;
      return SliverToBoxAdapter(
        child: ProductMessage(
          search.isNotEmpty
              ? '"$search" এর সাথে মিলে এমন কোনো স্টোর নেই।'
              : 'কোনো স্টোর পাওয়া যায়নি।',
          onRetry: filtered ? controller.reset : null,
          action: 'ফিল্টার রিসেট করুন',
        ),
      );
    }
    return SliverList.builder(
      itemCount: stores.length,
      itemBuilder: (_, index) => _StoreCard(
        stores[index],
        onOpen: () => controller.root.open(
          DropshipperPaths.storeProducts(stores[index].id),
        ),
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard(this.store, {required this.onOpen});

  final VendorStore store;
  final VoidCallback onOpen;

  static Color _typeColor(String type) {
    final text = type.toLowerCase();
    if (text.contains('manufactur')) return const Color(0xFF047857);
    if (text.contains('distribut')) return const Color(0xFF7E22CE);
    if (text.contains('import')) return const Color(0xFFB45309);
    if (text.contains('wholesal')) return const Color(0xFF4338CA);
    return const Color(0xFF1D4ED8);
  }

  @override
  Widget build(BuildContext context) => HomeCard(
    padding: EdgeInsets.zero,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (store.banner != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(17),
                ),
                child: SizedBox(
                  height: 96,
                  child: ProductPhoto(store.banner, width: 400),
                ),
              ),
            Padding(padding: const EdgeInsets.all(14), child: _details()),
          ],
        ),
      ),
    ),
  );

  Widget _details() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        spacing: 12,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
              dimension: 48,
              child: store.logo != null
                  ? ProductPhoto(store.logo, width: 48)
                  : ColoredBox(
                      color: const Color(0xFF134E4A),
                      child: Center(
                        child: Text(
                          store.code.characters
                              .take(3)
                              .toString()
                              .toUpperCase(),
                          style: TextStyle(
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  store.code,
                  style: TextStyle(
                    color: AppColors.homeTextColor1,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                ProductBadge(
                  store.type.isEmpty
                      ? 'Supplier Store'
                      : store.type.capitalizeFirst!,
                  background: _typeColor(store.type),
                ),
              ],
            ),
          ),
          Icon(Icons.verified_rounded, size: 18, color: AppColors.accentBlue),
        ],
      ),
      const SizedBox(height: 10),
      HomeText(
        [
          '${banglaNumber(store.products)} টি পণ্য',
          if (store.district.isNotEmpty) store.district,
          if (store.fulfilment.isNotEmpty) 'Fulfilment ${store.fulfilment}',
        ].join(' · '),
      ),
      const SizedBox(height: 4),
      HomeSmallButton('পণ্য দেখুন', onTap: onOpen),
    ],
  );
}
