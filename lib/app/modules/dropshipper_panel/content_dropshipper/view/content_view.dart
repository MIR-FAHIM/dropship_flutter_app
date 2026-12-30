import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/page_contents.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/content_controller.dart';
import 'feed_post_card.dart';

class ContentView extends GetView<ContentController> {
  const ContentView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'facebook-content',
    scroll: controller.posts.scroll,
    onRefresh: () => controller.posts.load(quiet: true),
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeText(
                  'রেডিমেড ফেসবুক মার্কেটিং কনটেন্ট ও ছবি — সরাসরি কপি করে আপনার '
                  'পেজে পোস্ট করুন!',
                  size: 13.5,
                ),
                const SizedBox(height: 10),
                _search(),
              ],
            ),
          ),
        ),
      ),
      PagedSliver(
        controller.posts,
        empty: () => ProductMessage(
          controller.search.isEmpty
              ? 'শিগগিরই নতুন ফেসবুক মার্কেটিং পোস্ট আসছে!'
              : '"${controller.search.value}" এর জন্য কোনো কনটেন্ট পাওয়া যায়নি',
          onRetry: controller.search.isEmpty ? null : controller.clearSearch,
          action: 'সব পোস্ট দেখুন',
        ),
        builder: FeedPostCard.new,
      ),
    ],
  );

  Widget _search() => Obx(
    () => TextField(
      controller: controller.searchField,
      onSubmitted: controller.submitSearch,
      textInputAction: TextInputAction.search,
      style: authInputStyle,
      decoration: authDecoration(
        hint: 'প্রোডাক্ট নাম বা কিওয়ার্ড দিয়ে সার্চ করুন...',
        icon: Icons.search_rounded,
        suffix: controller.search.isEmpty
            ? IconButton(
                tooltip: 'Search',
                onPressed: () =>
                    controller.submitSearch(controller.searchField.text),
                icon: Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.primaryColor,
                ),
              )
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
