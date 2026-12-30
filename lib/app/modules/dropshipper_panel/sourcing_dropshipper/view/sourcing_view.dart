import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show plainNumber, taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/sourcing_controller.dart';
import '../model/sourcing_request.dart';
import 'sourcing_form.dart';

/// Product Sourcing Request: the form, and what was sent before.
class SourcingView extends GetView<SourcingController> {
  const SourcingView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'sourcing',
    scroll: controller.requests.scroll,
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(
                  () => HomeText(
                    controller.t(
                      "Can't find a product you want to sell? Send a photo — "
                          'Reseller Brain will source it and confirm a '
                          'wholesale price, packaging included.',
                      'যে পণ্য বিক্রি করতে চান সেটি খুঁজে পাচ্ছেন না? ছবি পাঠান — '
                          'রিসেলার ব্রেইন পণ্যটি সোর্স করে প্যাকেজিংসহ পাইকারি '
                          'দাম কনফার্ম করবে।',
                    ),
                    size: 13.5,
                  ),
                ),
                const SizedBox(height: 12),
                const SourcingForm(),
                Obx(_filters),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
      PagedSliver(
        controller.requests,
        empty: () => Obx(
          () => ProductMessage(
            controller.status.value == 'all'
                ? controller.t(
                    'No requests yet. Send your first product request with '
                        'the form.',
                    'এখনো কোনো রিকোয়েস্ট নেই। ফর্ম দিয়ে প্রথম প্রোডাক্ট '
                        'রিকোয়েস্ট পাঠান।',
                  )
                : controller.t(
                    'No requests here.',
                    'এখানে কোনো রিকোয়েস্ট নেই।',
                  ),
          ),
        ),
        builder: _RequestCard.new,
      ),
    ],
  );

  Widget _filters() {
    final open = controller.count('open');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeCardTitle(
          '${controller.t('Submitted Requests', 'জমা দেওয়া রিকোয়েস্ট')}'
          ' (${controller.count('all')})',
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final MapEntry(:key, :value)
                in SourcingRequest.filters.entries)
              ProductChip(
                key == 'open' && open > 0
                    ? '${controller.name(value)} · $open'
                    : controller.name(value),
                selected: controller.status.value == key,
                onTap: () => controller.choose(key),
              ),
          ],
        ),
      ],
    );
  }
}

class _RequestCard extends GetView<SourcingController> {
  const _RequestCard(this.request);

  final SourcingRequest request;

  Color get _color => switch (request.status) {
    'pending' => AppColors.golden,
    'checking' => AppColors.accentBlue,
    'confirmed' => AppColors.greenTextColor,
    'rejected' => AppColors.redTextColor,
    _ => AppColors.homeTextColor3,
  };

  Future<void> _withdraw() async {
    final yes = await askFirst(
      controller.t(
        'Withdraw this request?',
        'এই রিকোয়েস্টটি প্রত্যাহার করবেন?',
      ),
      text: request.name,
      yes: controller.t('Withdraw', 'প্রত্যাহার'),
    );
    if (yes) await controller.withdraw(request);
  }

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox.square(
                  dimension: 72,
                  child: ProductPhoto(request.image, width: 72),
                ),
              ),
              Expanded(child: _facts()),
            ],
          ),
          if (request.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            HomeText(request.note),
          ],
          if (request.answer.isNotEmpty) ...[
            const SizedBox(height: 8),
            HomeText('💬 ${request.answer}', color: AppColors.accentBlue),
          ],
          _end(),
        ],
      ),
    ),
  );

  Widget _facts() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Text(
        request.name,
        style: TextStyle(
          color: AppColors.homeTextColor1,
          fontSize: 14.5,
          height: 1.35,
          fontWeight: FontWeight.w700,
        ),
      ),
      OrderTag(
        controller.name(SourcingRequest.statuses[request.status]),
        color: _color,
      ),
      HomeText(
        [
          controller.name(
            SourcingRequest.platforms[request.platform],
            request.platform,
          ),
          '\$${plainNumber(request.budget)}/${controller.t('day', 'দিন')}',
          controller.name(
            SourcingRequest.campaigns[request.campaign],
            request.campaign,
          ),
        ].join(' · '),
        size: 12,
        color: AppColors.homeTextColor3,
      ),
      if (request.overdue)
        HomeText(
          '⏱️ ${controller.t('Overdue', 'সময় পেরিয়েছে')}',
          size: 12,
          color: AppColors.redTextColor,
        )
      else if (request.waiting)
        HomeText(
          '⏱️ ${shortDateTime(request.deadline, year: false)}',
          size: 12,
          color: AppColors.homeTextColor3,
        ),
    ],
  );

  Widget _end() {
    final product = request.productId;
    return switch (request.status) {
      'pending' => Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: controller.withdrawing.value == 0 ? _withdraw : null,
          style: TextButton.styleFrom(foregroundColor: AppColors.redTextColor),
          child: Text(controller.t('Withdraw', 'প্রত্যাহার')),
        ),
      ),
      'confirmed' => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${taka(request.price)} '
              '${controller.t('(Incl. Packaging)', '(প্যাকেজিং সহ)')}',
              style: TextStyle(
                color: AppColors.greenTextColor,
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (product != null) ...[
              const SizedBox(height: 6),
              HomeText(
                '🛒 ${controller.t('Ready to order', 'অর্ডারের জন্য প্রস্তুত')}: '
                '${request.productName}',
              ),
              HomeSmallButton(
                controller.t('Open product', 'পণ্য দেখুন'),
                onTap: () =>
                    controller.root.open(DropshipperPaths.product(product)),
              ),
            ],
          ],
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
