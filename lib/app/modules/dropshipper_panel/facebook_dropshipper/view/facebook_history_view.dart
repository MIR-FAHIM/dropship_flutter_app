import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/money_boxes.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/facebook_history_controller.dart';
import '../model/fb_post.dart';
import 'facebook_pages_view.dart';

class FacebookHistoryView extends GetView<FacebookHistoryController> {
  const FacebookHistoryView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'facebook-history',
    scroll: controller.posts.scroll,
    onRefresh: () => controller.posts.load(quiet: true),
    slivers: [
      const FacebookTop(),
      SliverToBoxAdapter(child: Obx(_numbers)),
      PagedSliver<FbPost>(
        controller.posts,
        empty: () => const ProductMessage(
          'এখনো কোনো পোস্ট নেই। যেকোনো প্রোডাক্টের পেজে গিয়ে নীল "Facebook-এ '
          'পোস্ট করুন" বাটনে চাপুন।',
        ),
        builder: (post) => _PostCard(post, key: ValueKey(post.id)),
      ),
    ],
  );

  Widget _numbers() {
    final refreshing = controller.refreshing.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MoneyBoxes(format: banglaNumber, [
          for (final (label, name) in const [
            ('মোট লাইক', 'likes'),
            ('মোট কমেন্ট', 'comments'),
            ('মোট শেয়ার', 'shares'),
          ])
            (
              label,
              asNumber(controller.totals[name]),
              AppColors.homeTextColor1,
            ),
        ]),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final MapEntry(key: code, value: label)
                in FbPost.filters.entries)
              ProductChip(
                switch (asNumber(
                  controller.counts[code.isEmpty ? 'all' : code],
                )) {
                  0 => label,
                  final count => '$label (${banglaDigits(count)})',
                },
                selected: controller.status.value == code,
                onTap: () => controller.choose(code),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AuthOutlineButton(
          label: refreshing ? 'আপডেট হচ্ছে…' : 'লাইক/কমেন্ট আপডেট',
          icon: Icons.refresh_rounded,
          onTap: refreshing ? null : controller.refreshStats,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _PostCard extends GetView<FacebookHistoryController> {
  const _PostCard(this.post, {super.key});

  final FbPost post;

  Future<void> _cancel() async {
    final yes = await askFirst(
      'পোস্টটি বাতিল করবেন?',
      text: 'এই শিডিউল করা পোস্ট Facebook-এ আর পোস্ট হবে না।',
      yes: 'হ্যাঁ, বাতিল করুন',
    );
    if (yes) await controller.cancel(post);
  }

  Color get _color => post.published
      ? AppColors.greenTextColor
      : post.scheduled
      ? AppColors.accentBlue
      : post.failed
      ? AppColors.redTextColor
      : AppColors.homeTextColor3;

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
                dimension: 60,
                child: ProductPhoto(post.image, width: 60),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OrderTag(post.statusName, color: _color),
                  if (post.page.isNotEmpty) HomeText(post.page, size: 12),
                  InkWell(
                    onTap: post.productId == null
                        ? null
                        : () => controller.openProduct(post.productId!),
                    child: Text(
                      post.product,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.homeTextColor1,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          post.caption,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: AppColors.homeTextColor2, fontSize: 12.5),
        ),
        const SizedBox(height: 6),
        HomeText(
          [
            '${post.scheduled ? 'পোস্ট হবে' : 'তৈরি'}: '
                '${banglaDateTime(post.time)}',
            if (post.photos > 0) '${banglaDigits(post.photos)}টি ছবি',
          ].join(' · '),
          size: 12,
          color: AppColors.homeTextColor3,
        ),
        if (post.failed && post.error.isNotEmpty) ...[
          const SizedBox(height: 8),
          AuthBanner(post.error),
        ],
        if (post.published)
          HomeText(
            '❤️ ${banglaNumber(post.likes)}   💬 ${banglaNumber(post.comments)}'
            '   ↗ ${banglaNumber(post.shares)}',
          ),
        if (post.scheduled)
          Obx(() {
            final busy = controller.busy.value == post.id;
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: AuthOutlineButton(
                label: busy ? 'বাতিল হচ্ছে…' : 'বাতিল করুন',
                color: AppColors.redTextColor,
                onTap: busy ? null : _cancel,
              ),
            );
          }),
        if (post.published && post.url.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: HomeSmallButton(
                'Facebook-এ দেখুন',
                onTap: () => FacebookHistoryController.openPost(post),
              ),
            ),
          ),
      ],
    ),
  );
}
