import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../common/Color.dart';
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
          final method = controller.method;
          final charge = controller.charge;
          final total = taka((amount ?? 0) + charge);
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
                title: method.payTo.isNotEmpty
                    ? '${method.name}-এ এখানে ${amount == null ? '' : '$total '}পাঠান:'
                    : amount == null
                    ? 'আমাদের বিকাশ নম্বরে পেমেন্ট করুন:'
                    : 'আমাদের বিকাশ নম্বরে $total পেমেন্ট করুন:',
                payTo: method.payTo,
                methods: {for (final m in controller.methods) m.key: m.name},
                summary: amount == null || charge == 0
                    ? null
                    : _Total(
                        amount: amount,
                        charge: charge,
                        percent: method.percent,
                      ),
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

/// What goes into the wallet, the charge of the method, and what to send.
class _Total extends StatelessWidget {
  const _Total({
    required this.amount,
    required this.charge,
    required this.percent,
  });

  final num amount;
  final num charge;
  final String percent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row('ওয়ালেটে যোগ হবে', amount),
          _row('পেমেন্ট চার্জ${percent.isEmpty ? '' : ' ($percent)'}', charge),
          const Divider(height: 14, color: Colors.white24),
          _row('মোট পাঠাবেন', amount + charge, strong: true),
          const SizedBox(height: 4),
          const HomeText('চার্জের টাকা ওয়ালেটে যোগ হয় না।', size: 12),
        ],
      ),
    ),
  );

  Widget _row(String name, num value, {bool strong = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(
          child: HomeText(
            name,
            color: strong ? AppColors.homeTextColor1 : null,
          ),
        ),
        Text(
          taka(value),
          style: TextStyle(
            color: AppColors.homeTextColor1,
            fontSize: strong ? 17 : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
