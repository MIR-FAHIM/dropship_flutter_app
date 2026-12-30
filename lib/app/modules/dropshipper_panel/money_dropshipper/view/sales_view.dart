import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../api_providers/json_api.dart';
import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../checkout_dropshipper/model/order_math.dart' show signedTaka;
import '../../common/bangla.dart';
import '../../common/money_boxes.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/model/dropship_order.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/sales_controller.dart';
import 'widgets/money_parts.dart';

class SalesView extends GetView<SalesController> {
  const SalesView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'sales',
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Obx(_totals),
        ),
      ),
      Obx(_orders),
    ],
  );

  Widget _totals() {
    final isComplete = controller.isComplete.value;
    final count = controller.orders.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MoneyBoxes([
                (
                  'Total Sales',
                  isComplete ? controller.sales : null,
                  AppColors.accentBlue,
                ),
                (
                  'Total Profit Earned',
                  isComplete ? controller.profit : null,
                  AppColors.greenTextColor,
                ),
              ]),
              const SizedBox(height: 10),
              HomeText(
                isComplete
                    ? 'Completed Orders: ${groupDigits(count)}'
                    : 'Completed Orders: …',
                color: AppColors.homeTextColor1,
              ),
            ],
          ),
        ),
        // With no rows at all the list says it.
        if (controller.problem.isNotEmpty && count > 0) ...[
          AuthBanner(
            controller.problem.value,
            child: HomeSmallButton('আবার চেষ্টা করুন', onTap: controller.load),
          ),
          const SizedBox(height: 12),
        ],
        const HomeCardTitle('Completed Orders & Profit Details'),
      ],
    );
  }

  Widget _orders() {
    final orders = controller.orders.toList();
    if (controller.loading.value) {
      return const SliverToBoxAdapter(child: HomeLoadingRows(height: 110));
    }
    if (orders.isEmpty) {
      return SliverToBoxAdapter(
        child: controller.problem.isEmpty
            ? const ProductMessage('এখনো কোনো অর্ডার সম্পন্ন হয়নি।')
            : ProductMessage(
                controller.problem.value,
                onRetry: controller.load,
              ),
      );
    }
    return SliverList.builder(
      itemCount: orders.length,
      itemBuilder: (_, index) => _order(orders[index]),
    );
  }

  Widget _order(DropshipOrder order) => MoneyRow(
    title: order.number,
    amount: signedTaka(order.profit),
    color: order.profit < 0 ? AppColors.redTextColor : AppColors.greenTextColor,
    lines: [
      shortDateTime(order.createdAt),
      [
        order.customer,
        order.phone,
      ].where((text) => text.isNotEmpty).join(' · '),
      'Total ${taka(order.total)} · '
          'Profit Margin ${order.margin.toStringAsFixed(2)}%',
    ],
    below: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: Color(0xFF1E293B)),
        for (final item in asRows(order.json['items']))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: HomeText(
                  '${item['product_name']} × ${item['qty']} '
                  '(${taka(asNumber(item['reseller_price']))})',
                  size: 12.5,
                ),
              ),
              HomeText(
                signedTaka(asNumber(item['line_total_reseller_profit'])),
                size: 12.5,
                color: AppColors.greenTextColor,
              ),
            ],
          ),
      ],
    ),
    onTap: () => controller.root.open(DropshipperPaths.order(order.id)),
  );
}
