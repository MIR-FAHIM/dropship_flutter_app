import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../checkout_dropshipper/model/order_math.dart' show signedTaka;
import '../../checkout_dropshipper/view/widgets/order_parts.dart'
    show OrderLine;
import '../../common/bangla.dart';
import '../../common/panel_page.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/payout_invoice_controller.dart';
import '../model/payout_invoice.dart';
import 'payout_list_view.dart' show payoutStatusColor;
import 'payout_print_view.dart';
import 'widgets/money_parts.dart';

class PayoutInvoiceView extends GetView<PayoutInvoiceController> {
  const PayoutInvoiceView({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final invoice = controller.invoice.value;
    if (invoice == null) {
      return controller.problem.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: HomeLoadingRows(height: 130),
            )
          : ProductMessage(controller.problem.value, onRetry: controller.load);
    }
    return PanelPage(
      name: 'payout-${invoice.id}',
      onRefresh: controller.load,
      slivers: [
        SliverToBoxAdapter(child: _head(invoice)),
        SliverList.builder(
          itemCount: invoice.orders.length,
          itemBuilder: (_, index) => _order(invoice.orders[index]),
        ),
        SliverToBoxAdapter(child: _total(invoice)),
      ],
    );
  });

  Widget _head(PayoutInvoice invoice) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            invoice.number,
            trailing: OrderTag(
              invoice.statusLabel,
              color: payoutStatusColor(invoice.status),
            ),
          ),
          HomeText('Issued ${shortDateTime(invoice.createdAt)}', size: 12),
          const Divider(color: Color(0xFF1E293B), height: 22),
          HomeText('Paid to', size: 11.5, color: AppColors.homeTextColor3),
          HomeText(invoice.paidTo, color: AppColors.homeTextColor1),
          for (final line in invoice.paidToContacts) HomeText(line, size: 12),
          const SizedBox(height: 10),
          HomeText('Payment', size: 11.5, color: AppColors.homeTextColor3),
          HomeText(
            invoice.method.isEmpty ? '—' : invoice.method,
            color: AppColors.homeTextColor1,
          ),
          for (final line in invoice.paymentLines) HomeText(line, size: 12),
          const Divider(color: Color(0xFF1E293B), height: 22),
          OrderLine(
            'Total payout',
            taka(invoice.total),
            isTotal: true,
            color: AppColors.greenTextColor,
          ),
          const SizedBox(height: 8),
          AuthOutlineButton(
            label: 'Print / Save PDF',
            icon: Icons.print_outlined,
            onTap: () => showPayoutPrint(invoice),
          ),
        ],
      ),
    ),
  );

  Widget _order(PayoutOrder order) => MoneyRow(
    title: order.number,
    amount: taka(order.profit),
    color: order.profit < 0 ? AppColors.redTextColor : AppColors.greenTextColor,
    lines: [
      [
        shortDateTime(order.orderedAt).split(',').first,
        order.customer,
      ].where((text) => text.isNotEmpty).join(' · '),
    ],
    below: Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        children: [
          OrderLine('Collected', taka(order.collected)),
          OrderLine('− Admin price', taka(order.adminPrice)),
          OrderLine('− Delivery charge', taka(order.deliveryCharge)),
          OrderLine('− COD fee', taka(order.codFee)),
        ],
      ),
    ),
    onTap: order.id == 0
        ? null
        : () => controller.root.open(DropshipperPaths.order(order.id)),
  );

  Widget _total(PayoutInvoice invoice) => HomeCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (invoice.adjustment != 0) ...[
          OrderLine('Calculated profit', taka(invoice.calculated)),
          OrderLine(
            'Adjustment',
            signedTaka(invoice.adjustment),
            color: invoice.adjustment < 0
                ? AppColors.redTextColor
                : AppColors.greenTextColor,
          ),
          if (invoice.adjustmentReason.isNotEmpty)
            HomeText('Reason: ${invoice.adjustmentReason}', size: 12),
        ],
        OrderLine(
          'Total payout (${invoice.orders.length} orders)',
          taka(invoice.total),
          isTotal: true,
          color: AppColors.greenTextColor,
        ),
        if (invoice.note.isNotEmpty) HomeText('Note: ${invoice.note}'),
        const SizedBox(height: 6),
        HomeText(
          PayoutInvoice.formula,
          size: 11.5,
          color: AppColors.homeTextColor3,
        ),
      ],
    ),
  );
}
