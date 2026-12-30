import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../login/views/widgets/auth_widgets.dart';
import '../../common/mobile_payment.dart';
import '../../home_dropshipper/view/home_card.dart';
import '../../products_dropshipper/model/product.dart' show taka;
import '../../products_dropshipper/view/widgets/product_parts.dart';
import '../controller/payments_controller.dart';

Future<void> showRecharge(BuildContext context) {
  Get.find<PaymentsController>().startRecharge();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF0E1521),
    builder: (_) => const _RechargeSheet(),
  );
}

class _RechargeSheet extends GetView<PaymentsController> {
  const _RechargeSheet();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          final amount = controller.amount.value;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HomeCardTitle('ব্যালেন্স রিচার্জ'),
              const HomeText(
                'ব্যালেন্স থাকলে প্রতিটি অর্ডারে আলাদা করে পেমেন্ট করতে হয় না।',
              ),
              const SizedBox(height: 12),
              const AuthLabel('রিচার্জের পরিমাণ (৳)', isRequired: true),
              Wrap(
                spacing: 8,
                children: [
                  for (final quick in PaymentsController.quickAmounts)
                    ProductChip(
                      taka(quick),
                      selected: amount == quick,
                      onTap: () => controller.amountField.text = '$quick',
                    ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.amountField,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: authInputStyle,
                decoration: authDecoration(
                  hint: 'ন্যূনতম ৳${PaymentsController.leastRecharge}',
                  icon: Icons.payments_outlined,
                ),
              ),
              const SizedBox(height: 14),
              MobilePaymentFields(
                controller.payment,
                title: amount == null
                    ? 'আমাদের বিকাশ নম্বরে পেমেন্ট করুন:'
                    : 'আমাদের বিকাশ নম্বরে ${taka(amount)} পেমেন্ট করুন:',
              ),
              if (controller.problem.isNotEmpty)
                AuthBanner(controller.problem.value),
              const SizedBox(height: 14),
              AuthButton(
                label: 'রিচার্জ নিশ্চিত করুন',
                icon: Icons.check_circle_outline_rounded,
                loading: controller.sending.value,
                loadingLabel: 'পাঠানো হচ্ছে…',
                onTap: () async {
                  final done = await controller.recharge();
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
