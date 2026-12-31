import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
import '../../../login/views/widgets/auth_widgets.dart';
import '../../../root/model/dropshipper_menu.dart';
import '../../common/bangla.dart';
import '../../common/page_contents.dart';
import '../../common/panel_page.dart';
import '../../common/paged_rows.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../orders_dropshipper/view/widgets/order_bits.dart' show OrderTag;
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/payments_controller.dart';
import '../model/wallet.dart';
import 'recharge_sheet.dart';
import 'widgets/money_parts.dart';

class PaymentsView extends GetView<PaymentsController> {
  const PaymentsView({super.key});

  @override
  Widget build(BuildContext context) => PanelPage(
    name: 'payments',
    scroll: controller.transactions.scroll,
    onRefresh: controller.load,
    slivers: [
      SliverToBoxAdapter(
        child: PageContents(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WalletCard(controller.wallet.value, showTotals: true),
                  AuthButton(
                    label: 'ব্যালেন্স রিচার্জ',
                    icon: Icons.add_card_rounded,
                    onTap: () => showRecharge(context),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      HomeSmallButton(
                        'উইথড্র রিকোয়েস্ট পাঠান',
                        onTap: () =>
                            controller.root.open(DropshipperPaths.withdraw),
                      ),
                      HomeSmallButton(
                        'প্রফিট পেআউট ইনভয়েস',
                        onTap: () => controller.root.open(
                          DropshipperPaths.payoutInvoices,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final recharge in controller.recharges)
                    if (recharge.isWaiting) _waiting(recharge),
                  HomeCardTitle(
                    'Transaction History',
                    trailing: HomeText(
                      '${groupDigits(controller.transactions.total.value)} '
                      'transactions',
                      size: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      PagedSliver<WalletTransaction>(
        controller.transactions,
        empty: () => const ProductMessage('এখনো কোনো লেনদেন নেই।'),
        builder: _transaction,
      ),
    ],
  );

  Widget _waiting(Recharge recharge) => HomeCard(
    accent: AppColors.golden,
    child: HomeText(
      '${taka(recharge.amount)} রিচার্জ যাচাই চলছে '
      '(${recharge.charge > 0 ? 'চার্জ ${taka(recharge.charge)}, ' : ''}'
      '${recharge.method}, Trx ID: ${recharge.trx})। অ্যাডমিন যাচাই করলে '
      'ব্যালেন্সে যোগ হবে।',
      color: AppColors.homeTextColor1,
    ),
  );

  Widget _transaction(WalletTransaction trx) {
    final color = trx.isDebit
        ? AppColors.redTextColor
        : AppColors.greenTextColor;
    final order = trx.orderId;
    return MoneyRow(
      title: trx.title,
      amount: '${trx.isDebit ? '−' : '+'}${taka(trx.amount)}',
      color: color,
      lines: [shortDateTime(trx.createdAt), trx.trx],
      tags: [
        if (trx.label.isNotEmpty)
          OrderTag(trx.label, color: AppColors.accentBlue),
        OrderTag(trx.isDebit ? 'Debit' : 'Credit', color: color),
        if (trx.status.isNotEmpty)
          OrderTag(
            trx.status.capitalizeFirst!,
            color: switch (trx.status) {
              'completed' => AppColors.greenTextColor,
              'failed' => AppColors.redTextColor,
              _ => AppColors.golden,
            },
          ),
        if (trx.source.isNotEmpty)
          OrderTag(
            trx.source.capitalizeFirst!,
            color: AppColors.homeTextColor3,
          ),
        if (order != null)
          OrderTag(
            'Order ${trx.orderNumber}',
            color: AppColors.primaryColor,
            onTap: () => controller.root.open(DropshipperPaths.order(order)),
          ),
      ],
    );
  }
}
