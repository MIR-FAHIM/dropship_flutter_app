import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../common/Color.dart';
import '../../../../login/views/widgets/auth_widgets.dart';
import '../../../common/bangla.dart';
import '../../../common/money_boxes.dart';
import '../../../home_dropshipper/view/home_card.dart';
import '../../../products_dropshipper/model/product.dart' show taka;
import '../../controller/order_details_controller.dart';
import '../../model/dropship_order.dart';
import '../pay_deposit_sheet.dart';

/// The reliability deposit of an order: to pay, waiting, or held.
class DepositCard extends GetView<OrderDetailsController> {
  const DepositCard(this.order, {super.key});

  final DropshipOrder order;

  @override
  Widget build(BuildContext context) {
    if (order.isDepositHeld) {
      final method = order.depositMethod.isEmpty ? 'PAID' : order.depositMethod;
      return HomeCard(
        accent: AppColors.greenTextColor,
        child: HomeText(
          'রিলায়েবিলিটি ব্যালেন্স নিশ্চিত হয়েছে: ${taka(order.deposit)} '
          '($method)',
          color: AppColors.greenTextColor,
        ),
      );
    }
    if (!order.isDepositDue) return const SizedBox.shrink();
    final waiting = order.waiting;
    return HomeCard(
      accent: AppColors.golden,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeCardTitle(
            'রিলায়েবিলিটি ব্যালেন্স',
            trailing: Text(
              waiting != null
                  ? 'যাচাই চলছে'
                  : order.isDepositRejected
                  ? 'গ্রহণ হয়নি'
                  : 'পরিশোধ বাকি',
              style: TextStyle(
                color: AppColors.golden,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (waiting != null)
            HomeText(
              waiting.amount == null
                  ? '${waiting.method} Trx ID ${waiting.trx} জমা দিয়েছেন। '
                        'অ্যাডমিন যাচাই করলে অর্ডারের কাজ শুরু হবে।'
                  : '${waiting.method} দিয়ে ${taka(waiting.amount!)} রিচার্জ '
                        '(Trx ID: ${waiting.trx}) জমা দিয়েছেন। অ্যাডমিন যাচাই '
                        'করলে টাকা ওয়ালেটে যোগ হবে এবং সেখান থেকে '
                        '${taka(order.deposit)} জমা রাখা হবে।',
            )
          else ...[
            if (order.isDepositRejected)
              HomeText(
                'আগের পেমেন্টটি অ্যাডমিন গ্রহণ করেননি। কারণ নোটিফিকেশনে আছে। '
                'সঠিক তথ্য দিয়ে আবার দিন।',
                color: AppColors.redTextColor,
              ),
            Obx(() {
              final rule = controller.rule.value;
              return HomeText(
                'প্রথম ${banglaDigits(rule?.deliveredNeeded ?? 5)}টি সফল অর্ডার '
                'পর্যন্ত এই টাকা ওয়ালেট থেকে জমা রাখা হয়। এটি কোনো চার্জ নয়; '
                'অর্ডার শেষ হলে পুরো টাকা ওয়ালেটে ফেরত আসবে।'
                '${rule == null ? '' : ' সম্পন্ন অর্ডার: ${banglaDigits(rule.delivered)}/${banglaDigits(rule.deliveredNeeded)}।'}',
              );
            }),
            const SizedBox(height: 10),
            DepositAmounts(order),
            const SizedBox(height: 12),
            AuthButton(
              label: order.toRecharge > 0
                  ? '${taka(order.toRecharge)} রিচার্জ করে নিশ্চিত করুন'
                  : 'ওয়ালেট থেকে নিশ্চিত করুন',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () => showPayDeposit(context, order),
            ),
          ],
        ],
      ),
    );
  }
}

/// Needed, in the wallet, still to recharge.
class DepositAmounts extends StatelessWidget {
  const DepositAmounts(this.order, {super.key});

  final DropshipOrder order;

  @override
  Widget build(BuildContext context) => MoneyBoxes([
    ('প্রয়োজন', order.deposit, AppColors.homeTextColor1),
    ('ওয়ালেটে আছে', order.fromWallet, AppColors.greenTextColor),
    ('রিচার্জ করতে হবে', order.toRecharge, AppColors.golden),
  ]);
}
