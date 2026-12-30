import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/bangla.dart';
import '../../common/money_boxes.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../common/paged_rows.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/payout_list_controller.dart';
import '../model/payout_invoice.dart';
import 'widgets/money_parts.dart';

Color payoutStatusColor(String status) => switch (status) {
  'paid' => AppColors.greenTextColor,
  'pending' => AppColors.golden,
  _ => AppColors.homeTextColor3,
};

class PayoutListView extends GetView<PayoutListController> {
  const PayoutListView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'payouts',
    scroll: controller.invoices.scroll,
    onRefresh: () => controller.invoices.load(quiet: true),
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                const HomeText(
                  'আপনার অর্ডারের প্রফিট কবে, কীভাবে এবং কোন অর্ডারের জন্য '
                  'পরিশোধ করা হয়েছে।',
                ),
                Obx(
                  () => MoneyBoxes([
                    (
                      'মোট পরিশোধিত',
                      controller.paidTotal.value,
                      AppColors.greenTextColor,
                    ),
                    (
                      'ইনভয়েস হয়েছে, পেমেন্ট বাকি',
                      controller.pendingTotal.value,
                      AppColors.golden,
                    ),
                  ]),
                ),
                TextField(
                  controller: controller.searchField,
                  onChanged: controller.typed,
                  onSubmitted: controller.submit,
                  textInputAction: TextInputAction.search,
                  autocorrect: false,
                  style: authInputStyle,
                  decoration: authDecoration(
                    hint: 'ইনভয়েস নং বা ট্রানজেকশন আইডি',
                    icon: Icons.search_rounded,
                  ),
                ),
                Obx(() {
                  final status = controller.status.value;
                  return Wrap(
                    spacing: 6,
                    children: [
                      for (final MapEntry(:key, :value)
                          in PayoutListController.filters.entries)
                        ProductChip(
                          value,
                          selected: status == key,
                          onTap: () => controller.chooseStatus(key),
                        ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      PagedSliver<PayoutInvoice>(
        controller.invoices,
        empty: () => controller.hasFilter
            ? ProductMessage(
                'এই ফিল্টারে কোনো ইনভয়েস পাওয়া যায়নি।',
                action: 'ফিল্টার মুছুন',
                onRetry: controller.clearFilters,
              )
            : const ProductMessage('এখনো কোনো পেআউট ইনভয়েস নেই।'),
        builder: (invoice) => MoneyRow(
          title: invoice.number,
          amount: taka(invoice.total),
          lines: [
            shortDateTime(invoice.paidAt ?? invoice.createdAt),
            [
              '${banglaDigits(invoice.ordersCount)}টি অর্ডার',
              if (invoice.isPaid) invoice.method,
              if (invoice.isPaid && invoice.trx.isNotEmpty) invoice.trx,
            ].join(' · '),
          ],
          tags: [
            OrderTag(
              invoice.statusLabel,
              color: payoutStatusColor(invoice.status),
            ),
          ],
          onTap: () => controller.open(invoice),
        ),
      ),
    ],
  );
}
