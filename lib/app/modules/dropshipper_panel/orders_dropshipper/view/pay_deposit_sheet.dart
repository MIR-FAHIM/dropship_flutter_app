import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/mobile_payment.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/pay_deposit_controller.dart';
import '../model/dropship_order.dart';
import 'widgets/deposit_card.dart';

Future<void> showPayDeposit(BuildContext context, DropshipOrder order) {
  Get.find<PayDepositController>().start(order);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF0E1521),
    builder: (_) => _PayDepositSheet(order),
  );
}

class _PayDepositSheet extends GetView<PayDepositController> {
  const _PayDepositSheet(this.opened);

  final DropshipOrder opened;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          // The wallet can change while this is open.
          final now = controller.details.order.value;
          final order = now?.id == opened.id ? now! : opened;
          final wallet = controller.fromWallet.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HomeCardTitle('রিলায়েবিলিটি ব্যালেন্স নিশ্চিত করুন'),
              DepositAmounts(order),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [
                  ProductChip(
                    'ওয়ালেট ব্যালেন্স',
                    selected: wallet,
                    onTap: order.toRecharge > 0
                        ? null
                        : () => controller.fromWallet.value = true,
                  ),
                  ProductChip(
                    'bKash / Nagad / Rocket',
                    selected: !wallet,
                    onTap: () => controller.fromWallet.value = false,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (wallet)
                HomeText(
                  'আপনার ওয়ালেট থেকে ${taka(order.deposit)} জমা রাখা হবে এবং '
                  'অর্ডার নিশ্চিত হবে।',
                )
              else
                MobilePaymentFields(
                  controller.payment,
                  title:
                      'আমাদের বিকাশ নম্বরে ${taka(order.toRecharge)} পেমেন্ট করুন:',
                ),
              if (controller.problem.isNotEmpty) ...[
                const SizedBox(height: 10),
                AuthBanner(controller.problem.value),
              ],
              const SizedBox(height: 14),
              AuthButton(
                label: 'পেমেন্ট নিশ্চিত করুন',
                icon: Icons.check_circle_outline_rounded,
                loading: controller.paying.value,
                loadingLabel: 'জমা হচ্ছে…',
                onTap: () async {
                  final done = await controller.submit();
                  if (done && context.mounted) Navigator.pop(context);
                },
              ),
            ],
          );
        }),
      ),
    ),
  );
}
