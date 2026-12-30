import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../checkout_dropshipper/model/order_math.dart' show signedTaka;
import '../../checkout_dropshipper/view/widgets/order_parts.dart'
    show OrderLine;
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/order_details_controller.dart';
import '../model/courier_tracking.dart';
import '../model/dropship_order.dart';
import 'widgets/deposit_card.dart';
import 'widgets/order_bits.dart';

class OrderDetailsView extends GetView<OrderDetailsController> {
  const OrderDetailsView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final order = controller.order.value;
    if (order == null) {
      return controller.problem.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: HomeLoadingRows(count: 4, height: 140),
            )
          : ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    return RefreshIndicator(
      onRefresh: controller.load,
      child: SingleChildScrollView(
        key: PageStorageKey('order-${order.id}'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        child: PageContents(
          child: Column(
            children: [
              _head(order),
              DepositCard(order),
              _money(order),
              _customer(order),
              _products(order),
              const _Courier(),
              if (order.history.isNotEmpty) _history(order),
            ],
          ),
        ),
      ),
    );
  });

  Widget _head(DropshipOrder order) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          order.number,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        HomeText(
          shortDateTime(order.createdAt),
          size: 12,
          color: AppColors.homeTextColor3,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            OrderTag(
              order.status.isEmpty ? '—' : order.status,
              color: orderStatusColor(order.status),
            ),
            OrderTag(
              order.isCollected ? 'COD: Collected' : 'COD: Not collected',
              color: order.isCollected
                  ? AppColors.greenTextColor
                  : AppColors.homeTextColor3,
            ),
          ],
        ),
        if (order.consignment.isNotEmpty) ...[
          const Divider(color: Color(0xFF1E293B), height: 20),
          HomeText(
            'Consignment ID',
            size: 11.5,
            color: AppColors.homeTextColor3,
          ),
          ParcelRow(order),
        ],
      ],
    ),
  );

  Widget _money(DropshipOrder order) => HomeCard(
    child: Column(
      children: [
        HomeCardTitle(
          'Order Profit Calculation',
          trailing: order.profit > 0
              ? HomeText(
                  'Margin ${order.margin.toStringAsFixed(1)}%',
                  size: 12,
                  color: AppColors.homeTextColor3,
                )
              : null,
        ),
        OrderLine('Total COD cash', taka(order.cod)),
        OrderLine('− Admin price', taka(order.cost)),
        OrderLine('− Delivery charge', taka(order.deliveryCharge)),
        OrderLine('− 1% COD charge', taka(order.codFee)),
        const Divider(color: Color(0xFF1E293B)),
        OrderLine(
          'Profit',
          signedTaka(order.profit),
          isTotal: true,
          color: order.profit < 0
              ? AppColors.redTextColor
              : AppColors.greenTextColor,
        ),
        if (order.paymentMethod.isNotEmpty)
          OrderLine('Payment Method', order.paymentMethod.toUpperCase()),
      ],
    ),
  );

  Widget _customer(DropshipOrder order) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeCardTitle('Customer Info'),
        HomeText(
          order.customer.isEmpty ? '—' : order.customer,
          size: 14.5,
          color: AppColors.homeTextColor1,
        ),
        if (order.phone.isNotEmpty) PhoneText(order.phone),
        if (order.address.isNotEmpty) HomeText(order.address),
        if (order.zone.isNotEmpty)
          HomeText(
            'Zone: ${order.zone}',
            size: 12,
            color: AppColors.homeTextColor3,
          ),
        if (order.note.isNotEmpty) ...[
          const SizedBox(height: 6),
          HomeText('Note: ${order.note}', color: AppColors.golden),
        ],
      ],
    ),
  );

  Widget _products(DropshipOrder order) => HomeCard(
    child: Column(
      children: [
        HomeCardTitle('Order Items (${order.items.length})'),
        for (final item in order.items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox.square(
                    dimension: 54,
                    child: ProductPhoto(item.image, width: 54),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HomeText(item.name, color: AppColors.homeTextColor1),
                      if (item.sku.isNotEmpty)
                        HomeText(
                          'SKU: ${item.sku}',
                          size: 11.5,
                          color: AppColors.homeTextColor3,
                        ),
                      if (item.variant.isNotEmpty)
                        HomeText(
                          item.variant,
                          size: 12,
                          color: AppColors.accentBlue,
                        ),
                    ],
                  ),
                ),
                HomeText('× ${item.qty}', color: AppColors.homeTextColor1),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _history(DropshipOrder order) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeCardTitle('Status History'),
        StepTimeline([
          for (final entry in order.history)
            (
              title: _statusName(entry),
              text: '${entry['note'] ?? ''}',
              time: entry['created_at'],
              tone: switch (orderStatusColor(_statusName(entry))) {
                final c when c == AppColors.greenTextColor => StepTone.good,
                final c when c == AppColors.redTextColor => StepTone.problem,
                _ => StepTone.normal,
              },
            ),
        ]),
      ],
    ),
  );

  static String _statusName(Map<String, dynamic> entry) {
    final status = entry['status'];
    return status is Map ? '${status['name']}' : 'Status update';
  }
}

/// Where the parcel is, who brings it and what went wrong.
class _Courier extends GetView<OrderDetailsController> {
  const _Courier();

  @override
  Widget build(BuildContext context) => Obx(() {
    final report = controller.courier.value;
    if (report == null || report.isEmpty) return const SizedBox.shrink();
    final rider = report.text('rider_name');
    final riderPhone = report.text('rider_phone');
    final collected = report.text('collected_amount');
    final attempt = report.text('attempt');
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeCardTitle('CarryBee Tracking'),
          if (report.text('stage_label').isNotEmpty)
            HomeText(
              '${report.text('stage_label')}'
              '${attempt.isEmpty ? '' : ' · attempt $attempt'}',
              size: 14.5,
              color: AppColors.homeTextColor1,
            ),
          if (rider.isNotEmpty) ...[
            HomeText('Rider: $rider'),
            if (riderPhone.isNotEmpty) PhoneText(riderPhone),
          ],
          if (report.issue.isNotEmpty)
            _Notice(
              report.issue,
              report.text('issue_reason'),
              AppColors.redTextColor,
            ),
          if (report.now['needs_review'] == true)
            _Notice(
              'Settlement on hold for review',
              report.text('review_reason'),
              AppColors.golden,
            ),
          if (collected.isNotEmpty)
            HomeText('CarryBee collected: ${taka(asNumber(collected))}'),
          const SizedBox(height: 10),
          report.steps.isEmpty
              ? HomeText(
                  'No CarryBee updates received yet.',
                  color: AppColors.homeTextColor3,
                )
              : StepTimeline(report.steps),
        ],
      ),
    );
  });
}

class _Notice extends StatelessWidget {
  const _Notice(this.title, this.text, this.color);

  final String title;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      border: Border.all(color: color.withValues(alpha: 0.35)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeText(title, color: color),
        if (text.isNotEmpty) HomeText(text, size: 12),
      ],
    ),
  );
}
