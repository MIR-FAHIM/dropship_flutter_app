import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../common/ask_first.dart';
import '../../common/bangla.dart';
import '../../common/paged_rows.dart';
import '../../common/panel_page.dart';
import '../../common/search_box.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/store_orders_controller.dart';
import '../model/store_order.dart';
import 'my_store_view.dart';
import 'store_order_sheets.dart';

Color storeOrderColor(StoreOrder order) => switch (order.status) {
  StoreOrder.passedStatus => AppColors.greenTextColor,
  'cancelled' => AppColors.redTextColor,
  _ => AppColors.accentBlue,
};

class StoreOrdersTab extends GetView<StoreOrdersController> {
  const StoreOrdersTab({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'store-orders',
    scroll: controller.orders.scroll,
    onRefresh: () => controller.orders.load(quiet: true),
    slivers: [
      StoreTabs(
        below: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SearchBox(
              controller.searchField,
              hint: 'Full tracking code',
              onChanged: controller.typed,
            ),
            const SizedBox(height: 8),
            Obx(
              () => Wrap(
                spacing: 8,
                children: [
                  for (final MapEntry(key: code, value: label) in {
                    '': 'All',
                    ...StoreOrder.statuses,
                  }.entries)
                    ProductChip(
                      label,
                      selected: controller.status.value == code,
                      onTap: () => controller.chooseStatus(code),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      PagedSliver<StoreOrder>(
        controller.orders,
        empty: () => const ProductMessage('No landing page orders found.'),
        builder: (order) => _OrderCard(order, key: ValueKey(order.id)),
      ),
    ],
  );
}

class _OrderCard extends GetView<StoreOrdersController> {
  const _OrderCard(this.order, {super.key});

  final StoreOrder order;

  Future<void> _remove() async {
    final yes = await askFirst(
      'Delete this order?',
      text: order.passed
          ? 'শুধু এই তালিকা থেকে মুছবে। ResellerBrain-এ পাঠানো অর্ডারটি থাকবে।'
          : 'Delete/cancel this landing page order?',
      yes: 'Delete',
    );
    if (yes) await controller.remove(order);
  }

  Future<void> _pass() async {
    final yes = await askFirst(
      'Pass to ResellerBrain?',
      text: 'This will create a main system order. Continue?',
      yes: 'Continue',
    );
    if (yes) await controller.pass(order);
  }

  @override
  Widget build(BuildContext context) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            OrderTag(order.statusName, color: storeOrderColor(order)),
            if (order.fromFacebook)
              OrderTag('Facebook Ad', color: AppColors.googleBlue),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          order.customer.isEmpty ? '-' : order.customer,
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        HomeText('${order.phone} · ${order.address}'),
        HomeText('${order.product} × ${order.quantity}'),
        const SizedBox(height: 4),
        HomeText(
          'Price ${taka(order.price)} · Delivery ${taka(order.delivery)}',
          size: 12.5,
          color: AppColors.homeTextColor3,
        ),
        Row(
          children: [
            Expanded(
              child: HomeText(
                '${order.code}\n${shortDateTime(order.json['created_at'])}',
                size: 11.5,
                color: AppColors.homeTextColor3,
              ),
            ),
            Text(
              taka(order.total),
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Obx(() {
          final busy = controller.busy.value == order.id;
          return Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _icon('View details', Icons.visibility_outlined, () {
                showStoreOrder(context, order);
              }),
              _icon('Edit', Icons.edit_outlined, () {
                editStoreOrder(context, order);
              }),
              _icon(
                'Delete',
                Icons.delete_outline_rounded,
                busy ? null : _remove,
                color: AppColors.redTextColor,
              ),
              FilledButton.icon(
                onPressed: busy || order.passed ? null : _pass,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.textColorBlack,
                  disabledBackgroundColor: const Color(0xFF1A2333),
                  disabledForegroundColor: AppColors.homeTextColor3,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: Icon(
                  order.passed ? Icons.check_rounded : Icons.send_rounded,
                  size: 17,
                ),
                label: Text(
                  busy
                      ? 'Wait…'
                      : order.passed
                      ? 'Passed'
                      : 'ResellerBrain-এ পাঠান',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
            ],
          );
        }),
      ],
    ),
  );

  Widget _icon(
    String label,
    IconData icon,
    VoidCallback? onTap, {
    Color? color,
  }) => IconButton(
    tooltip: label,
    onPressed: onTap,
    visualDensity: VisualDensity.compact,
    icon: Icon(icon, size: 21, color: color ?? AppColors.primaryColor),
  );
}
